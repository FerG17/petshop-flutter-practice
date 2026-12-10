/// DTO de un renglón del carrito, tal como lo manda el servidor.
///
/// JSON de cada elemento de `results` en `GET /api/cart` (según el Swagger):
/// {"productId":1,"title":"...","price":42.5,"image":"...","category":"Dog","quantity":2}
class CartItemDto {
  final int productId;
  final String title;
  final double price;
  final String image;
  final String category;
  final int quantity;

  const CartItemDto({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.category,
    required this.quantity,
  });

  factory CartItemDto.fromJson(Map<String, dynamic> json) {
    return CartItemDto(
      productId: json['productId'] as int,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      image: (json['image'] ?? '') as String,
      category: (json['category'] ?? '') as String,
      quantity: json['quantity'] as int,
    );
  }
}
