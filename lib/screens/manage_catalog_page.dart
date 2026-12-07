import 'package:flutter/material.dart';
import '../models/shop.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import '../widgets/photo_picker_field.dart';
import '../widgets/product_card.dart';

class ManageCatalogPage extends StatefulWidget {
  final Shop shop;

  const ManageCatalogPage({super.key, required this.shop});

  @override
  State<ManageCatalogPage> createState() => _ManageCatalogPageState();
}

class _ManageCatalogPageState extends State<ManageCatalogPage> {
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _future = ProductService.getProductsForShop(widget.shop.id);
  }

  Future<void> _deleteProduct(Product product) async {
    await ProductService.deleteProduct(product.id);
    setState(_load);
  }

  Future<void> _openAddProductSheet(int currentCount) async {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descController = TextEditingController();
    final shippingController = TextEditingController();
    String? photoUrl;
    bool saving = false;

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16, right: 16, top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + MediaQuery.of(context).padding.bottom + 24,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Ajouter un produit',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    PhotoPickerField(
                      folder: 'products',
                      label: 'Photo du produit',
                      onImageUploaded: (url) => setSheetState(() => photoUrl = url),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Nom du produit'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Prix (optionnel)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: shippingController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Frais de livraison locale (0 = gratuite)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      maxLines: 2,
                      decoration: const InputDecoration(labelText: 'Description (optionnel)'),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: saving
                          ? null
                          : () async {
                              if (nameController.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Écris le nom du produit.')),
                                );
                                return;
                              }
                              setSheetState(() => saving = true);
                              try {
                                await ProductService.addProduct(
                                  shopId: widget.shop.id,
                                  name: nameController.text.trim(),
                                  price: double.tryParse(priceController.text.trim().replaceAll(',', '.')),
                                  photoUrl: photoUrl,
                                  description: descController.text.trim(),
                                  shippingFee: double.tryParse(shippingController.text.trim().replaceAll(',', '.')) ?? 0,
                                );
                                if (context.mounted) Navigator.pop(context, true);
                              } catch (e) {
                                setSheetState(() => saving = false);
                                if (context.mounted) {
                                  showDialog(
                                    context: context,
                                    builder: (_) => AlertDialog(
                                      title: const Text("Le produit n'a pas été ajouté"),
                                      content: SelectableText('$e'),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('OK'),
                                        ),
                                      ],
                                    ),
                                  );
                                }
                              }
                            },
                      child: Text(saving ? 'Ajout en cours...' : 'Ajouter au catalogue'),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (added == true) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Catalogue — ${widget.shop.name}')),
      body: FutureBuilder<List<Product>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final products = snapshot.data ?? [];
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${products.length} produit(s) · Ajout gratuit, le client paie les frais',
                        style: const TextStyle(color: Colors.black54, fontSize: 13),
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: () => _openAddProductSheet(products.length),
                      icon: const Icon(Icons.add),
                      label: const Text('Ajouter'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: products.isEmpty
                    ? const Center(
                        child: Text('Aucun produit pour le moment.',
                            style: TextStyle(color: Colors.black54)),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.6,
                        ),
                        itemCount: products.length,
                        itemBuilder: (context, i) {
                          final p = products[i];
                          return ProductCard(product: p, onDelete: () => _deleteProduct(p));
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
