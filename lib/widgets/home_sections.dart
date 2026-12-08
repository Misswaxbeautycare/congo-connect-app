import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../main.dart';
import '../config/fees.dart';
import '../models/product.dart';
import '../models/shop.dart';
import '../screens/all_products_page.dart';
import '../screens/category_page.dart';
import '../screens/listings_page.dart';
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

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: kLightGrey,
        border: Border.all(color: const Color(0xFFD5DBE6)),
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
                  style: TextStyle(color: Color(0xFF9A7418), fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Connecter le monde,\nsimplifier la vie.',
            style: TextStyle(color: kNavy, fontSize: 26, fontWeight: FontWeight.bold, height: 1.15),
          ),
          const SizedBox(height: 8),
          Text(
            'Achetez, vendez, trouvez un professionnel ou un logement.',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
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
          decoration: BoxDecoration(
            color: kLightGrey,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: kGold, width: 1.5),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.apps_rounded, color: kNavy, size: 36),
              SizedBox(height: 8),
              Text(
                'Tous les services',
                style: TextStyle(color: kNavy, fontWeight: FontWeight.bold),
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
        color: kLightGrey,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kGold, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Vous êtes professionnel ou commerçant ?',
            style: TextStyle(color: kNavy, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Créez votre boutique gratuitement et touchez des clients en Afrique et en Europe.',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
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

/// Barre de recherche « pilule » façon Airbnb.
class SearchPill extends StatelessWidget {
  const SearchPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(40),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SearchPage())),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: const Color(0xFFD5DBE6)),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 14, offset: const Offset(0, 4))],
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search, color: kNavy),
              SizedBox(width: 10),
              Text('Commencer ma recherche', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Chip {
  final String emoji;
  final String label;
  final String? moduleKey;
  const _Chip(this.emoji, this.label, this.moduleKey);
}

const List<_Chip> _homeChips = [
  _Chip('🌍', 'Tout voir', null),
  _Chip('👗', 'Mode', 'mode_couture'),
  _Chip('🏠', 'Immobilier', 'immobilier'),
  _Chip('💄', 'Beauté', 'beaute'),
  _Chip('🍽️', 'Restauration', 'restaurants_alimentation'),
  _Chip('🏥', 'Santé', 'sante'),
  _Chip('📱', 'Électronique', 'electronique_reparation'),
  _Chip('🎉', 'Événements', 'evenementiel'),
  _Chip('📚', 'Formation', 'education'),
  _Chip('💼', 'Emploi', 'recrutement_emploi'),
];

/// Rangée d'onglets-pastilles façon Airbnb (Tout voir, Mode, Immobilier...).
class CategoryChips extends StatelessWidget {
  const CategoryChips({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _homeChips.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final c = _homeChips[i];
          final selected = c.moduleKey == null;
          return InkWell(
            borderRadius: BorderRadius.circular(30),
            onTap: c.moduleKey == null
                ? null
                : () {
                    final key = c.moduleKey!;
                    Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => key == 'immobilier' ? const PropertiesPage() : CategoryPage(moduleKey: key),
                    ));
                  },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: selected ? kLightGrey : Colors.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: selected ? kNavy : const Color(0xFFD5DBE6), width: selected ? 1.5 : 1),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              alignment: Alignment.center,
              child: Row(
                children: [
                  Text(c.emoji, style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 8),
                  Text(c.label, style: TextStyle(fontWeight: selected ? FontWeight.bold : FontWeight.w500, color: kNavy)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Services populaires (pastilles) : mène à la catégorie correspondante.
class PopularServices extends StatelessWidget {
  const PopularServices({super.key});

  static const _items = <(String, String, String)>[
    ('💇', 'Coiffure', 'beaute'),
    ('🧵', 'Couture', 'mode_couture'),
    ('🍲', 'Traiteur', 'restaurants_alimentation'),
    ('📸', 'Photographe', 'evenementiel'),
    ('🔧', 'Réparation téléphone', 'electronique_reparation'),
    ('🚚', 'Transport', 'transport'),
    ('⚡', 'Électricité et énergie', 'energie'),
    ('🛡️', 'Sécurité', 'securite'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Services populaires'),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final it in _items)
                InkWell(
                  borderRadius: BorderRadius.circular(30),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => CategoryPage(moduleKey: it.$3)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: const Color(0xFFD5DBE6)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(it.$1, style: const TextStyle(fontSize: 17)),
                        const SizedBox(width: 8),
                        Text(it.$2, style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}


/// Les 3 entrées principales : Achat & revente, Troc, Objets gratuits & dons.
class MainThreeTiles extends StatelessWidget {
  const MainThreeTiles({super.key});

  @override
  Widget build(BuildContext context) {
    Widget tile(String title, String subtitle, List<IconData> icons, VoidCallback onTap) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          height: 112,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: kLightGrey,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: kGold.withOpacity(0.7), width: 1.2),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(color: kNavy, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.end,
                children: [
                  for (final i in icons)
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                      child: Icon(i, color: kNavy, size: 22),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
    }

    void go(Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          tile('Achat & revente', 'Seconde main ou neuf',
              const [Icons.checkroom, Icons.shopping_bag_outlined, Icons.chair_alt_outlined, Icons.watch_outlined],
              () => go(const AllProductsPage())),
          const SizedBox(height: 12),
          tile('Troc', 'Ordinateurs, téléphones, voitures et autres',
              const [Icons.laptop_mac, Icons.smartphone, Icons.directions_car_outlined, Icons.more_horiz],
              () => go(const ListingsPage(type: 'troc'))),
          const SizedBox(height: 12),
          tile('Objets gratuits & dons', 'Donne ou récupère gratuitement',
              const [Icons.volunteer_activism_outlined, Icons.card_giftcard],
              () => go(const ListingsPage(type: 'don'))),
        ],
      ),
    );
  }
}
