import 'package:flutter_application_1/core/widgets/error_message_view.dart';
import 'package:flutter_application_1/core/widgets/network_image_box.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/presentation/product_detail_page.dart';
import 'package:material_ui/material_ui.dart';

/// Pestaña "Favorites": productos guardados en SQLite.
/// Muestra imagen, nombre y precio, y permite ELIMINAR cada favorito.
class FavoritesPage extends StatelessWidget {
  final FavoritesViewModel viewModel;
  final CartViewModel cartViewModel;

  const FavoritesPage({
    super.key,
    required this.viewModel,
    required this.cartViewModel,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.errorMessage != null) {
          return ErrorMessageView(
            message: viewModel.errorMessage!,
            onRetry: viewModel.load,
          );
        }

        if (viewModel.favorites.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'You have no favorites yet.\nOpen a product and tap "Add to favorites".',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }

        return ListView.builder(
          itemCount: viewModel.favorites.length,
          itemBuilder: (context, index) {
            final product = viewModel.favorites[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                contentPadding: const EdgeInsets.all(8),
                leading: NetworkImageBox(url: product.image, width: 64, height: 64),
                title: Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                // Tocar el renglón abre el detalle del producto.
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProductDetailPage(
                        product: product,
                        favoritesViewModel: viewModel,
                        cartViewModel: cartViewModel,
                      ),
                    ),
                  );
                },
                // Botón de eliminar: como ya es favorito, "alternar" lo quita
                // de la base de datos y la lista se actualiza sola.
                trailing: IconButton(
                  tooltip: 'Remove from favorites',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => viewModel.toggle(product),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
