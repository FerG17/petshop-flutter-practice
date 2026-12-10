import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/favorites/application/get_favorites_use_case.dart';
import 'package:flutter_application_1/features/favorites/application/toggle_favorite_use_case.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';

/// ViewModel de favoritos.
///
/// `extends ChangeNotifier` le regala `notifyListeners()`: cada vez que algo
/// cambia, avisa a las pantallas que lo escuchan (con `ListenableBuilder`) para
/// que se redibujen. Es UNA sola instancia compartida (singleton en get_it), por
/// eso el corazón del detalle y la pestaña Favoritos siempre están sincronizados.
class FavoritesViewModel extends ChangeNotifier {
  final GetFavoritesUseCase getFavorites;
  final ToggleFavoriteUseCase toggleFavorite;

  FavoritesViewModel({
    required this.getFavorites,
    required this.toggleFavorite,
  }) {
    load(); // al crearse, lee los favoritos guardados en SQLite
  }

  List<Product> favorites = [];
  bool isLoading = false;
  String? errorMessage;

  /// ¿Este producto está marcado como favorito?
  bool isFavorite(int id) => favorites.any((product) => product.id == id);

  Future<void> load() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners(); // 1) avisa: "estoy cargando"

    try {
      favorites = await getFavorites.execute();
    } catch (error) {
      errorMessage = describeError(error);
    }

    isLoading = false;
    notifyListeners(); // 2) avisa: "ya terminé"
  }

  /// Marca o desmarca el producto y refresca la lista.
  Future<void> toggle(Product product) async {
    try {
      await toggleFavorite.execute(product);
      favorites = await getFavorites.execute();
      errorMessage = null;
    } catch (error) {
      errorMessage = describeError(error);
    }
    notifyListeners();
  }
}
