/// DTO de la respuesta de `POST /api/users/login`.
///
/// El Swagger solo dice "Authenticated with token and user info" y no muestra
/// el JSON exacto, así que se lee de forma DEFENSIVA: se busca el token bajo
/// los nombres más comunes. Lo único que la app necesita es el token; los
/// datos del usuario que acompañen la respuesta se ignoran.
///
/// IMPORTANTE: si al probar el login el token no se encuentra, abre el Swagger,
/// ejecuta el login y mira cómo se llama el campo; luego añádelo aquí.
class LoginResponseDto {
  final String token;

  const LoginResponseDto({required this.token});

  factory LoginResponseDto.fromJson(Map<String, dynamic> json) {
    // Nombres habituales del campo del token.
    final dynamic token = json['token'] ?? json['accessToken'] ?? json['jwt'];

    if (token is String && token.isNotEmpty) {
      return LoginResponseDto(token: token);
    }

    // Algunos servidores lo anidan: {"data": {"token": "..."}}
    final dynamic data = json['data'];
    if (data is Map<String, dynamic>) {
      final dynamic nested = data['token'] ?? data['accessToken'];
      if (nested is String && nested.isNotEmpty) {
        return LoginResponseDto(token: nested);
      }
    }

    throw const FormatException('The login response does not contain a token.');
  }
}
