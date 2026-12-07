import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../main.dart';
import '../config/app_links.dart';
import '../screens/about_page.dart';
import '../screens/ad_request_page.dart';
import '../screens/business_page.dart';
import '../screens/create_shop_page.dart';
import '../screens/legal_notice_page.dart';
import '../screens/listings_page.dart';
import '../screens/login_page.dart';
import '../screens/premium_page.dart';
import '../screens/privacy_policy_page.dart';
import '../screens/properties_page.dart';
import '../screens/terms_page.dart';
import 'home_sections.dart';
import 'sell_banner.dart';

/// Pied de page de l'accueil, inspiré d'Airbnb : sections de liens,
/// langue/devise, réseaux sociaux, mentions légales.
class AppFooter extends StatelessWidget {
  final VoidCallback onSeeAllCategories;
  const AppFooter({super.key, required this.onSeeAllCategories});

  void _go(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  Future<void> _open(String url) async {
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Widget _title(String text) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 6),
        child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: kNavy)),
      );

  Widget _link(String label, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(label, style: const TextStyle(fontSize: 14, color: Colors.black87)),
        ),
      );

  Widget _social(IconData icon, String url) {
    if (url.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: InkWell(
        onTap: () => _open(url),
        child: Icon(icon, color: kNavy, size: 26),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loggedIn = supabase.auth.currentUser != null;
    final hasSocial = AppLinks.facebook.isNotEmpty ||
        AppLinks.instagram.isNotEmpty ||
        AppLinks.tiktok.isNotEmpty ||
        AppLinks.linkedin.isNotEmpty;
    return Container(
      width: double.infinity,
      color: kLightGrey,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Assistance'),
          _link('Nous contacter', () => _open('mailto:${AppLinks.supportEmail}?subject=Aide')),
          _link('Signaler un problème', () => _open('mailto:${AppLinks.supportEmail}?subject=Signalement')),
          const Divider(height: 28),
          _title('Vendre et proposer vos services'),
          _link('Créer ma boutique', () => _go(context, loggedIn ? const CreateShopPage() : const LoginPage())),
          _link('Publier une annonce', () => SellBanner.showOptions(context)),
          _link('Boutique Premium', () => _go(context, const PremiumPage())),
          _link('Compte Business', () => _go(context, const BusinessPage())),
          _link('Demander une publicité', () => _go(context, const AdRequestPage())),
          const Divider(height: 28),
          _title('Découvrir'),
          _link('Toutes les catégories', onSeeAllCategories),
          _link('Immobilier', () => _go(context, const PropertiesPage())),
          _link('Dons gratuits', () => _go(context, const ListingsPage(type: 'don'))),
          _link('Troc et vente rapide', () => _go(context, const ListingsPage(type: 'troc'))),
          const Divider(height: 28),
          _title('CONNECT N GO'),
          _link('À propos', () => _go(context, const AboutPage())),
          const Divider(height: 28),
          Row(
            children: [
              const Icon(Icons.language, size: 20, color: kNavy),
              const SizedBox(width: 8),
              const Text('Français', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 20),
              const Text('€ EUR', style: TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
          if (hasSocial) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                _social(Icons.facebook, AppLinks.facebook),
                _social(Icons.camera_alt_outlined, AppLinks.instagram),
                _social(Icons.music_note, AppLinks.tiktok),
                _social(Icons.work_outline, AppLinks.linkedin),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text('© ${DateTime.now().year} CONNECT N GO', style: TextStyle(color: Colors.grey.shade700, fontSize: 13)),
          const SizedBox(height: 6),
          Wrap(
            children: [
              InkWell(
                onTap: () => _go(context, const PrivacyPolicyPage()),
                child: const Padding(padding: EdgeInsets.only(right: 4), child: Text('Confidentialité', style: TextStyle(fontSize: 13, decoration: TextDecoration.underline))),
              ),
              const Text('·  '),
              InkWell(
                onTap: () => _go(context, const TermsPage()),
                child: const Padding(padding: EdgeInsets.only(right: 4), child: Text('Conditions générales', style: TextStyle(fontSize: 13, decoration: TextDecoration.underline))),
              ),
              const Text('·  '),
              InkWell(
                onTap: () => _go(context, const LegalNoticePage()),
                child: const Text('Mentions légales', style: TextStyle(fontSize: 13, decoration: TextDecoration.underline)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
