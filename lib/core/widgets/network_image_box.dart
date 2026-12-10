import 'package:material_ui/material_ui.dart';

/// Imagen de internet con tamaño fijo, círculo de carga y un ícono de respaldo.
///
/// Se reutiliza en la lista de productos, el detalle, los favoritos y el
/// carrito, para no repetir el manejo de "¿y si la imagen no carga?".
class NetworkImageBox extends StatelessWidget {
  final String url;
  final double width;
  final double height;

  const NetworkImageBox({
    super.key, // `key` identifica al widget para Flutter; solo se incluye y ya.
    required this.url,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    // Estructura (de afuera hacia adentro): bordes redondeados -> imagen.
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox(
        width: width,
        height: height,
        child: Image.network(
          url,
          fit: BoxFit.cover, // recorta para llenar el cuadro sin deformar
          // Mientras descarga: círculo de carga.
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child; // ya cargó
            return const Center(child: CircularProgressIndicator(strokeWidth: 2));
          },
          // Si la URL falla (sin internet, imagen borrada): ícono de huellita.
          errorBuilder: (context, error, stackTrace) => ColoredBox(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: const Icon(Icons.pets),
          ),
        ),
      ),
    );
  }
}
