import 'package:flutter_application_1/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

/// Acción: "dame los productos que el usuario marcó como favoritos".
class GetFavoritesUseCase {
  final FavoriteRepository repository;

  const GetFavoritesUseCase({required this.repository});

  Future<List<Product>> execute() => repository.getFavorites();
}
