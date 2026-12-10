/// Guarda la sesión del usuario MIENTRAS la app está abierta.
///
/// El servidor entrega un token (JWT) al iniciar sesión. Ese token es el
/// "comprobante" que hay que enviar en cada petición protegida (el carrito).
///
/// Decisión de diseño: el token vive SOLO en memoria.
///  - Nunca se escribe en el código ni en el disco.
///  - Al cerrar la app se pierde, y al abrirla se vuelve a pedir el login.
///  - Cada usuario obtiene SU propio token al iniciar sesión, por eso no
///    importa que un token caduque a las 24 horas.
class Session {
  String? token;

  /// `true` si ya se inició sesión.
  bool get isLoggedIn => token != null;

  /// Encabezados para peticiones protegidas: `Authorization: Bearer <token>`.
  Map<String, String> get authHeaders => {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      };
}
