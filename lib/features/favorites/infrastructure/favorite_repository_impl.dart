import 'package:flutter_application_1/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_application_1/features/favorites/infrastructure/local/favorite_dao.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

/// Cumple el contrato `FavoriteRepository` apoyándose en el DAO de SQLite.
class FavoriteRepositoryImpl implements FavoriteRepository {
  final FavoriteDao dao;

  const FavoriteRepositoryImpl({required this.dao});

  @override
  Future<List<Product>> getFavorites() => dao.getFavorites();

  @override
  Future<void> addFavorite(Product product) => dao.addFavorite(product);

  @override
  Future<void> removeFavorite(int id) => dao.removeFavorite(id);
}
