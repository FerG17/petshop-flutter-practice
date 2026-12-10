import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/cart/application/get_cart_use_case.dart';
import 'package:flutter_application_1/features/cart/application/update_cart_item_use_case.dart';
import 'package:flutter_application_1/features/cart/domain/cart_item.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

/// ViewModel del carrito: guarda lo que muestra la pestaña Carrito y expone
/// las acciones (agregar, subir/bajar cantidad, eliminar).
///
/// La regla de oro: DESPUÉS de cada cambio se vuelve a pedir el carrito al
/// servidor, así la pantalla siempre muestra lo que el servidor realmente tiene.
class CartViewModel extends ChangeNotifier {
  final GetCartUseCase getCart;
  final UpdateCartItemUseCase updateCartItem;

  CartViewModel({required this.getCart, required this.updateCartItem});

  List<CartItem> items = [];
  bool isLoading = false;
  String? errorMessage;

  /// Total del carrito = suma de los subtotales de cada renglón.
  double get total => items.fold(0, (sum, item) => sum + item.subtotal);

  /// Cuántas unidades de este producto hay ya en el carrito (0 si ninguna).
  int quantityOf(int productId) {
    for (final item in items) {
      if (item.productId == productId) return item.quantity;
    }
    return 0;
  }

  /// Pide el carrito al servidor. Se llama al abrir la pestaña Carrito.
  Future<void> load({bool showSpinner = true}) async {
    if (showSpinner) {
      isLoading = true;
      notifyListeners();
    }
    errorMessage = null;

    try {
      items = await getCart.execute();
    } catch (error) {
      errorMessage = describeError(error);
    }

    isLoading = false;
    notifyListeners();
  }

  /// "Agregar al carrito" desde el detalle del producto.
  /// Suma la cantidad elegida a la que ya había y respeta el stock.
  /// Devuelve `true` si salió bien, para que la pantalla muestre el aviso.
  Future<bool> addToCart(Product product, int quantity) async {
    // Sin stock no se puede agregar nada (además evita un rango inválido en clamp).
    if (product.stock <= 0) {
      errorMessage = 'This product is out of stock.';
      notifyListeners();
      return false;
    }
    // clamp(1, stock) mantiene el resultado entre 1 y el stock disponible.
    final newQuantity =
        (quantityOf(product.id) + quantity).clamp(1, product.stock).toInt();
    return _setQuantity(product.id, newQuantity);
  }

  /// Botones + y - del carrito. `delta` es +1 o -1. Bajar a 0 elimina el producto.
  Future<void> changeQuantity(CartItem item, int delta) async {
    final newQuantity = item.quantity + delta;
    if (newQuantity < 0) return;
    await _setQuantity(item.productId, newQuantity);
  }

  /// Botón de eliminar: cantidad 0 = el servidor quita el producto.
  Future<void> remove(CartItem item) async {
    await _setQuantity(item.productId, 0);
  }

  Future<bool> _setQuantity(int productId, int quantity) async {
    try {
      await updateCartItem.execute(productId, quantity);
    } catch (error) {
      errorMessage = describeError(error);
      notifyListeners();
      return false;
    }
    // Sin círculo de carga: la lista se actualiza "en silencio".
    await load(showSpinner: false);
    return errorMessage == null;
  }
}
