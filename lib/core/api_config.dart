/// Configuración del API de PetShop.
///
/// Se deja en un solo archivo para que, si el servidor cambia de dirección,
/// solo haya que editar AQUÍ y no buscar la URL por todo el proyecto.
class ApiConfig {
  /// Dirección base. Todos los endpoints se arman como `baseUrl + '/api/...'`.
  static const String baseUrl =
      'https://petapi-591531460223.us-central1.run.app';

  /// Tiempo máximo de espera de una petición. Sin esto, si el internet se
  /// queda "colgado", la app esperaría para siempre con el círculo girando.
  static const Duration timeout = Duration(seconds: 20);

  /// Encabezados para peticiones que envían JSON en el cuerpo (POST).
  static const Map<String, String> jsonHeaders = {
    'Content-Type': 'application/json',
  };
}
