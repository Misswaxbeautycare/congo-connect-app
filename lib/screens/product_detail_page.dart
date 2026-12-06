import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/fees.dart';
import '../main.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../services/chat_service.dart';
import '../services/wallet_service.dart';
import '../widgets/favorite_heart.dart';
import 'chat_conversation_page.dart';
import 'checkout_page.dart';
import 'login_page.dart';

class ProductDetailPage extends StatelessWidget {
  final Product product;
  final Shop shop;

  const ProductDetailPage({super.key, required this.product, required this.shop});

  Future<void> _openChat(BuildContext context) async {
    if (supabase.auth.currentUser == null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    final id = await ChatService.getOrCreateConversation(shop.id);
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChatConversationPage(conversationId: id, title: shop.name),
    ));
  }

  Future<void> _addToCart(BuildContext context) async {
    if (supabase.auth.currentUser == null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    try {
      await CartService.add(product.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ajouté au panier')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
      }
    }
  }

  void _buy(BuildContext context) {
    if (supabase.auth.currentUser == null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CheckoutPage(product: product, shop: shop),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final price = product.price;
    return Scaffold(
      appBar: AppBar(
        title: Text(product.name, overflow: TextOverflow.ellipsis),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FavoriteHeart(itemType: 'product', itemId: product.id),
          ),
        ],
      ),
      body: ListView(
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: product.photoUrl != null
                ? CachedNetworkImage(imageUrl: product.photoUrl!, fit: BoxFit.cover)
                : Container(color: Colors.grey.shade100),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                const SizedBox(height: 12),
                if (price != null) ...[
                  Text(Fees.money(price), style: const TextStyle(fontSize: 15, color: Colors.black54)),
                  Row(
                    children: [
                      Text(
                        '${Fees.money(Fees.buyerPrice(price))} Frais inclus',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF0057B8)),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.verified_user_outlined, size: 20, color: Color(0xFF0057B8)),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                if (product.shippingFee == 0)
                  _Tag(icon: Icons.local_shipping_outlined, text: 'Livraison locale gratuite')
                else
                  _Tag(
                    icon: Icons.local_shipping_outlined,
                    text: 'Livraison locale : ${Fees.money(product.shippingFee)}',
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          if ((product.description ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Description', style: TextStyle(color: Colors.black54)),
                  const SizedBox(height: 8),
                  Text(product.description!),
                ],
              ),
            ),
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              radius: 26,
              backgroundImage: shop.logoUrl != null ? CachedNetworkImageProvider(shop.logoUrl!) : null,
              child: shop.logoUrl == null ? const Icon(Icons.storefront) : null,
            ),
            title: Text(shop.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Row(
              children: [
                const Icon(Icons.star, size: 16, color: Colors.amber),
                const SizedBox(width: 4),
                Text('${shop.ratingAvg.toStringAsFixed(1)} (${shop.ratingCount})'),
              ],
            ),
            trailing: OutlinedButton(onPressed: () => _openChat(context), child: const Text('Message')),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.shield_outlined, color: Color(0xFF0057B8)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Achète en toute sécurité : tu paies dans l\'application et le vendeur '
                    'n\'est payé qu\'une fois ta commande remise.',
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 90),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => _addToCart(context),
                    child: const Text('Ajouter au panier'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: () => _buy(context),
                    child: const Text('Acheter', style: TextStyle(fontSize: 16)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Tag({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1FB),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF0057B8)),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Color(0xFF0057B8))),
        ],
      ),
    );
  }
}
