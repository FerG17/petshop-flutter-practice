import 'package:flutter_application_1/features/products/domain/product.dart';

/// CONTRATO de favoritos (capa domain).
///
/// Guarda el PRODUCTO COMPLETO (no solo el id) para que la pestaña funcione
/// aunque no haya internet. Reutiliza el modelo `Product` de la feature products.
abstract class FavoriteRepository {
  Future<List<Product>> getFavorites();
  Future<void> addFavorite(Product product);
  Future<void> removeFavorite(int id);
}
