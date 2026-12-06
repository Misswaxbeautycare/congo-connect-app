import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../main.dart';
import '../config/fees.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../screens/category_page.dart';
import '../screens/create_shop_page.dart';
import '../screens/login_page.dart';
import '../screens/product_detail_page.dart';
import '../screens/properties_page.dart';
import '../screens/search_page.dart';
import '../services/product_service.dart';

const Color kNavy = Color(0xFF102D55);
const Color kGold = Color(0xFFD5A642);
const Color kLightGrey = Color(0xFFE9EDF3);

/// Grande bannière d'accueil : slogan + recherche « Que recherchez-vous ? / Où ? ».
class HeroBanner extends StatelessWidget {
  const HeroBanner({super.key});

  void _search(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchPage()));
  }

  Widget _field(BuildContext context, IconData icon, String hint) {
    return InkWell(
      onTap: () => _search(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: kNavy, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(hint, style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0B2142), kNavy, Color(0xFF1E4A85)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset('assets/images/logo.png', width: 32, height: 32),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'AFRIQUE · EUROPE · INTERNATIONAL',
                  style: TextStyle(color: kGold, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Connecter le monde,\nsimplifier la vie.',
            style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.15),
          ),
          const SizedBox(height: 8),
          Text(
            'Achetez, vendez, trouvez un professionnel ou un logement.',
            style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
          ),
          const SizedBox(height: 18),
          _field(context, Icons.search, 'Que recherchez-vous ?'),
          const SizedBox(height: 10),
          _field(context, Icons.place_outlined, 'Où ? (ville, quartier)'),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kGold,
                foregroundColor: kNavy,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _search(context),
              child: const Text('Rechercher', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoCat {
  final String label;
  final String asset;
  final String moduleKey;
  const _PhotoCat(this.label, this.asset, this.moduleKey);
}

const List<_PhotoCat> _photoCats = [
  _PhotoCat('Mode et marketplace', 'assets/images/cat_mode.jpg', 'mode_couture'),
  _PhotoCat('Immobilier', 'assets/images/cat_immobilier.jpg', 'immobilier'),
  _PhotoCat('Santé', 'assets/images/cat_sante.jpg', 'sante'),
  _PhotoCat('Services à domicile', 'assets/images/cat_domicile.jpg', 'artisanat'),
  _PhotoCat('Beauté', 'assets/images/cat_beaute.jpg', 'beaute'),
  _PhotoCat('Restauration', 'assets/images/cat_restauration.jpg', 'restaurants_alimentation'),
  _PhotoCat('Formation', 'assets/images/cat_formation.jpg', 'education'),
];

/// Catégories illustrées par des photographies (images d'illustration).
class PhotoCategoryGrid extends StatelessWidget {
  final VoidCallback onSeeAll;
  const PhotoCategoryGrid({super.key, required this.onSeeAll});

  void _open(BuildContext context, String key) {
    if (key == 'immobilier') {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PropertiesPage()));
    } else {
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => CategoryPage(moduleKey: key)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      for (final c in _photoCats)
        InkWell(
          onTap: () => _open(context, c.moduleKey),
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.asset(c.asset, fit: BoxFit.cover),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, kNavy.withOpacity(0.85)],
                      stops: const [0.45, 1],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Text(
                  c.label,
                  maxLines: 2,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ),
            ],
          ),
        ),
      InkWell(
        onTap: onSeeAll,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          decoration: BoxDecoration(color: kNavy, borderRadius: BorderRadius.circular(16)),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.apps_rounded, color: kGold, size: 36),
              SizedBox(height: 8),
              Text(
                'Tous les services',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.25,
        children: tiles,
      ),
    );
  }
}

/// Titre de section : texte bleu nuit avec petit filet doré.
class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(width: 4, height: 18, decoration: BoxDecoration(color: kGold, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: kNavy)),
        ],
      ),
    );
  }
}

/// Nouveautés : derniers produits publiés (vraies données uniquement).
class LatestProductsSection extends StatefulWidget {
  const LatestProductsSection({super.key});

  @override
  State<LatestProductsSection> createState() => _LatestProductsSectionState();
}

class _LatestProductsSectionState extends State<LatestProductsSection> {
  late final Future<List<({Product product, Shop shop})>> _future = ProductService.getLatest();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<({Product product, Shop shop})>>(
      future: _future,
      builder: (context, snap) {
        final items = snap.data ?? [];
        if (items.isEmpty) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle('Nouveautés'),
            const SizedBox(height: 12),
            SizedBox(
              height: 230,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final p = items[i].product;
                  final shop = items[i].shop;
                  final price = p.price;
                  return InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => ProductDetailPage(product: p, shop: shop)),
                    ),
                    child: SizedBox(
                      width: 150,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: SizedBox(
                                width: double.infinity,
                                child: p.photoUrl != null
                                    ? CachedNetworkImage(imageUrl: p.photoUrl!, fit: BoxFit.cover)
                                    : Container(color: kLightGrey),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                          Text(shop.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                          if (price != null)
                            Text(
                              Fees.money(Fees.buyerPrice(price)),
                              style: const TextStyle(color: kNavy, fontWeight: FontWeight.bold, fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }
}

/// Bannière d'inscription des professionnels.
class ProRegisterBanner extends StatelessWidget {
  const ProRegisterBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kNavy,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kGold, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vous êtes professionnel ou commerçant ?',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Créez votre boutique gratuitement et touchez des clients en Afrique et en Europe.',
            style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 13),
          ),
          const SizedBox(height: 14),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: kGold, foregroundColor: kNavy),
            onPressed: () {
              final loggedIn = supabase.auth.currentUser != null;
              Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => loggedIn ? const CreateShopPage() : const LoginPage(),
              ));
            },
            child: const Text('Créer ma boutique', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
