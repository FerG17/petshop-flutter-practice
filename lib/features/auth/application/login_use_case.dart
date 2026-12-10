import 'package:flutter_application_1/core/session.dart';
import 'package:flutter_application_1/features/auth/domain/auth_repository.dart';

/// Acción: "iniciar sesión".
///
/// Pide el token al repositorio y lo guarda en la [Session] (en memoria) para
/// que el carrito lo use en sus peticiones protegidas.
class LoginUseCase {
  final AuthRepository repository;
  final Session session;

  const LoginUseCase({required this.repository, required this.session});

  Future<void> execute(String email, String password) async {
    final token = await repository.login(email, password);
    session.token = token;
  }
}
