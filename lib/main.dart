import 'package:flutter_application_1/core/service_locator.dart';
import 'package:flutter_application_1/core/theme.dart';
import 'package:flutter_application_1/features/auth/presentation/auth_view_model.dart';
import 'package:flutter_application_1/features/auth/presentation/login_page.dart';
import 'package:material_ui/material_ui.dart';

// NOTA: con Flutter 3.50 el import de widgets es `package:material_ui/material_ui.dart`
// (el proyecto lo declara en pubspec.yaml). Con Flutter más antiguo se usa
// `package:flutter/material.dart` y NO hace falta el paquete material_ui.

/// Punto de entrada: Flutter ejecuta `main()` al abrir la app.
void main() {
  // 1) Registrar los objetos de la app (API, repositorios, ViewModels...).
  setupDependencies();
  // 2) Arrancar la interfaz.
  runApp(const PetShopApp());
}

/// Widget raíz de la app: define el tema y la pantalla inicial.
class PetShopApp extends StatelessWidget {
  const PetShopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PetShop',
      debugShowCheckedModeBanner: false, // quita la cinta "DEBUG"
      // Material Design 3: los colores salen de core/theme.dart (como en el
      // proyecto del profesor). Flutter usa `theme` o `darkTheme` según el
      // modo claro/oscuro del teléfono.
      theme: MaterialTheme(const TextTheme()).light(),
      darkTheme: MaterialTheme(const TextTheme()).dark(),
      // La primera pantalla es el login (el enunciado no pide onboarding).
      home: LoginPage(viewModel: getIt<AuthViewModel>()),
    );
  }
}
