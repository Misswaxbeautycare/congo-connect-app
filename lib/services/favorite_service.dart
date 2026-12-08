import '../main.dart';
import 'notification_service.dart';

class FavoriteService {
  static Future<Set<String>> getFavoriteIds(String itemType) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return {};
    final response = await supabase
        .from('favorites')
        .select('item_id')
        .eq('user_id', userId)
        .eq('item_type', itemType);
    return (response as List).map((e) => e['item_id'] as String).toSet();
  }

  static Future<bool> isFavorite(String itemType, String itemId) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return false;
    final response = await supabase
        .from('favorites')
        .select('id')
        .eq('user_id', userId)
        .eq('item_type', itemType)
        .eq('item_id', itemId)
        .maybeSingle();
    return response != null;
  }

  static Future<void> toggleFavorite(String itemType, String itemId, bool isFavorite) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;
    if (isFavorite) {
      await supabase.from('favorites').insert({
        'user_id': userId,
        'item_type': itemType,
        'item_id': itemId,
      });
      if (itemType == 'product') await _notifySeller(itemId);
    } else {
      await supabase
          .from('favorites')
          .delete()
          .eq('user_id', userId)
          .eq('item_type', itemType)
          .eq('item_id', itemId);
    }
  }

  /// Prévient le vendeur qu'un produit a été ajouté en favori (sans révéler l'identité).
  static Future<void> _notifySeller(String productId) async {
    try {
      final r = await supabase.from('products').select('name, shops(owner_id)').eq('id', productId).maybeSingle();
      final ownerId = (r?['shops'] as Map?)?['owner_id'] as String?;
      if (ownerId == null || ownerId == supabase.auth.currentUser?.id) return;
      await NotificationService.notifyUser(
        userId: ownerId,
        title: 'Nouveau favori ❤',
        body: 'Quelqu\'un a ajouté « ${r?['name']} » à ses favoris. Pense à proposer un petit geste !',
      );
    } catch (_) {}
  }

  static Future<List<String>> getFavoriteShopIds() async {
    final ids = await getFavoriteIds('shop');
    return ids.toList();
  }

  static Future<List<String>> getFavoritePropertyIds() async {
    final ids = await getFavoriteIds('property');
    return ids.toList();
  }
}
