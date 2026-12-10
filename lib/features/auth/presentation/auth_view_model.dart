import 'package:flutter/foundation.dart';
import 'package:flutter_application_1/core/api_exception.dart';
import 'package:flutter_application_1/features/auth/application/login_use_case.dart';

/// ViewModel del login: lleva el estado de la pantalla (cargando / error).
class AuthViewModel extends ChangeNotifier {
  final LoginUseCase loginUseCase;

  AuthViewModel({required this.loginUseCase});

  bool isLoading = false;
  String? errorMessage;

  /// Intenta iniciar sesión. Devuelve `true` si funcionó, para que la pantalla
  /// sepa que debe navegar al Home.
  Future<bool> login(String email, String password) async {
    // Validación mínima ANTES de molestar al servidor.
    if (email.trim().isEmpty || password.isEmpty) {
      errorMessage = 'Enter your email and your password.';
      notifyListeners();
      return false;
    }

    isLoading = true;
    errorMessage = null;
    notifyListeners(); // el botón muestra el círculo de carga

    try {
      await loginUseCase.execute(email.trim(), password);
      isLoading = false;
      notifyListeners();
      return true;
    } catch (error) {
      // describeError convierte 400 / sin internet / timeout en un texto claro.
      errorMessage = describeError(error);
      isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
