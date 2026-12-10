/// MODELO de un renglón del carrito (capa domain).
///
/// No es un `Product`: además de los datos del producto lleva `quantity`
/// (cuántas unidades hay en el carrito). Los campos coinciden con lo que
/// devuelve `GET /api/cart` según el Swagger.
class CartItem {
  final int productId;
  final String title;
  final double price;
  final String image;
  final String category;
  final int quantity;

  const CartItem({
    required this.productId,
    required this.title,
    required this.price,
    required this.image,
    required this.category,
    required this.quantity,
  });

  /// Precio de este renglón = precio unitario x cantidad.
  /// Es un `get`: se calcula al pedirlo, no se guarda.
  double get subtotal => price * quantity;
}
