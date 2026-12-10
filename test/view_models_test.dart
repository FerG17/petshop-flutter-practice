import 'package:flutter_application_1/core/session.dart';
import 'package:flutter_application_1/features/auth/application/login_use_case.dart';
import 'package:flutter_application_1/features/auth/presentation/auth_view_model.dart';
import 'package:flutter_application_1/features/cart/application/get_cart_use_case.dart';
import 'package:flutter_application_1/features/cart/application/update_cart_item_use_case.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/application/get_favorites_use_case.dart';
import 'package:flutter_application_1/features/favorites/application/toggle_favorite_use_case.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/application/get_products_use_case.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/presentation/products_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

// Pruebas de la LÓGICA (ViewModels) con repositorios falsos en memoria.
void main() {
  group('AuthViewModel', () {
    late Session session;
    late AuthViewModel viewModel;

    setUp(() {
      session = Session();
      viewModel = AuthViewModel(
        loginUseCase: LoginUseCase(repository: FakeAuthRepository(), session: session),
      );
    });

    test('empty fields are rejected without calling the server', () async {
      final ok = await viewModel.login('', '');
      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'Enter your email and your password.');
      expect(session.isLoggedIn, isFalse);
    });

    test('invalid credentials show a clear message and keep the user logged out', () async {
      final ok = await viewModel.login('user@example.com', 'wrong');
      expect(ok, isFalse);
      expect(viewModel.errorMessage, 'Invalid email or password.');
      expect(viewModel.isLoading, isFalse);
      expect(session.isLoggedIn, isFalse);
    });

    test('valid credentials store the token in memory', () async {
      final ok = await viewModel.login('user@example.com', 'secret');
      expect(ok, isTrue);
      expect(viewModel.errorMessage, isNull);
      expect(session.token, 'fake-token');
      expect(session.authHeaders['Authorization'], 'Bearer fake-token');
    });
  });

  group('ProductsViewModel', () {
    test('loads the products', () async {
      final viewModel = ProductsViewModel(
        getProducts: GetProductsUseCase(repository: FakeProductRepository()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, isNull);
      expect(viewModel.products.length, 2);
    });

    test('a server failure ends the loading and exposes a message', () async {
      final viewModel = ProductsViewModel(
        getProducts: GetProductsUseCase(repository: FakeProductRepository(fail: true)),
      );
      await Future<void>.delayed(Duration.zero);

      // Antes del try/catch el círculo giraba para siempre; ahora termina.
      expect(viewModel.isLoading, isFalse);
      expect(viewModel.errorMessage, contains('Could not load the products'));
    });
  });

  group('FavoritesViewModel', () {
    test('toggle adds and then removes a favorite', () async {
      final repository = FakeFavoriteRepository();
      final viewModel = FavoritesViewModel(
        getFavorites: GetFavoritesUseCase(repository: repository),
        toggleFavorite: ToggleFavoriteUseCase(repository: repository),
      );
      await Future<void>.delayed(Duration.zero);
      final product = sampleProducts.first;

      await viewModel.toggle(product);
      expect(viewModel.isFavorite(product.id), isTrue);
      expect(viewModel.favorites.length, 1);

      await viewModel.toggle(product);
      expect(viewModel.isFavorite(product.id), isFalse);
      expect(viewModel.favorites, isEmpty);
    });
  });

  group('CartViewModel', () {
    late FakeCartRepository repository;
    late CartViewModel viewModel;

    setUp(() {
      repository = FakeCartRepository();
      viewModel = CartViewModel(
        getCart: GetCartUseCase(repository: repository),
        updateCartItem: UpdateCartItemUseCase(repository: repository),
      );
    });

    test('adding the same product twice adds up the quantity', () async {
      final product = sampleProducts.first; // stock 25
      expect(await viewModel.addToCart(product, 2), isTrue);
      expect(await viewModel.addToCart(product, 3), isTrue);

      expect(viewModel.quantityOf(product.id), 5);
    });

    test('quantity never goes above the stock', () async {
      final product = sampleProducts.last; // stock 3
      await viewModel.addToCart(product, 5);
      expect(viewModel.quantityOf(product.id), 3);
    });

    test('total is the sum of price x quantity of every item', () async {
      await viewModel.addToCart(sampleProducts[0], 2); // 42.5 x 2 = 85.0
      await viewModel.addToCart(sampleProducts[1], 1); // 25.9 x 1 = 25.9

      expect(viewModel.total, closeTo(110.9, 0.001));
    });

    test('decreasing to zero removes the item from the cart', () async {
      await viewModel.addToCart(sampleProducts.first, 1);
      final item = viewModel.items.single;

      await viewModel.changeQuantity(item, -1);

      expect(viewModel.items, isEmpty);
      expect(viewModel.total, 0);
    });

    test('remove deletes the whole line', () async {
      await viewModel.addToCart(sampleProducts.first, 4);
      await viewModel.remove(viewModel.items.single);
      expect(viewModel.items, isEmpty);
    });

    test('a failed update returns false and reports the error', () async {
      repository.failNext = true;
      final ok = await viewModel.addToCart(sampleProducts.first, 1);

      expect(ok, isFalse);
      expect(viewModel.errorMessage, contains('Could not update your cart'));
    });

    test('a product without stock cannot be added', () async {
      const soldOut = Product(
        id: 99,
        title: 'Sold out product',
        price: 10,
        description: '',
        image: '',
        category: 'Dog',
        rating: 4,
        stock: 0,
      );
      expect(await viewModel.addToCart(soldOut, 1), isFalse);
      expect(viewModel.errorMessage, 'This product is out of stock.');
    });
  });
}
