import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/fees.dart';
import '../main.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../services/chat_service.dart';
import '../services/wallet_service.dart';
import '../services/offer_service.dart';
import '../widgets/favorite_heart.dart';
import '../widgets/report_dialog.dart';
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
    if (product.isSold) return;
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

  Future<void> _buy(BuildContext context) async {
    if (product.isSold) return;
    if (supabase.auth.currentUser == null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    final negotiated = await OfferService.acceptedPrice(product.id);
    final p = (negotiated != null && negotiated < (product.price ?? double.infinity)) ? product.withPrice(negotiated) : product;
    if (!context.mounted) return;
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CheckoutPage(product: p, shop: shop),
    ));
  }

  Future<void> _makeOffer(BuildContext context) async {
    if (supabase.auth.currentUser == null) {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()));
      return;
    }
    final price = product.price ?? 0;
    final ctrl = TextEditingController();
    final amount = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Faire une offre'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prix affiché : ${Fees.money(price)}. Ton offre doit être d\'au moins ${Fees.money(price * 0.5)}.',
                style: const TextStyle(fontSize: 13, color: Colors.black54)),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Ton prix (€)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(ctrl.text.trim().replaceAll(',', '.'));
              if (v == null || v < price * 0.5 || v >= price) {
                ScaffoldMessenger.of(ctx).showSnackBar(
                  SnackBar(content: Text('Entre un prix entre ${Fees.money(price * 0.5)} et ${Fees.money(price)}.')),
                );
                return;
              }
              Navigator.pop(ctx, v);
            },
            child: const Text('Envoyer l\'offre'),
          ),
        ],
      ),
    );
    if (amount == null) return;
    try {
      await OfferService.make(product: product, shop: shop, amount: amount);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Offre envoyée. Le vendeur te répond dans la messagerie.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Offre impossible : $e')));
      }
    }
  }

  Widget _details() {
    final rows = <(String, String?)>[
      ('Catégorie', product.category),
      ('État', product.condition),
      ('Taille', product.size),
      ('Couleur', product.color),
      ('Matière', product.material),
      ('Marque', product.brand),
    ].where((r) => (r.$2 ?? '').isNotEmpty).toList();
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final r in rows)
            Chip(
              label: Text('${r.$1} : ${r.$2}', style: const TextStyle(fontSize: 12.5)),
              backgroundColor: const Color(0xFFE9EDF3),
              side: BorderSide.none,
            ),
        ],
      ),
    );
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
                if (product.isSold)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0xFF102D55), borderRadius: BorderRadius.circular(20)),
                    child: const Text('Vendu', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  )
                else if (product.quantity > 1)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text('${product.quantity} disponibles', style: const TextStyle(color: Colors.black54)),
                  ),
                const SizedBox(height: 12),
                if (price != null) ...[
                  Text(Fees.money(price), style: const TextStyle(fontSize: 15, color: Colors.black54)),
                  Row(
                    children: [
                      Text(
                        '${Fees.money(Fees.buyerPrice(price))} Frais inclus',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF102D55)),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.verified_user_outlined, size: 20, color: Color(0xFF102D55)),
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
          _details(),
          if (supabase.auth.currentUser != null && shop.ownerId == supabase.auth.currentUser!.id)
            FutureBuilder<int>(
              future: OfferService.favoriteCount(product.id),
              builder: (context, snap) => Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                child: Row(children: [
                  const Icon(Icons.favorite, color: Color(0xFFE53935), size: 18),
                  const SizedBox(width: 6),
                  Text('${snap.data ?? 0} personne(s) ont ajouté ce produit en favori',
                      style: const TextStyle(fontSize: 13)),
                ]),
              ),
            ),
          if (!product.isSold && shop.ownerId != supabase.auth.currentUser?.id)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ça t\'intéresse ?', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.black26),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Row(children: [
                          FavoriteHeart(itemType: 'product', itemId: product.id),
                          const SizedBox(width: 2),
                          const Text('Favori', style: TextStyle(fontSize: 13)),
                        ]),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openChat(context),
                          icon: const Icon(Icons.chat_bubble_outline, size: 18),
                          label: const Text('Message'),
                        ),
                      ),
                      if (price != null) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: supabase.auth.currentUser == null
                                ? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginPage()))
                                : () => _makeOffer(context),
                            icon: const Icon(Icons.local_offer_outlined, size: 18),
                            label: const Text('Offre'),
                          ),
                        ),
                      ],
                    ],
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
                const Icon(Icons.shield_outlined, color: Color(0xFF102D55)),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Achète en toute sécurité : tu paies dans l\'application et le vendeur '
                    'n\'est payé qu\'une fois ta commande remise.\n\n'
                    'Attention : tout paiement ou échange effectué EN DEHORS de l\'application '
                    'n\'est pas protégé et CONNECT N GO n\'en est pas responsable. '
                    'Seules les ventes payées dans l\'application sont garanties.',
                    style: TextStyle(color: Colors.black87, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          Center(
            child: TextButton.icon(
              onPressed: () => showReportDialog(context, itemType: 'shop', itemId: shop.id),
              icon: const Icon(Icons.flag_outlined, size: 16, color: Colors.black45),
              label: const Text('Signaler ce vendeur ou cette annonce',
                  style: TextStyle(color: Colors.black45, fontSize: 12.5)),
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
                    onPressed: product.isSold ? null : () => _addToCart(context),
                    child: const Text('Ajouter au panier'),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 50,
                  child: FilledButton(
                    onPressed: product.isSold ? null : () => _buy(context),
                    child: Text(product.isSold ? 'Vendu' : 'Acheter', style: const TextStyle(fontSize: 16)),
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
          Icon(icon, size: 18, color: const Color(0xFF102D55)),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(color: Color(0xFF102D55))),
        ],
      ),
    );
  }
}
