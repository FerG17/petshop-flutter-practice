import 'package:flutter_application_1/core/widgets/error_message_view.dart';
import 'package:flutter_application_1/core/widgets/network_image_box.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:material_ui/material_ui.dart';

/// Pestaña "Cart": lo que hay en el carrito del usuario (guardado en el servidor).
/// Cada renglón muestra imagen, nombre, precio, cantidad y controles +/-.
/// Abajo se muestra el TOTAL del carrito.
class CartPage extends StatelessWidget {
  final CartViewModel viewModel;

  const CartPage({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, child) {
        if (viewModel.isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (viewModel.errorMessage != null && viewModel.items.isEmpty) {
          return ErrorMessageView(
            message: viewModel.errorMessage!,
            onRetry: viewModel.load,
          );
        }

        if (viewModel.items.isEmpty) {
          return const Center(child: Text('Your cart is empty.'));
        }

        // Estructura: Column [ lista que ocupa el espacio | barra del total ]
        return Column(
          children: [
            // Si falló una actualización pero ya había datos, se avisa arriba.
            if (viewModel.errorMessage != null)
              MaterialBanner(
                content: Text(viewModel.errorMessage!),
                actions: [
                  TextButton(onPressed: viewModel.load, child: const Text('Retry')),
                ],
              ),
            Expanded(
              child: ListView.builder(
                itemCount: viewModel.items.length,
                itemBuilder: (context, index) {
                  final item = viewModel.items[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          NetworkImageBox(url: item.image, width: 72, height: 72),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                                Text('\$${item.price.toStringAsFixed(2)} each'),
                                const SizedBox(height: 4),
                                // Control de cantidad:  (-)  2  (+)
                                Row(
                                  children: [
                                    IconButton.outlined(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          viewModel.changeQuantity(item, -1),
                                      icon: const Icon(Icons.remove),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 12),
                                      child: Text('${item.quantity}'),
                                    ),
                                    IconButton.outlined(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: () =>
                                          viewModel.changeQuantity(item, 1),
                                      icon: const Icon(Icons.add),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          // Subtotal del renglón + botón de eliminar.
                          Column(
                            children: [
                              Text(
                                '\$${item.subtotal.toStringAsFixed(2)}',
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              IconButton(
                                tooltip: 'Remove from cart',
                                icon: const Icon(Icons.delete_outline),
                                onPressed: () => viewModel.remove(item),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Barra del total en la parte inferior.
            Material(
              elevation: 8,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Total', style: Theme.of(context).textTheme.titleLarge),
                    Text(
                      '\$${viewModel.total.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
