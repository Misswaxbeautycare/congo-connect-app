import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/fees.dart';
import '../services/wallet_service.dart';
import 'checkout_page.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  late Future<List<CartEntry>> _future;

  @override
  void initState() {
    super.initState();
    _future = CartService.mine();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: FutureBuilder<List<CartEntry>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final items = snapshot.data ?? [];
          if (items.isEmpty) {
            return const Center(
              child: Text('Ton panier est vide.', style: TextStyle(color: Colors.black54)),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 24),
            itemBuilder: (context, i) {
              final e = items[i];
              final price = e.product.price ?? 0;
              return Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 70,
                      height: 70,
                      child: e.product.photoUrl != null
                          ? CachedNetworkImage(imageUrl: e.product.photoUrl!, fit: BoxFit.cover)
                          : Container(color: Colors.grey.shade100),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(e.product.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                        Text(e.shop.name, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                        Text('${Fees.money(Fees.buyerPrice(price))} incl.',
                            style: const TextStyle(color: Color(0xFF0057B8), fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      FilledButton(
                        onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => CheckoutPage(product: e.product, shop: e.shop),
                        )),
                        child: const Text('Acheter'),
                      ),
                      TextButton(
                        onPressed: () async {
                          await CartService.remove(e.id);
                          setState(() => _future = CartService.mine());
                        },
                        child: const Text('Retirer', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}
