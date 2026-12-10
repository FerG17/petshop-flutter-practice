import 'package:flutter_application_1/features/cart/domain/cart_item.dart';
import 'package:flutter_application_1/features/cart/domain/cart_repository.dart';

/// Acción: "dame lo que hay en mi carrito".
class GetCartUseCase {
  final CartRepository repository;

  const GetCartUseCase({required this.repository});

  Future<List<CartItem>> execute() => repository.getCart();
}
