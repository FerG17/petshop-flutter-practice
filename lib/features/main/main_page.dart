import 'package:flutter_application_1/core/service_locator.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_page.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_page.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/presentation/products_page.dart';
import 'package:flutter_application_1/features/products/presentation/products_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Home: SOLO el contenedor de las tres pestañas (Products, Favorites, Cart).
/// No tiene capas propias porque no maneja datos: cada pestaña es una feature.
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0; // 0 = Products (pestaña por defecto)

  // Se piden a get_it los ViewModels ya armados (son compartidos por la app).
  final ProductsViewModel _productsViewModel = getIt<ProductsViewModel>();
  final FavoritesViewModel _favoritesViewModel = getIt<FavoritesViewModel>();
  final CartViewModel _cartViewModel = getIt<CartViewModel>();

  static const _titles = ['Products', 'Favorites', 'Cart'];

  @override
  void initState() {
    super.initState();
    // Ya hay sesión: se carga el carrito del usuario desde el servidor.
    _cartViewModel.load();
  }

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
    // Al abrir el carrito se refresca, por si cambió desde otra pantalla.
    if (index == 2) _cartViewModel.load(showSpinner: false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_titles[_selectedIndex])),
      // IndexedStack mantiene vivas las 3 pestañas y muestra solo la elegida;
      // así no se pierde el scroll ni se vuelve a cargar al cambiar de pestaña.
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          ProductsPage(
            viewModel: _productsViewModel,
            favoritesViewModel: _favoritesViewModel,
            cartViewModel: _cartViewModel,
          ),
          FavoritesPage(
            viewModel: _favoritesViewModel,
            cartViewModel: _cartViewModel,
          ),
          CartPage(viewModel: _cartViewModel),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onDestinationSelected,
        destinations: const [
          NavigationDestination(
            selectedIcon: Icon(Icons.storefront),
            icon: Icon(Icons.storefront_outlined),
            label: 'Products',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.favorite),
            icon: Icon(Icons.favorite_border),
            label: 'Favorites',
          ),
          NavigationDestination(
            selectedIcon: Icon(Icons.shopping_cart),
            icon: Icon(Icons.shopping_cart_outlined),
            label: 'Cart',
          ),
        ],
      ),
    );
  }
}
