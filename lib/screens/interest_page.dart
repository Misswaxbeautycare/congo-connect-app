import 'package:flutter/material.dart';
import '../services/wallet_service.dart';

/// Pour le vendeur : qui a mis ses produits en favoris ou en panier, et dans quelle ville.
class InterestPage extends StatelessWidget {
  const InterestPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Intérêt des clients')),
      body: FutureBuilder<List<InterestRow>>(
        future: InterestService.mine(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur : ${snapshot.error}'));
          }
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) {
            return const Center(
              child: Text('Personne n\'a encore ajouté tes produits.',
                  style: TextStyle(color: Colors.black54)),
            );
          }
          return ListView.separated(
            itemCount: rows.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, i) {
              final r = rows[i];
              final isCart = r.kind == 'panier';
              return ListTile(
                leading: Icon(isCart ? Icons.shopping_cart_outlined : Icons.favorite,
                    color: isCart ? const Color(0xFF0057B8) : const Color(0xFFE53935)),
                title: Text(r.productName),
                subtitle: Text('${r.userName} · ${r.city}'),
                trailing: Text(isCart ? 'Panier' : 'Favori', style: const TextStyle(fontSize: 12)),
              );
            },
          );
        },
      ),
    );
  }
}
