import 'package:flutter_application_1/features/cart/domain/cart_repository.dart';

/// Acción: "cambia la cantidad de este producto en mi carrito".
/// Con cantidad 0 el producto se elimina del carrito.
class UpdateCartItemUseCase {
  final CartRepository repository;

  const UpdateCartItemUseCase({required this.repository});

  Future<void> execute(int productId, int quantity) {
    return repository.setQuantity(productId, quantity);
  }
}
