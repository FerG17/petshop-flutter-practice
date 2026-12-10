import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/auth/domain/auth_repository.dart';
import 'package:flutter_application_1/features/cart/domain/cart_item.dart';
import 'package:flutter_application_1/features/cart/domain/cart_repository.dart';
import 'package:flutter_application_1/features/favorites/domain/favorite_repository.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:flutter_application_1/features/products/domain/product_repository.dart';

// Repositorios FALSOS en memoria para probar la lógica sin internet.
// Esto es posible gracias a que las capas superiores dependen de las
// INTERFACES (domain) y no de `http` o `sqflite`: se puede cambiar la
// implementación real por una falsa sin tocar nada más.

/// Productos de ejemplo (mismos campos que devuelve el API real).
const sampleProducts = [
  Product(
    id: 1,
    title: 'Royal Canin Maxi Puppy',
    price: 42.5,
    description: 'Dry food for large breed puppies.',
    image: 'https://example.com/1.png',
    category: 'Dog',
    rating: 4.9,
    stock: 25,
  ),
  Product(
    id: 3,
    title: 'Whiskas Adult Chicken Flavor',
    price: 25.9,
    description: 'Crunchy kibbles for adult cats.',
    image: 'https://example.com/3.png',
    category: 'Cat',
    rating: 4.5,
    stock: 3,
  ),
];

class FakeProductRepository implements ProductRepository {
  final bool fail;
  FakeProductRepository({this.fail = false});

  @override
  Future<List<Product>> getProducts() async {
    if (fail) throw const ApiException('Could not load the products (error 500).');
    return sampleProducts;
  }
}

class FakeFavoriteRepository implements FavoriteRepository {
  final Map<int, Product> store = {};

  @override
  Future<List<Product>> getFavorites() async => store.values.toList();

  @override
  Future<void> addFavorite(Product product) async => store[product.id] = product;

  @override
  Future<void> removeFavorite(int id) async => store.remove(id);
}

class FakeCartRepository implements CartRepository {
  final Map<int, CartItem> store = {};
  bool failNext = false;

  @override
  Future<List<CartItem>> getCart() async => store.values.toList();

  // Imita al servidor: cantidad 0 elimina; mayor que 0 crea o actualiza.
  @override
  Future<void> setQuantity(int productId, int quantity) async {
    if (failNext) throw const ApiException('Could not update your cart (error 500).');
    if (quantity == 0) {
      store.remove(productId);
      return;
    }
    final product = sampleProducts.firstWhere((p) => p.id == productId);
    store[productId] = CartItem(
      productId: productId,
      title: product.title,
      price: product.price,
      image: product.image,
      category: product.category,
      quantity: quantity,
    );
  }
}

class FakeAuthRepository implements AuthRepository {
  @override
  Future<String> login(String email, String password) async {
    if (email == 'user@example.com' && password == 'secret') return 'fake-token';
    throw const ApiException('Invalid email or password.', statusCode: 400);
  }
}
