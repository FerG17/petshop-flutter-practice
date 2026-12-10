import 'package:flutter_application_1/features/auth/presentation/auth_view_model.dart';
import 'package:flutter_application_1/features/main/main_page.dart';
import 'package:material_ui/material_ui.dart';

/// Pantalla inicial: inicio de sesión con correo y contraseña.
///
/// Es un StatefulWidget porque tiene datos que cambian dentro de la pantalla
/// (el texto de los campos y si la contraseña está oculta).
class LoginPage extends StatefulWidget {
  final AuthViewModel viewModel;

  // `super.key`: identificador que Flutter usa internamente. Solo se incluye.
  const LoginPage({super.key, required this.viewModel});

  // Obligatorio en un StatefulWidget: crea el objeto que guarda el estado.
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Un controller por campo: permite LEER lo que el usuario escribió.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isHidden = true; // ¿la contraseña está oculta?

  // dispose = "la pantalla se va a destruir": liberar los controllers.
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final success = await widget.viewModel.login(
      _emailController.text,
      _passwordController.text,
    );

    // Tras un `await`, comprobar que la pantalla siga viva antes de usar context.
    if (!mounted || !success) return;

    // pushReplacement: reemplaza el login por el Home, para que el botón
    // "atrás" no regrese al login.
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const MainPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          // SingleChildScrollView evita desbordes cuando aparece el teclado.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ListenableBuilder(
              listenable: widget.viewModel,
              builder: (context, child) {
                final viewModel = widget.viewModel;
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.pets,
                      size: 72,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'PetShop',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      enabled: !viewModel.isLoading,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: _isHidden,
                      enabled: !viewModel.isLoading,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        // Ojito para mostrar/ocultar la contraseña.
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isHidden ? Icons.visibility_off : Icons.visibility,
                          ),
                          onPressed: () => setState(() => _isHidden = !_isHidden),
                        ),
                      ),
                    ),
                    // Mensaje de error claro (credenciales inválidas, sin internet...).
                    if (viewModel.errorMessage != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Theme.of(context).colorScheme.error),
                      ),
                    ],
                    const SizedBox(height: 24),
                    FilledButton(
                      // Mientras carga, el botón se desactiva (onPressed null).
                      onPressed: viewModel.isLoading ? null : _submit,
                      child: viewModel.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Sign in'),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
