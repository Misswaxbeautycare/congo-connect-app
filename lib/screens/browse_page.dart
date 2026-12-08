import 'package:flutter/material.dart';
import '../config/product_categories.dart';
import '../widgets/home_sections.dart';
import 'all_products_page.dart';
import 'search_page.dart';

/// "Parcourir" : catégories > sous-catégories > sous-sous-catégories.
/// Avec [selectMode] = true, sert à choisir une catégorie (renvoie son chemin).
class BrowsePage extends StatelessWidget {
  final bool selectMode;
  final VoidCallback? onSeeServices;
  const BrowsePage({super.key, this.selectMode = false, this.onSeeServices});

  Future<void> _open(BuildContext context, CatNode node) async {
    final r = await Navigator.of(context).push<String>(MaterialPageRoute(
      builder: (_) => BrowseLevelPage(node: node, path: node.name, selectMode: selectMode),
    ));
    if (r != null && context.mounted && selectMode) Navigator.of(context).pop(r);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(selectMode ? 'Choisir une catégorie' : 'Parcourir'),
        actions: [
          if (!selectMode)
            IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchPage())),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              for (final c in productCategories)
                InkWell(
                  onTap: () => _open(context, c),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: kLightGrey, borderRadius: BorderRadius.circular(16)),
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topLeft,
                          child: Text(c.name,
                              style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w600, color: kNavy)),
                        ),
                        Align(
                          alignment: Alignment.bottomRight,
                          child: Icon(c.icon, size: 40, color: kGold),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          if (!selectMode && onSeeServices != null) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onSeeServices,
              icon: const Icon(Icons.design_services_outlined),
              label: const Text('Services : coiffure, immobilier, santé…'),
              style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
            ),
          ],
        ],
      ),
    );
  }
}

class BrowseLevelPage extends StatelessWidget {
  final CatNode node;
  final String path;
  final bool selectMode;
  const BrowseLevelPage({super.key, required this.node, required this.path, required this.selectMode});

  Future<void> _pick(BuildContext context, String p) async {
    if (selectMode) {
      Navigator.of(context).pop(p);
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => AllProductsPage(category: p)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(node.name, overflow: TextOverflow.ellipsis)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.apps, color: kNavy),
            title: const Text('Tout'),
            onTap: () => _pick(context, path),
          ),
          const Divider(height: 1),
          for (final c in node.children) ...[
            ListTile(
              title: Text(c.name),
              trailing: c.isLeaf ? null : const Icon(Icons.chevron_right),
              onTap: () async {
                final p = '$path > ${c.name}';
                if (c.isLeaf) {
                  await _pick(context, p);
                } else {
                  final r = await Navigator.of(context).push<String>(MaterialPageRoute(
                    builder: (_) => BrowseLevelPage(node: c, path: p, selectMode: selectMode),
                  ));
                  if (r != null && context.mounted && selectMode) Navigator.of(context).pop(r);
                }
              },
            ),
            const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}
