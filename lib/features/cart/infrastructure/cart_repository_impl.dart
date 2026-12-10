import 'package:flutter_application_1/features/cart/domain/cart_item.dart';
import 'package:flutter_application_1/features/cart/domain/cart_repository.dart';
import 'package:flutter_application_1/features/cart/infrastructure/remote/cart_api.dart';

/// Cumple el contrato `CartRepository` usando el API y traduce DTO -> CartItem.
class CartRepositoryImpl implements CartRepository {
  final CartApi api;

  const CartRepositoryImpl({required this.api});

  @override
  Future<List<CartItem>> getCart() async {
    final dtos = await api.getCart();

    return dtos
        .map(
          (dto) => CartItem(
            productId: dto.productId,
            title: dto.title,
            price: dto.price,
            image: dto.image,
            category: dto.category,
            quantity: dto.quantity,
          ),
        )
        .toList();
  }

  @override
  Future<void> setQuantity(int productId, int quantity) {
    return api.setQuantity(productId, quantity);
  }
}
