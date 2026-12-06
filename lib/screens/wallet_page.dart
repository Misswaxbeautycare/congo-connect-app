import 'package:flutter/material.dart';
import '../config/fees.dart';
import '../services/order_service.dart';
import '../services/wallet_service.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({super.key});

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  late Future<(List<OrderItem>, List<Payout>)> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = () async {
      final orders = await OrderQueries.mySales();
      final payouts = await PayoutService.mine();
      return (orders, payouts);
    }();
  }

  Future<void> _requestPayout(Wallet w) async {
    final amountCtrl = TextEditingController(text: w.available.toStringAsFixed(2));
    final phoneCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Demander un retrait'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Montant (€)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Numéro Mobile Money pour recevoir'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Demander')),
        ],
      ),
    );
    if (ok != true) return;
    final amount = double.tryParse(amountCtrl.text.trim().replaceAll(',', '.')) ?? 0;
    if (amount <= 0 || amount > w.available || phoneCtrl.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Montant ou numéro invalide.')),
        );
      }
      return;
    }
    try {
      await PayoutService.request(amount, phoneCtrl.text.trim());
      if (mounted) setState(_load);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon portefeuille')),
      body: FutureBuilder<(List<OrderItem>, List<Payout>)>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final (orders, payouts) = snapshot.data!;
          final w = Wallet.compute(orders, payouts);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF102D55),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Disponible', style: TextStyle(color: Colors.white70)),
                    Text(Fees.money(w.available),
                        style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    Text('En attente de livraison : ${Fees.money(w.pending)}',
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: w.available > 0 ? () => _requestPayout(w) : null,
                icon: const Icon(Icons.account_balance_wallet_outlined),
                label: const Text('Demander un retrait'),
              ),
              const SizedBox(height: 8),
              const Text(
                'Le montant devient disponible quand la commande est livrée. '
                'Il comprend le prix du produit et la livraison.',
                style: TextStyle(color: Colors.black54, fontSize: 12.5),
              ),
              const SizedBox(height: 24),
              const Text('Retraits', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (payouts.isEmpty)
                const Text('Aucun retrait.', style: TextStyle(color: Colors.black54)),
              for (final p in payouts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.north_east),
                  title: Text(Fees.money(p.amount)),
                  subtitle: Text(p.phone),
                  trailing: Text(p.statusLabel),
                ),
            ],
          );
        },
      ),
    );
  }
}
