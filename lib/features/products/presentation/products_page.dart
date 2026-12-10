import 'package:flutter_application_1/core/widgets/error_message_view.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/presentation/product_card.dart';
import 'package:flutter_application_1/features/products/presentation/product_detail_page.dart';
import 'package:flutter_application_1/features/products/presentation/products_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Pestaña "Products": la lista de productos.
///
/// Es un StatelessWidget (no cambia sola): todo lo que cambia vive en el
/// ViewModel, y `ListenableBuilder` redibuja esta parte cada vez que el
/// ViewModel llama a `notifyListeners()`.
class ProductsPage extends StatelessWidget {
  final ProductsViewModel viewModel;
  final FavoritesViewModel favoritesViewModel;
  final CartViewModel cartViewModel;

  const ProductsPage({
    super.key,
    required this.viewModel,
    required this.favoritesViewModel,
    required this.cartViewModel,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        // Los tres estados posibles de la pantalla, en orden:
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.errorMessage != null) {
          return ErrorMessageView(
            message: viewModel.errorMessage!,
            onRetry: viewModel.load,
          );
        }

        if (viewModel.products.isEmpty) {
          return const Center(child: Text('There are no products available.'));
        }

        // Lista: construye UNA tarjeta por cada producto (solo las visibles).
        return RefreshIndicator(
          onRefresh: viewModel.load, // deslizar hacia abajo = recargar
          child: ListView.builder(
            itemCount: viewModel.products.length,
            itemBuilder: (context, index) {
              final product = viewModel.products[index];
              return ProductCard(
                product: product,
                // Al tocar: se abre la pantalla de detalle encima de la lista.
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailPage(
                        product: product,
                        favoritesViewModel: favoritesViewModel,
                        cartViewModel: cartViewModel,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
