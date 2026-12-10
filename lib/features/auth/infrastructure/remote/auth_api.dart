import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_1/core/api_config.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/auth/infrastructure/remote/login_response_dto.dart';
import 'package:http/http.dart' as http;

/// Conexión con el endpoint de inicio de sesión.
class AuthApi {
  /// POST /api/users/login con {"email": "...", "password": "..."}.
  ///
  /// Respuestas observadas en el servidor real:
  ///  - 200: credenciales correctas, trae el token.
  ///  - 400: {"message":"Invalid credentials"}  (correo o contraseña mal).
  Future<LoginResponseDto> login(String email, String password) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/api/users/login'),
          headers: ApiConfig.jsonHeaders,
          body: jsonEncode({'email': email, 'password': password}),
        )
        .timeout(ApiConfig.timeout);

    if (response.statusCode == HttpStatus.ok) {
      return LoginResponseDto.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
    }

    // 400/401/403/404: el servidor rechazó los datos ingresados.
    if (response.statusCode >= 400 && response.statusCode < 500) {
      throw ApiException(
        'Invalid email or password.',
        statusCode: response.statusCode,
      );
    }

    // 5xx u otros: el problema es del servidor, no del usuario.
    throw ApiException(
      'The server is not available right now (error ${response.statusCode}).',
      statusCode: response.statusCode,
    );
  }
}
