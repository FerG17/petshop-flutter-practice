import 'package:flutter_application_1/core/app_database.dart';
import 'package:flutter_application_1/core/session.dart';
import 'package:flutter_application_1/features/auth/application/login_use_case.dart';
import 'package:flutter_application_1/features/auth/domain/auth_repository.dart';
import 'package:flutter_application_1/features/auth/infrastructure/auth_repository_impl.dart';
import 'package:flutter_application_1/features/auth/infrastructure/remote/auth_api.dart';
import 'package:flutter_application_1/features/auth/presentation/auth_view_model.dart';
import 'package:flutter_application_1/features/cart/application/get_cart_use_case.dart';
import 'package:flutter_application_1/features/cart/application/update_cart_item_use_case.dart';
import 'package:flutter_application_1/features/cart/domain/cart_repository.dart';
import 'package:flutter_application_1/features/cart/infrastructure/cart_repository_impl.dart';
import 'package:flutter_application_1/features/cart/infrastructure/remote/cart_api.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/application/get_favorites_use_case.dart';
import 'package:flutter_application_1/features/favorites/application/toggle_favorite_use_case.dart';
import 'package:flutter_application_1/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_application_1/features/favorites/infrastructure/favorite_repository_impl.dart';
import 'package:flutter_application_1/features/favorites/infrastructure/local/favorite_dao.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/application/get_products_use_case.dart';
import 'package:flutter_application_1/features/products/domain/product_repository.dart';
import 'package:flutter_application_1/features/products/infrastructure/product_repository_impl.dart';
import 'package:flutter_application_1/features/products/infrastructure/remote/product_api.dart';
import 'package:flutter_application_1/features/products/presentation/products_view_model.dart';
import 'package:get_it/get_it.dart';

/// El "almacén de objetos" de la app (service locator).
///
/// NO se conecta a internet ni trae datos: solo sabe FABRICAR y ENTREGAR los
/// objetos que cada pantalla necesita. Se usa así: `getIt<ProductsViewModel>()`.
final getIt = GetIt.instance;

/// Registra las "recetas" de todos los objetos. Se llama UNA vez en `main()`.
///
///  - registerLazySingleton: el objeto se crea la PRIMERA vez que alguien lo
///    pide (lazy) y después se reutiliza el mismo siempre (singleton).
///  - El tipo entre `< >` es la "etiqueta" con la que se pide. Se registra la
///    interfaz (ProductRepository) pero se fabrica la implementación
///    (ProductRepositoryImpl): quien lo pide no sabe cómo funciona por dentro.
void setupDependencies() {
  // ---- Piezas compartidas (core) ----
  getIt.registerLazySingleton<Session>(() => Session());
  getIt.registerLazySingleton<AppDatabase>(() => AppDatabase());

  // ---- auth ----
  getIt.registerLazySingleton<AuthApi>(() => AuthApi());
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(api: getIt<AuthApi>()),
  );
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(
      repository: getIt<AuthRepository>(),
      session: getIt<Session>(),
    ),
  );
  getIt.registerLazySingleton<AuthViewModel>(
    () => AuthViewModel(loginUseCase: getIt<LoginUseCase>()),
  );

  // ---- products ----
  getIt.registerLazySingleton<ProductApi>(() => ProductApi());
  getIt.registerLazySingleton<ProductRepository>(
    () => ProductRepositoryImpl(api: getIt<ProductApi>()),
  );
  getIt.registerLazySingleton<GetProductsUseCase>(
    () => GetProductsUseCase(repository: getIt<ProductRepository>()),
  );
  getIt.registerLazySingleton<ProductsViewModel>(
    () => ProductsViewModel(getProducts: getIt<GetProductsUseCase>()),
  );

  // ---- favorites (SQLite) ----
  getIt.registerLazySingleton<FavoriteDao>(
    () => FavoriteDao(appDatabase: getIt<AppDatabase>()),
  );
  getIt.registerLazySingleton<FavoriteRepository>(
    () => FavoriteRepositoryImpl(dao: getIt<FavoriteDao>()),
  );
  getIt.registerLazySingleton<GetFavoritesUseCase>(
    () => GetFavoritesUseCase(repository: getIt<FavoriteRepository>()),
  );
  getIt.registerLazySingleton<ToggleFavoriteUseCase>(
    () => ToggleFavoriteUseCase(repository: getIt<FavoriteRepository>()),
  );
  getIt.registerLazySingleton<FavoritesViewModel>(
    () => FavoritesViewModel(
      getFavorites: getIt<GetFavoritesUseCase>(),
      toggleFavorite: getIt<ToggleFavoriteUseCase>(),
    ),
  );

  // ---- cart (API con token) ----
  getIt.registerLazySingleton<CartApi>(
    () => CartApi(session: getIt<Session>()),
  );
  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(api: getIt<CartApi>()),
  );
  getIt.registerLazySingleton<GetCartUseCase>(
    () => GetCartUseCase(repository: getIt<CartRepository>()),
  );
  getIt.registerLazySingleton<UpdateCartItemUseCase>(
    () => UpdateCartItemUseCase(repository: getIt<CartRepository>()),
  );
  getIt.registerLazySingleton<CartViewModel>(
    () => CartViewModel(
      getCart: getIt<GetCartUseCase>(),
      updateCartItem: getIt<UpdateCartItemUseCase>(),
    ),
  );
}
