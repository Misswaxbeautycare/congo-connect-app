import '../main.dart';
import '../config/fees.dart';
import '../models/product.dart';
import '../models/shop.dart';
import 'notification_service.dart';

class OrderService {
  /// Enregistre une commande. Le paiement est confirmé plus tard (webhook CinetPay).
  static Future<void> createOrder({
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

    await supabase.from('orders').insert({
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
    });

    final ownerId = shop.ownerId;
    if (ownerId == null) return;
    try {
      await NotificationService.notifyUser(
        userId: ownerId,
        title: 'Nouvelle commande',
        body: '${product.name} — à livrer : $deliveryAddress',
      );
    } catch (_) {}
  }
}
