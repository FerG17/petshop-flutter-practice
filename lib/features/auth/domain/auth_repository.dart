/// CONTRATO de autenticación (capa domain).
///
/// Solo dice QUÉ se puede hacer: iniciar sesión y recibir el token.
/// Cómo se hace (la llamada HTTP) está en `AuthRepositoryImpl`.
abstract class AuthRepository {
  /// Envía correo y contraseña al servidor y devuelve el token (JWT).
  /// Lanza una excepción si las credenciales son inválidas o falla la red.
  Future<String> login(String email, String password);
}
