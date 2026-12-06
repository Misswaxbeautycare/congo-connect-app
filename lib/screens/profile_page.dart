import 'package:flutter/material.dart';
import '../config/admin_config.dart';
import '../config/fees.dart';
import '../main.dart';
import '../services/order_service.dart';
import '../services/wallet_service.dart';
import 'about_page.dart';
import 'account_page.dart';
import 'admin_page.dart';
import 'ad_request_page.dart';
import 'business_page.dart';
import 'cart_page.dart';
import 'favorites_page.dart';
import 'interest_page.dart';
import 'login_page.dart';
import 'my_appointments_page.dart';
import 'my_listings_page.dart';
import 'orders_page.dart';
import 'premium_page.dart';
import 'wallet_page.dart';

/// Page Profil façon Vinted : tout ce qui concerne le compte au même endroit.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String _name = '';
  String? _avatar;
  double? _balance;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    try {
      final p = await supabase
          .from('profiles')
          .select('display_name, avatar_url')
          .eq('id', userId)
          .maybeSingle();
      if (mounted) {
        setState(() {
          _name = (p?['display_name'] as String?) ?? '';
          _avatar = p?['avatar_url'] as String?;
        });
      }
    } catch (_) {}
    try {
      final orders = await OrderQueries.mySales();
      final payouts = await PayoutService.mine();
      final w = Wallet.compute(orders, payouts);
      if (mounted) setState(() => _balance = w.available);
    } catch (_) {}
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page)).then((_) => _load());
  }

  Widget _tile(IconData icon, String title, Widget page, {String? trailing}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title, style: const TextStyle(fontSize: 16)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null) Text(trailing, style: const TextStyle(color: Colors.black54)),
          const Icon(Icons.chevron_right),
        ],
      ),
      onTap: () => _open(page),
    );
  }

  Widget _gap() => Container(height: 12, color: const Color(0xFFF0F3F4));

  @override
  Widget build(BuildContext context) {
    final user = supabase.auth.currentUser;
    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.person_outline, size: 64, color: Colors.black38),
                const SizedBox(height: 12),
                const Text('Connecte-toi pour acheter, vendre et suivre tes commandes.',
                    textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => _open(const LoginPage()),
                  child: const Text('Se connecter / Créer un compte'),
                ),
                const SizedBox(height: 24),
                TextButton(
                  onPressed: () => _open(const AboutPage()),
                  child: const Text('À propos et informations légales'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final displayName = _name.isNotEmpty ? _name : (user.email ?? 'Mon profil');
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: InkWell(
              onTap: () => _open(const AccountPage()),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.grey.shade200,
                      backgroundImage: _avatar != null ? NetworkImage(_avatar!) : null,
                      child: _avatar == null ? const Icon(Icons.person, size: 32) : null,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(displayName,
                              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          const Text('Modifier mon profil', style: TextStyle(color: Colors.black54)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _gap(),
          _tile(Icons.favorite_border, 'Articles favoris', const FavoritesPage()),
          _tile(Icons.shopping_cart_outlined, 'Mon panier', const CartPage()),
          _gap(),
          _tile(Icons.account_balance_wallet_outlined, 'Mon porte-monnaie', const WalletPage(),
              trailing: _balance == null ? null : Fees.money(_balance!)),
          _tile(Icons.receipt_long_outlined, 'Mes ventes et achats', const OrdersPage()),
          _tile(Icons.visibility_outlined, 'Intérêt des clients', const InterestPage()),
          _tile(Icons.list_alt_outlined, 'Mes annonces', const MyListingsPage()),
          _tile(Icons.event_note_outlined, 'Mes rendez-vous', const MyAppointmentsPage()),
          _gap(),
          _tile(Icons.campaign_outlined, 'Outils de promotion', const AdRequestPage()),
          _tile(Icons.workspace_premium_outlined, 'Boutique Premium', const PremiumPage()),
          _tile(Icons.apartment, 'Compte Business', const BusinessPage()),
          if (AdminConfig.isAdmin(user.email)) ...[
            _gap(),
            _tile(Icons.admin_panel_settings_outlined, 'Administration', const AdminPage()),
          ],
          _gap(),
          _tile(Icons.settings_outlined, 'Paramètres du compte', const AccountPage()),
          _tile(Icons.info_outline, 'À propos et informations légales', const AboutPage()),
        ],
      ),
    );
  }
}
