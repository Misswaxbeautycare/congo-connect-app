import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../config/fees.dart';
import '../models/product.dart';
import 'favorite_heart.dart';

/// Carte produit au style Vinted : photo, nom, prix, prix frais inclus.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ProductCard({super.key, required this.product, this.onTap, this.onDelete});

  @override
  Widget build(BuildContext context) {
    final price = product.price;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  product.photoUrl != null
                      ? CachedNetworkImage(imageUrl: product.photoUrl!, fit: BoxFit.cover)
                      : Container(color: Colors.grey.shade100),
                  if (product.isSold)
                    Container(
                      color: Colors.white.withOpacity(0.55),
                      alignment: Alignment.center,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFF102D55), borderRadius: BorderRadius.circular(20)),
                        child: const Text('VENDU',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      ),
                    ),
                  if (onDelete == null)
                    Positioned(
                      right: 6,
                      bottom: 6,
                      child: FavoriteHeart(itemType: 'product', itemId: product.id, size: 18),
                    ),
                  if (onDelete != null)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: InkWell(
                        onTap: onDelete,
                        child: const CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.delete_outline, size: 18, color: Colors.red),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(product.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, color: Colors.black54)),
          if (price != null) ...[
            const SizedBox(height: 2),
            Text(Fees.money(price), style: const TextStyle(fontSize: 13, color: Colors.black54)),
            Row(
              children: [
                Text(
                  '${Fees.money(Fees.buyerPrice(price))} incl.',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF102D55)),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.verified_user_outlined, size: 15, color: Color(0xFF102D55)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
