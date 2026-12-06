import '../main.dart';
import '../models/product.dart';
import '../models/shop.dart';
import 'order_service.dart';

class Payout {
  final String id;
  final String userId;
  final double amount;
  final String phone;
  final String status; // pending | paid | rejected
  final DateTime? createdAt;

  Payout({
    required this.id,
    required this.userId,
    required this.amount,
    required this.phone,
    required this.status,
    this.createdAt,
  });

  factory Payout.fromMap(Map<String, dynamic> m) => Payout(
        id: m['id'] as String,
        userId: m['user_id'] as String,
        amount: (m['amount'] as num?)?.toDouble() ?? 0,
        phone: m['phone'] as String? ?? '',
        status: m['status'] as String? ?? 'pending',
        createdAt: m['created_at'] != null ? DateTime.tryParse(m['created_at'] as String) : null,
      );

  String get statusLabel =>
      status == 'paid' ? 'Versé' : (status == 'rejected' ? 'Refusé' : 'En attente');
}

class Wallet {
  final double pending; // vendu, pas encore livré
  final double earned; // livré
  final double requested; // retraits demandés ou déjà versés
  Wallet({required this.pending, required this.earned, required this.requested});

  double get available => earned - requested < 0 ? 0 : earned - requested;

  static Wallet compute(List<OrderItem> orders, List<Payout> payouts) {
    double pending = 0, earned = 0, requested = 0;
    for (final o in orders) {
      if (o.status == 'paid' || o.status == 'shipped') pending += o.sellerEarning;
      if (o.status == 'delivered') earned += o.sellerEarning;
    }
    for (final p in payouts) {
      if (p.status == 'pending' || p.status == 'paid') requested += p.amount;
    }
    return Wallet(pending: pending, earned: earned, requested: requested);
  }
}

class PayoutService {
  static Future<List<Payout>> mine() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    final r = await supabase
        .from('payouts')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    return (r as List).map((e) => Payout.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<List<Payout>> allForAdmin() async {
    final r = await supabase.from('payouts').select().order('created_at', ascending: false);
    return (r as List).map((e) => Payout.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<void> request(double amount, String phone) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Connexion requise');
    await supabase.from('payouts').insert({
      'user_id': userId,
      'amount': amount,
      'phone': phone,
      'status': 'pending',
    });
  }

  static Future<void> setStatus(String id, String status) async {
    await supabase.from('payouts').update({'status': status}).eq('id', id);
  }
}

class CartEntry {
  final String id;
  final Product product;
  final Shop shop;
  CartEntry({required this.id, required this.product, required this.shop});
}

class CartService {
  static Future<void> add(String productId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Connexion requise');
    await supabase.from('cart_items').upsert(
      {'user_id': userId, 'product_id': productId},
      onConflict: 'user_id,product_id',
    );
  }

  static Future<void> remove(String id) async {
    await supabase.from('cart_items').delete().eq('id', id);
  }

  static Future<List<CartEntry>> mine() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    final r = await supabase
        .from('cart_items')
        .select('id, products(*, shops(*))')
        .eq('user_id', userId)
        .order('created_at', ascending: false);
    final out = <CartEntry>[];
    for (final e in r as List) {
      final prod = e['products'] as Map<String, dynamic>?;
      if (prod == null) continue;
      final shopMap = prod['shops'] as Map<String, dynamic>?;
      if (shopMap == null) continue;
      out.add(CartEntry(
        id: e['id'] as String,
        product: Product.fromMap(prod),
        shop: Shop.fromMap(shopMap),
      ));
    }
    return out;
  }
}

class InterestRow {
  final String kind; // favoris | panier
  final String productName;
  final String userName;
  final String city;
  final DateTime? createdAt;
  InterestRow({
    required this.kind,
    required this.productName,
    required this.userName,
    required this.city,
    this.createdAt,
  });
}

class InterestService {
  /// Qui a mis mes produits en favoris / panier, et dans quelle ville (fonction SQL seller_interest).
  static Future<List<InterestRow>> mine() async {
    final r = await supabase.rpc('seller_interest');
    return (r as List)
        .map((e) => InterestRow(
              kind: e['kind'] as String? ?? '',
              productName: e['product_name'] as String? ?? '',
              userName: e['user_name'] as String? ?? 'Client',
              city: e['city'] as String? ?? 'ville non précisée',
              createdAt: e['created_at'] != null ? DateTime.tryParse(e['created_at'] as String) : null,
            ))
        .toList();
  }
}
