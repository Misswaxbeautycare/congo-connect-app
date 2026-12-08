class Product {
  final String id;
  final String shopId;
  final String name;
  final double? price;
  final String? photoUrl;
  final String? description;
  final double shippingFee;
  final String? category;
  final String? color;
  final String? material;
  final String? size;
  final String? condition;
  final String? brand;
  final int quantity;

  Product({
    required this.id,
    required this.shopId,
    required this.name,
    this.price,
    this.photoUrl,
    this.description,
    this.shippingFee = 0,
    this.category,
    this.color,
    this.material,
    this.size,
    this.condition,
    this.brand,
    this.quantity = 1,
  });

  bool get isSold => quantity <= 0;

  Product withPrice(double p) => Product(
        id: id, shopId: shopId, name: name, price: p, photoUrl: photoUrl,
        description: description, shippingFee: shippingFee, category: category,
        color: color, material: material, size: size, condition: condition, brand: brand, quantity: quantity,
      );

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as String,
      shopId: map['shop_id'] as String,
      name: map['name'] as String? ?? '',
      price: (map['price'] as num?)?.toDouble(),
      photoUrl: map['photo_url'] as String?,
      description: map['description'] as String?,
      shippingFee: (map['shipping_fee'] as num?)?.toDouble() ?? 0,
      category: map['category'] as String?,
      color: map['color'] as String?,
      material: map['material'] as String?,
      size: map['size'] as String?,
      condition: map['condition'] as String?,
      brand: map['brand'] as String?,
      quantity: (map['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
