import 'package:flutter/material.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../services/product_service.dart';
import '../widgets/product_card.dart';
import 'product_detail_page.dart';

/// Achat & revente : tous les produits (neufs et seconde main) des boutiques approuvées.
class AllProductsPage extends StatefulWidget {
  final String? category;
  const AllProductsPage({super.key, this.category});

  @override
  State<AllProductsPage> createState() => _AllProductsPageState();
}

class _AllProductsPageState extends State<AllProductsPage> {
  late final Future<List<({Product product, Shop shop})>> _future = ProductService.getLatest(limit: 100, categoryPrefix: widget.category);
  String _filter = 'all'; // all | new | used

  bool _isNew(Product p) => (p.condition ?? '').toLowerCase().startsWith('neuf');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category?.split(' > ').last ?? 'Achat & revente')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                for (final f in const [('all', 'Tout'), ('new', 'Neuf'), ('used', 'Seconde main')])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f.$2),
                      selected: _filter == f.$1,
                      onSelected: (_) => setState(() => _filter = f.$1),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: FutureBuilder<List<({Product product, Shop shop})>>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var items = snap.data ?? [];
                if (_filter == 'new') items = items.where((e) => _isNew(e.product)).toList();
                if (_filter == 'used') items = items.where((e) => !_isNew(e.product)).toList();
                if (items.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text('Aucun produit pour le moment.', style: TextStyle(color: Colors.black54)),
                    ),
                  );
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.6,
                  ),
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final it = items[i];
                    return ProductCard(
                      product: it.product,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => ProductDetailPage(product: it.product, shop: it.shop)),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
