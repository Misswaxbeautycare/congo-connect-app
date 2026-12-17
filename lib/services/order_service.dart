import '../main.dart';
import '../config/fees.dart';
import '../models/product.dart';
import '../models/shop.dart';
import 'notification_service.dart';

class OrderService {
  /// Enregistre une commande. Le paiement est confirmé plus tard (webhook CinetPay).
  static Future<String> createOrder({
    required Product product,
    required Shop shop,
    required String deliveryAddress,
    required String buyerPhone,
  }) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Connexion requise');
    final item = product.price ?? 0;
    final fee = Fees.serviceFee(item);
    final total = item + fee + product.shippingFee;

    final inserted = await supabase.from('orders').insert({
      'product_id': product.id,
      'shop_id': shop.id,
      'buyer_id': userId,
      'item_price': item,
      'service_fee': fee,
      'shipping_fee': product.shippingFee,
      'total': total,
      'delivery_address': deliveryAddress,
      'buyer_phone': buyerPhone,
      'status': 'pending_payment',
    }).select('id').single();
    final orderId = inserted['id'] as String;

    final ownerId = shop.ownerId;
    if (ownerId == null) return orderId;
    try {
      await NotificationService.notifyUser(
        userId: ownerId,
        title: 'Nouvelle commande',
        body: '${product.name} — à livrer : $deliveryAddress',
      );
    } catch (_) {}
    return orderId;
  }
}

class OrderItem {
  final String id;
  final String productName;
  final String? photoUrl;
  final String? shopName;
  final double total;
  final double serviceFee;
  final String status;
  final String? deliveryAddress;
  final String? buyerPhone;
  final DateTime? createdAt;
  final double itemPrice;
  final double shippingFee;
  final String? ownerId;
  final String? shopAddress;
  final String? shopPhone;

  OrderItem({
    required this.id,
    required this.productName,
    this.photoUrl,
    this.shopName,
    required this.total,
    required this.serviceFee,
    required this.status,
    this.deliveryAddress,
    this.buyerPhone,
    this.createdAt,
    this.itemPrice = 0,
    this.shippingFee = 0,
    this.ownerId,
    this.shopAddress,
    this.shopPhone,
  });

  /// Ce que gagne le vendeur : produit + livraison (hors frais de service).
  double get sellerEarning => itemPrice + shippingFee;

  factory OrderItem.fromMap(Map<String, dynamic> m) {
    final product = m['products'] as Map<String, dynamic>?;
    final shop = m['shops'] as Map<String, dynamic>?;
    return OrderItem(
      id: m['id'] as String,
      productName: product?['name'] as String? ?? 'Produit supprimé',
      photoUrl: product?['photo_url'] as String?,
      shopName: shop?['name'] as String?,
      total: (m['total'] as num?)?.toDouble() ?? 0,
      serviceFee: (m['service_fee'] as num?)?.toDouble() ?? 0,
      status: m['status'] as String? ?? 'pending_payment',
      deliveryAddress: m['delivery_address'] as String?,
      buyerPhone: m['buyer_phone'] as String?,
      createdAt: m['created_at'] != null ? DateTime.tryParse(m['created_at'] as String) : null,
      itemPrice: (m['item_price'] as num?)?.toDouble() ?? 0,
      shippingFee: (m['shipping_fee'] as num?)?.toDouble() ?? 0,
      ownerId: shop?['owner_id'] as String?,
      shopAddress: shop?['address'] as String?,
      shopPhone: shop?['phone'] as String?,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'paid':
        return 'Payée';
      case 'shipped':
        return 'En livraison';
      case 'delivered':
        return 'Livrée';
      case 'cancelled':
        return 'Annulée';
      default:
        return 'Paiement en attente';
    }
  }
}

class OrderQueries {
  static const _select = '*, products(name, photo_url), shops(name, owner_id, address, phone)';

  static Future<List<OrderItem>> myPurchases() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    final r = await supabase
        .from('orders')
        .select(_select)
        .eq('buyer_id', userId)
        .order('created_at', ascending: false);
    return (r as List).map((e) => OrderItem.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Commandes reçues sur les boutiques dont je suis propriétaire.
  static Future<List<OrderItem>> mySales() async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return [];
    final shops = await supabase.from('shops').select('id').eq('owner_id', userId);
    final ids = (shops as List).map((s) => s['id'] as String).toList();
    if (ids.isEmpty) return [];
    final r = await supabase
        .from('orders')
        .select(_select)
        .inFilter('shop_id', ids)
        .order('created_at', ascending: false);
    return (r as List).map((e) => OrderItem.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<List<OrderItem>> allForAdmin() async {
    final r = await supabase.from('orders').select(_select).order('created_at', ascending: false);
    return (r as List).map((e) => OrderItem.fromMap(e as Map<String, dynamic>)).toList();
  }

  static Future<void> setStatus(String orderId, String status) async {
    await supabase.from('orders').update({'status': status}).eq('id', orderId);
  }

  static Future<void> cancel(String orderId) => setStatus(orderId, 'cancelled');

  /// Pour l'admin : nombre de commandes et marge cumulée (commandes payées).
  static Future<({int count, double margin})> adminTotals() async {
    final r = await supabase.from('orders').select('status, service_fee');
    final rows = r as List;
    double margin = 0;
    for (final o in rows) {
      final s = o['status'] as String?;
      if (s == 'paid' || s == 'shipped' || s == 'delivered') {
        margin += (o['service_fee'] as num?)?.toDouble() ?? 0;
      }
    }
    return (count: rows.length, margin: margin);
  }
}
