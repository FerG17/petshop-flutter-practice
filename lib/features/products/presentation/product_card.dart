import 'package:flutter_application_1/core/widgets/network_image_box.dart';
import 'package:flutter_application_1/features/products/domain/product.dart';
import 'package:material_ui/material_ui.dart';

/// Tarjeta de un producto en la LISTA: solo imagen, nombre y precio
/// (es exactamente lo que pide el enunciado para la lista).
///
/// Es un widget "tonto": recibe el producto y qué hacer al tocarlo (`onTap`),
/// pero no sabe nada de API ni de navegación.
class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Estructura: Card -> InkWell (zona tocable) -> Row [imagen | textos | flecha]
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              NetworkImageBox(url: product.image, width: 90, height: 90),
              const SizedBox(width: 12),
              // Expanded: el texto ocupa el espacio sobrante sin desbordar.
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis, // "..." si es muy largo
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
      ),
    );
  }
}
