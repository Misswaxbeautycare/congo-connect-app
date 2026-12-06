import 'package:flutter/material.dart';
import '../config/fees.dart';
import '../main.dart';
import '../services/order_service.dart';
import '../services/wallet_service.dart';

class _SellerSummary {
  final String ownerId;
  String name = 'Vendeur';
  String city = '';
  final Set<String> shops = {};
  final List<OrderItem> orders = [];
  final List<Payout> payouts = [];
  _SellerSummary(this.ownerId);
  Wallet get wallet => Wallet.compute(orders, payouts);
}

/// Onglet admin : tous les vendeurs, leurs commandes, leur portefeuille et leurs retraits.
class AdminSellersTab extends StatefulWidget {
  const AdminSellersTab({super.key});

  @override
  State<AdminSellersTab> createState() => _AdminSellersTabState();
}

class _AdminSellersTabState extends State<AdminSellersTab> {
  late Future<List<_SellerSummary>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<_SellerSummary>> _load() async {
    final orders = await OrderQueries.allForAdmin();
    final payouts = await PayoutService.allForAdmin();
    final map = <String, _SellerSummary>{};
    for (final o in orders) {
      final id = o.ownerId;
      if (id == null) continue;
      final s = map.putIfAbsent(id, () => _SellerSummary(id));
      s.orders.add(o);
      if (o.shopName != null) s.shops.add(o.shopName!);
    }
    for (final p in payouts) {
      map.putIfAbsent(p.userId, () => _SellerSummary(p.userId)).payouts.add(p);
    }
    if (map.isNotEmpty) {
      try {
        final profiles = await supabase
            .from('profiles')
            .select('id, display_name, city')
            .inFilter('id', map.keys.toList());
        for (final p in profiles as List) {
          final s = map[p['id'] as String];
          if (s == null) continue;
          s.name = (p['display_name'] as String?)?.trim().isNotEmpty == true
              ? p['display_name'] as String
              : 'Vendeur';
          s.city = p['city'] as String? ?? '';
        }
      } catch (_) {}
    }
    final list = map.values.toList()
      ..sort((a, b) => b.orders.length.compareTo(a.orders.length));
    return list;
  }

  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_SellerSummary>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        final sellers = snapshot.data ?? [];
        if (sellers.isEmpty) {
          return const Center(child: Text('Aucune vente pour le moment.'));
        }
        return RefreshIndicator(
          onRefresh: () async => _reload(),
          child: ListView.separated(
            itemCount: sellers.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final s = sellers[i];
              final w = s.wallet;
              final pendingPayouts = s.payouts.where((p) => p.status == 'pending').length;
              return ListTile(
                leading: const CircleAvatar(child: Icon(Icons.storefront)),
                title: Text(s.name),
                subtitle: Text(
                  '${s.shops.join(', ')}${s.city.isNotEmpty ? ' · ${s.city}' : ''}\n'
                  '${s.orders.length} commande(s) · Disponible ${Fees.money(w.available)}',
                ),
                isThreeLine: true,
                trailing: pendingPayouts > 0
                    ? Chip(label: Text('$pendingPayouts retrait(s)'), backgroundColor: Colors.orange.shade100)
                    : const Icon(Icons.chevron_right),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => _SellerDetailPage(seller: s)),
                  );
                  _reload();
                },
              );
            },
          ),
        );
      },
    );
  }
}

class _SellerDetailPage extends StatefulWidget {
  final _SellerSummary seller;
  const _SellerDetailPage({required this.seller});

  @override
  State<_SellerDetailPage> createState() => _SellerDetailPageState();
}

class _SellerDetailPageState extends State<_SellerDetailPage> {
  Future<void> _order(OrderItem o, String status) async {
    await OrderQueries.setStatus(o.id, status);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Statut mis à jour. Rouvre la fiche pour actualiser.')),
      );
    }
  }

  Future<void> _payout(Payout p, String status) async {
    await PayoutService.setStatus(p.id, status);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.seller;
    final w = s.wallet;
    return Scaffold(
      appBar: AppBar(title: Text(s.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Boutiques : ${s.shops.join(', ')}'),
          if (s.city.isNotEmpty) Text('Ville : ${s.city}'),
          const SizedBox(height: 12),
          Text('Disponible : ${Fees.money(w.available)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          Text('En attente de livraison : ${Fees.money(w.pending)}'),
          Text('Déjà livré (gagné) : ${Fees.money(w.earned)}'),
          const Divider(height: 32),
          const Text('Retraits', style: TextStyle(fontWeight: FontWeight.bold)),
          if (s.payouts.isEmpty) const Text('Aucun retrait.', style: TextStyle(color: Colors.black54)),
          for (final p in s.payouts)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${Fees.money(p.amount)} → ${p.phone}'),
              subtitle: Text(p.statusLabel),
              trailing: p.status == 'pending'
                  ? Wrap(
                      children: [
                        TextButton(onPressed: () => _payout(p, 'paid'), child: const Text('Versé')),
                        TextButton(
                          onPressed: () => _payout(p, 'rejected'),
                          child: const Text('Refuser', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    )
                  : null,
            ),
          const Divider(height: 32),
          const Text('Commandes', style: TextStyle(fontWeight: FontWeight.bold)),
          for (final o in s.orders)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(o.productName),
              subtitle: Text('${o.statusLabel} · Total ${Fees.money(o.total)}'
                  '${o.deliveryAddress != null ? '\n${o.deliveryAddress}' : ''}'),
              isThreeLine: o.deliveryAddress != null,
              trailing: PopupMenuButton<String>(
                onSelected: (v) => _order(o, v),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'paid', child: Text('Marquer payée')),
                  PopupMenuItem(value: 'shipped', child: Text('En livraison')),
                  PopupMenuItem(value: 'delivered', child: Text('Livrée')),
                  PopupMenuItem(value: 'cancelled', child: Text('Annuler')),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
