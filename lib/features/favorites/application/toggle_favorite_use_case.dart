import 'package:flutter_application_1/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

/// Acción: "marcar o desmarcar un producto como favorito" (un solo botón hace
/// las dos cosas, por eso se llama toggle = alternar).
///
/// También sirve para ELIMINAR desde la pestaña Favoritos: ahí el producto ya
/// es favorito, así que alternarlo lo quita.
class ToggleFavoriteUseCase {
  final FavoriteRepository repository;

  const ToggleFavoriteUseCase({required this.repository});

  Future<void> execute(Product product) async {
    final favorites = await repository.getFavorites();
    final alreadyFavorite = favorites.any((item) => item.id == product.id);

    if (alreadyFavorite) {
      await repository.removeFavorite(product.id);
    } else {
      await repository.addFavorite(product);
    }
  }
}
