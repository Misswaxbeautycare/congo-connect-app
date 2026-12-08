import '../main.dart';
import '../config/fees.dart';
import '../models/product.dart';
import '../models/shop.dart';
import 'chat_service.dart';

class Offer {
  final String id;
  final String productId;
  final String buyerId;
  final double amount;
  final String status; // pending | accepted | declined
  final String? productName;

  Offer({
    required this.id,
    required this.productId,
    required this.buyerId,
    required this.amount,
    required this.status,
    this.productName,
  });

  factory Offer.fromMap(Map<String, dynamic> m) => Offer(
        id: m['id'] as String,
        productId: m['product_id'] as String,
        buyerId: m['buyer_id'] as String,
        amount: (m['amount'] as num).toDouble(),
        status: m['status'] as String? ?? 'pending',
        productName: (m['products'] as Map?)?['name'] as String?,
      );
}

class OfferService {
  /// Le client propose un prix : une offre est créée et un message part au vendeur.
  static Future<void> make({required Product product, required Shop shop, required double amount}) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) throw Exception('Connexion requise');
    final convId = await ChatService.getOrCreateConversation(shop.id);
    await supabase.from('offers').insert({
      'product_id': product.id,
      'shop_id': shop.id,
      'conversation_id': convId,
      'buyer_id': userId,
      'amount': amount,
      'status': 'pending',
    });
    await ChatService.sendMessage(
      convId,
      'Offre de ${Fees.money(amount)} pour « ${product.name} » (prix affiché : ${Fees.money(product.price ?? 0)})',
      system: true,
    );
  }

  static Future<List<Offer>> forConversation(String conversationId) async {
    final r = await supabase
        .from('offers')
        .select('*, products(name)')
        .eq('conversation_id', conversationId)
        .order('created_at', ascending: false)
        .limit(10);
    return (r as List).map((e) => Offer.fromMap(e as Map<String, dynamic>)).toList();
  }

  /// Le vendeur accepte ou refuse ; un message automatique prévient le client.
  static Future<void> respond(Offer o, String conversationId, bool accept) async {
    await supabase.from('offers').update({'status': accept ? 'accepted' : 'declined'}).eq('id', o.id);
    await ChatService.sendMessage(
      conversationId,
      accept
          ? 'Offre acceptée : ${Fees.money(o.amount)} pour « ${o.productName ?? 'ce produit'} ». Tu peux maintenant acheter à ce prix.'
          : 'Offre refusée pour « ${o.productName ?? 'ce produit'} ».',
      system: true,
    );
  }

  /// Prix négocié accepté pour ce produit (côté acheteur), sinon null.
  static Future<double?> acceptedPrice(String productId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return null;
    final r = await supabase
        .from('offers')
        .select('amount')
        .eq('product_id', productId)
        .eq('buyer_id', userId)
        .eq('status', 'accepted')
        .order('created_at', ascending: false)
        .limit(1);
    final list = r as List;
    if (list.isEmpty) return null;
    return (list.first['amount'] as num).toDouble();
  }

  /// Nombre de personnes ayant mis ce produit en favori (visible par le vendeur).
  static Future<int> favoriteCount(String productId) async {
    try {
      final r = await supabase.rpc('product_favorite_count', params: {'pid': productId});
      return (r as num?)?.toInt() ?? 0;
    } catch (_) {
      return 0;
    }
  }
}
