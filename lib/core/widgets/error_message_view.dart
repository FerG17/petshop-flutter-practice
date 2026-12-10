import 'package:material_ui/material_ui.dart';

/// Pantalla de error reutilizable: mensaje claro + botón "Retry".
/// Se usa en Productos, Favoritos y Carrito cuando algo falla.
class ErrorMessageView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry; // función que se ejecuta al pulsar "Retry"

  const ErrorMessageView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min, // la columna ocupa solo lo necesario
          children: [
            Icon(
              Icons.error_outline,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
