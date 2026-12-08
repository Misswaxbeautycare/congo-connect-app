import '../main.dart';
import '../models/product.dart';
import '../models/shop.dart';

class ProductService {
  static Future<List<Product>> getProductsForShop(String shopId) async {
    final response = await supabase
        .from('products')
        .select()
        .eq('shop_id', shopId)
        .order('created_at', ascending: true);
    return (response as List)
        .map((item) => Product.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  /// Derniers produits publiés par des boutiques approuvées (accueil).
  static Future<List<({Product product, Shop shop})>> getLatest({int limit = 10, String? categoryPrefix}) async {
    var q = supabase.from('products').select('*, shops!inner(*)').eq('shops.status', 'approved');
    if (categoryPrefix != null && categoryPrefix.isNotEmpty) {
      q = q.ilike('category', '$categoryPrefix%');
    }
    final response = await q.order('created_at', ascending: false).limit(limit);
    final out = <({Product product, Shop shop})>[];
    for (final item in (response as List)) {
      final map = item as Map<String, dynamic>;
      final shopMap = map['shops'];
      if (shopMap is Map<String, dynamic>) {
        out.add((product: Product.fromMap(map), shop: Shop.fromMap(shopMap)));
      }
    }
    return out;
  }

  static Future<void> addProduct({
    required String shopId,
    required String name,
    double? price,
    String? photoUrl,
    String? description,
    double shippingFee = 0,
    String? category,
    String? color,
    String? material,
    String? size,
    String? condition,
    String? brand,
    int quantity = 1,
  }) async {
    await supabase.from('products').insert({
      'shop_id': shopId,
      'name': name,
      'price': price,
      'photo_url': photoUrl,
      'description': description,
      'shipping_fee': shippingFee,
      'category': category,
      'color': color,
      'material': material,
      'size': size,
      'condition': condition,
      'brand': brand,
      'quantity': quantity,
    });
  }

  static Future<void> deleteProduct(String productId) async {
    await supabase.from('products').delete().eq('id', productId);
  }
}
