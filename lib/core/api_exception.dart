import 'dart:async';
import 'dart:io';

/// Error "esperado" del API (por ejemplo: 404, 401, 500).
///
/// La capa de infraestructura lanza esta excepción cuando el servidor responde
/// con un código que no es 200. Lleva un [message] ya redactado para mostrarlo
/// directamente al usuario (así la pantalla no tiene que interpretar códigos).
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Convierte CUALQUIER error en un texto claro para el usuario.
///
/// Los ViewModels hacen `try { ... } catch (e) { errorMessage = describeError(e); }`.
/// Así la app nunca se queda girando sin explicar qué pasó (el enunciado pide
/// "mensajes claros al usuario en caso de error").
String describeError(Object error) {
  // Errores que ya vienen con mensaje listo (los lanzamos nosotros).
  if (error is ApiException) return error.message;

  // Sin internet o servidor inalcanzable.
  if (error is SocketException) {
    return 'No internet connection. Check your network and try again.';
  }

  // El servidor tardó más de ApiConfig.timeout en responder.
  if (error is TimeoutException) {
    return 'The server took too long to respond. Please try again.';
  }

  // Cualquier otra cosa inesperada (JSON mal formado, etc.).
  return 'Something went wrong. Please try again.';
}
