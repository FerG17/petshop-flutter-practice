import 'package:flutter_application_1/core/session.dart';
import 'package:flutter_application_1/features/auth/application/login_use_case.dart';
import 'package:flutter_application_1/features/auth/presentation/auth_view_model.dart';
import 'package:flutter_application_1/features/auth/presentation/login_page.dart';
import 'package:flutter_application_1/features/cart/application/get_cart_use_case.dart';
import 'package:flutter_application_1/features/cart/application/update_cart_item_use_case.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_page.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/application/get_favorites_use_case.dart';
import 'package:flutter_application_1/features/favorites/application/toggle_favorite_use_case.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_page.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/application/get_products_use_case.dart';
import 'package:flutter_application_1/features/products/presentation/product_detail_page.dart';
import 'package:flutter_application_1/features/products/presentation/products_page.dart';
import 'package:flutter_application_1/features/products/presentation/products_view_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

// Pruebas de PANTALLAS: se dibuja cada pantalla y se comprueba lo que se ve.
void main() {
  CartViewModel buildCart(FakeCartRepository repository) => CartViewModel(
        getCart: GetCartUseCase(repository: repository),
        updateCartItem: UpdateCartItemUseCase(repository: repository),
      );

  FavoritesViewModel buildFavorites(FakeFavoriteRepository repository) =>
      FavoritesViewModel(
        getFavorites: GetFavoritesUseCase(repository: repository),
        toggleFavorite: ToggleFavoriteUseCase(repository: repository),
      );

  testWidgets('Login shows a clear message when the fields are empty', (tester) async {
    final viewModel = AuthViewModel(
      loginUseCase: LoginUseCase(repository: FakeAuthRepository(), session: Session()),
    );
    await tester.pumpWidget(MaterialApp(home: LoginPage(viewModel: viewModel)));

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter your email and your password.'), findsOneWidget);
  });

  testWidgets('Login shows "Invalid email or password." on bad credentials', (tester) async {
    final viewModel = AuthViewModel(
      loginUseCase: LoginUseCase(repository: FakeAuthRepository(), session: Session()),
    );
    await tester.pumpWidget(MaterialApp(home: LoginPage(viewModel: viewModel)));

    await tester.enterText(find.byType(TextField).at(0), 'user@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'wrong');
    await tester.tap(find.text('Sign in'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Invalid email or password.'), findsOneWidget);
  });

  testWidgets('Products list shows name and price of every product', (tester) async {
    final products = ProductsViewModel(
      getProducts: GetProductsUseCase(repository: FakeProductRepository()),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductsPage(
            viewModel: products,
            favoritesViewModel: buildFavorites(FakeFavoriteRepository()),
            cartViewModel: buildCart(FakeCartRepository()),
          ),
        ),
      ),
    );
    await tester.pump(); // termina la carga simulada
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Royal Canin Maxi Puppy'), findsOneWidget);
    expect(find.text('\$42.50'), findsOneWidget);
    expect(find.text('Whiskas Adult Chicken Flavor'), findsOneWidget);
  });

  testWidgets('Products shows an error message and a Retry button when loading fails',
      (tester) async {
    final products = ProductsViewModel(
      getProducts: GetProductsUseCase(repository: FakeProductRepository(fail: true)),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProductsPage(
            viewModel: products,
            favoritesViewModel: buildFavorites(FakeFavoriteRepository()),
            cartViewModel: buildCart(FakeCartRepository()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Could not load the products'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('Detail screen: favorite button toggles and cart button adds', (tester) async {
    final favorites = buildFavorites(FakeFavoriteRepository());
    final cartRepository = FakeCartRepository();
    final cart = buildCart(cartRepository);

    // Pantalla de tamaño parecido a un teléfono real (400 x 900 lógicos).
    await tester.binding.setSurfaceSize(const Size(400, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailPage(
          product: sampleProducts.first,
          favoritesViewModel: favorites,
          cartViewModel: cart,
        ),
      ),
    );
    await tester.pump();

    // Se ven todos los datos que pide el enunciado para el detalle.
    expect(find.text('Dry food for large breed puppies.'), findsOneWidget);
    expect(find.text('Stock: 25'), findsOneWidget);
    expect(find.text('\$42.50'), findsOneWidget);

    // Control de cantidad: sube a 3.
    await tester.tap(find.byIcon(Icons.add));
    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();
    expect(find.text('3'), findsOneWidget);

    // Agregar a favoritos (el botón está siempre visible en la barra inferior).
    await tester.tap(find.text('Add to favorites'));
    await tester.pump();
    await tester.pump();
    expect(find.text('Remove from favorites'), findsOneWidget);

    // Agregar al carrito con cantidad 3.
    await tester.tap(find.text('Add to cart'));
    await tester.pump();
    await tester.pump();
    expect(cartRepository.store[1]?.quantity, 3);
    expect(find.text('Added to your cart.'), findsOneWidget);
  });

  testWidgets('Favorites tab lists favorites and removes one with the delete button',
      (tester) async {
    final repository = FakeFavoriteRepository();
    repository.store[1] = sampleProducts.first;
    final favorites = buildFavorites(repository);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FavoritesPage(
            viewModel: favorites,
            cartViewModel: buildCart(FakeCartRepository()),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Royal Canin Maxi Puppy'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(repository.store, isEmpty); // también se borró de la "base de datos"
    expect(find.textContaining('You have no favorites yet'), findsOneWidget);
  });

  testWidgets('Cart tab shows items, +/- controls and the total', (tester) async {
    final repository = FakeCartRepository();
    final cart = buildCart(repository);
    await cart.addToCart(sampleProducts[0], 2); // 85.00
    await cart.addToCart(sampleProducts[1], 1); // 25.90

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CartPage(viewModel: cart))),
    );
    await tester.pump();

    expect(find.text('Total'), findsOneWidget);
    expect(find.text('\$110.90'), findsOneWidget);

    // Pulsar "+" en el primer renglón sube la cantidad a 3 (3 x 42.5 = 127.5).
    await tester.tap(find.byIcon(Icons.add).first);
    await tester.pump();
    await tester.pump();
    expect(cart.quantityOf(1), 3);
    expect(find.text('\$153.40'), findsOneWidget); // 127.50 + 25.90
  });

  testWidgets('Empty cart shows its own message', (tester) async {
    final cart = buildCart(FakeCartRepository());
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: CartPage(viewModel: cart))),
    );
    await tester.pump();
    expect(find.text('Your cart is empty.'), findsOneWidget);
  });
}
