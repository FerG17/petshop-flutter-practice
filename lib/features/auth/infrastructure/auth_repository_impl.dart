import 'package:flutter_application_1/features/auth/domain/auth_repository.dart';
import 'package:flutter_application_1/features/auth/infrastructure/remote/auth_api.dart';

/// Cumple el contrato `AuthRepository`: llama al API y devuelve solo el token.
class AuthRepositoryImpl implements AuthRepository {
  final AuthApi api;

  const AuthRepositoryImpl({required this.api});

  @override
  Future<String> login(String email, String password) async {
    final dto = await api.login(email, password);
    return dto.token;
  }
}
