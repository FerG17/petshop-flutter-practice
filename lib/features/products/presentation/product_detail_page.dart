import 'package:flutter_application_1/core/widgets/network_image_box.dart';
import 'package:flutter_application_1/features/cart/presentation/cart_view_model.dart';
import 'package:flutter_application_1/features/favorites/presentation/favorites_view_model.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:material_ui/material_ui.dart';

/// Detalle de un producto.
///
/// Es un StatefulWidget porque tiene UN dato que cambia dentro de la pantalla:
/// la cantidad elegida con los botones +/- (`_quantity`). Todo lo demás
/// (favoritos, carrito) vive en los ViewModels compartidos.
class ProductDetailPage extends StatefulWidget {
  final Product product;
  final FavoritesViewModel favoritesViewModel;
  final CartViewModel cartViewModel;

  const ProductDetailPage({
    super.key,
    required this.product,
    required this.favoritesViewModel,
    required this.cartViewModel,
  });

  // StatefulWidget exige createState(): devuelve el objeto que guarda el estado.
  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  // El guion bajo `_` lo hace privado a este archivo.
  int _quantity = 1;

  /// Sube o baja la cantidad sin salirse de 1..stock.
  void _changeQuantity(int delta) {
    final next = _quantity + delta;
    if (next < 1 || next > widget.product.stock) return;
    // setState = "cambió un dato, vuelve a ejecutar build()".
    setState(() => _quantity = next);
  }

  Future<void> _addToCart() async {
    final ok = await widget.cartViewModel.addToCart(widget.product, _quantity);

    // Después de un `await` hay que comprobar que la pantalla siga abierta.
    if (!mounted) return;

    final message = ok
        ? 'Added to your cart.'
        : (widget.cartViewModel.errorMessage ?? 'Could not add to the cart.');
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message))); // aviso temporal abajo
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final outOfStock = product.stock <= 0;

    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Imagen grande centrada.
          Center(
            child: NetworkImageBox(url: product.image, width: 260, height: 260),
          ),
          const SizedBox(height: 16),
          Text(product.title, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            '\$${product.price.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 8),
          // Datos extra del producto en una fila: categoría, rating y stock.
          Wrap(
            spacing: 8,
            children: [
              Chip(label: Text(product.category)),
              Chip(
                avatar: const Icon(Icons.star, size: 18),
                label: Text(product.rating.toStringAsFixed(1)),
              ),
              Chip(label: Text('Stock: ${product.stock}')),
            ],
          ),
          const SizedBox(height: 12),
          Text('Description', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(product.description),
        ],
      ),

      // Barra FIJA abajo: la cantidad y los botones están siempre a la vista,
      // aunque la descripción sea larga o la pantalla pequeña (así no hay que
      // desplazarse para encontrarlos). SafeArea respeta los bordes del teléfono.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min, // ocupa solo lo necesario
            children: [
              // Control de cantidad: [ - ]  3  [ + ]
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.filledTonal(
                    onPressed: _quantity > 1 ? () => _changeQuantity(-1) : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      '$_quantity',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  IconButton.filledTonal(
                    onPressed: _quantity < product.stock
                        ? () => _changeQuantity(1)
                        : null, // `null` desactiva el botón
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Botón de favoritos: ListenableBuilder lo redibuja cuando cambia
              // el ViewModel, así el texto y el ícono siempre están al día.
              ListenableBuilder(
                listenable: widget.favoritesViewModel,
                builder: (context, child) {
                  final isFavorite =
                      widget.favoritesViewModel.isFavorite(product.id);
                  return SizedBox(
                    width: double.infinity, // ocupa todo el ancho
                    child: OutlinedButton.icon(
                      onPressed: () => widget.favoritesViewModel.toggle(product),
                      icon: Icon(
                        isFavorite ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        isFavorite ? 'Remove from favorites' : 'Add to favorites',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 8),

              // Botón de carrito.
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: outOfStock ? null : _addToCart,
                  icon: const Icon(Icons.add_shopping_cart),
                  label: Text(outOfStock ? 'Out of stock' : 'Add to cart'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
