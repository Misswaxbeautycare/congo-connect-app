import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/fees.dart';
import '../services/order_service.dart';
import '../services/payment_service.dart';
import '../services/shipping_label_service.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late Future<List<OrderItem>> _purchases;
  late Future<List<OrderItem>> _sales;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _purchases = OrderQueries.myPurchases();
    _sales = OrderQueries.mySales();
  }

  Future<void> _change(String id, String status) async {
    try {
      await OrderQueries.setStatus(id, status);
      setState(_reload);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Mes commandes'),
          bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Color(0xFFD5A642),
              tabs: [Tab(text: 'Mes achats'), Tab(text: 'Mes ventes')]),
        ),
        body: TabBarView(
          children: [
            _list(_purchases, seller: false),
            _list(_sales, seller: true),
          ],
        ),
      ),
    );
  }

  Widget _list(Future<List<OrderItem>> future, {required bool seller}) {
    return FutureBuilder<List<OrderItem>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Erreur : ${snapshot.error}'));
        }
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return Center(
            child: Text(seller ? 'Aucune vente pour le moment.' : 'Aucun achat pour le moment.',
                style: const TextStyle(color: Colors.black54)),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => setState(_reload),
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            separatorBuilder: (_, __) => const Divider(height: 24),
            itemBuilder: (context, i) => _card(orders[i], seller),
          ),
        );
      },
    );
  }

  Widget _card(OrderItem o, bool seller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                width: 64,
                height: 64,
                child: o.photoUrl != null
                    ? CachedNetworkImage(imageUrl: o.photoUrl!, fit: BoxFit.cover)
                    : Container(color: Colors.grey.shade100),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(o.productName, style: const TextStyle(fontWeight: FontWeight.w600)),
                  if (o.shopName != null)
                    Text(o.shopName!, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(o.statusLabel,
                      style: TextStyle(
                        color: o.status == 'cancelled' ? Colors.red : const Color(0xFF102D55),
                        fontSize: 13,
                      )),
                ],
              ),
            ),
            Text(Fees.money(o.total), style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        if (seller && o.deliveryAddress != null) ...[
          const SizedBox(height: 8),
          Text('Livraison : ${o.deliveryAddress}', style: const TextStyle(fontSize: 13)),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (seller && o.status != 'cancelled' && o.status != 'pending_payment')
              OutlinedButton.icon(
                onPressed: () => ShippingLabelService.printLabel(context, o),
                icon: const Icon(Icons.local_shipping_outlined, size: 18),
                label: const Text('Étiquette d\'envoi'),
              ),
            if (seller && o.status == 'paid')
              OutlinedButton(onPressed: () => _change(o.id, 'shipped'), child: const Text('Marquer en livraison')),
            if (seller && o.status == 'shipped')
              OutlinedButton(onPressed: () => _change(o.id, 'delivered'), child: const Text('Marquer livrée')),
            if (!seller && o.status == 'shipped')
              OutlinedButton(onPressed: () => _change(o.id, 'delivered'), child: const Text('J\'ai bien reçu')),
            if (!seller && o.status == 'pending_payment' && PaymentConfig.enabled)
              FilledButton(
                onPressed: () async {
                  try {
                    await PaymentService.pay(o.id);
                  } catch (e) {
                    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
                  }
                },
                child: const Text('Payer maintenant'),
              ),
            if (!seller && o.status == 'pending_payment')
              TextButton(
                onPressed: () => _change(o.id, 'cancelled'),
                child: const Text('Annuler', style: TextStyle(color: Colors.red)),
              ),
          ],
        ),
      ],
    );
  }
}
