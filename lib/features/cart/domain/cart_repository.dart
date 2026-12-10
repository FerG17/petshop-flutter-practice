import 'package:flutter_application_1/features/cart/domain/cart_item.dart';

/// CONTRATO del carrito (capa domain).
///
/// El carrito vive en el SERVIDOR (atado al usuario por su token), así que
/// cada operación es una llamada al API.
abstract class CartRepository {
  /// Devuelve los productos que hay ahora mismo en el carrito del usuario.
  Future<List<CartItem>> getCart();

  /// Fija la cantidad de un producto: si es mayor que 0 lo crea o actualiza;
  /// si es 0 lo ELIMINA del carrito (así lo define el Swagger).
  Future<void> setQuantity(int productId, int quantity);
}
