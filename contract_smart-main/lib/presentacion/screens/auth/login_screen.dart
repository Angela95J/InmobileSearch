import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/authenticated_provider.dart';
import '../components/app_icon_widget.dart';
import '../components/message_widget.dart';
import '../interfaces/authenticated_screen_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> implements AuthenticatedScreenState {

  Future<void> initLogin() async {
    // Initialize the login process
    await context.read<AuthenticatedProvider>().login(this);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final keyboardVisible = MediaQuery.of(context).viewInsets.bottom > 0;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF66BB6A), // Verde claro
              Color(0xFF2E7D32), // Verde oscuro
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return Center(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: constraints.maxWidth > 600 ? 48.0 : 24.0,
                    vertical: 16.0,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 500,
                      minHeight: constraints.maxHeight - 32,
                    ),
                    child: Card(
                      elevation: 8.0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(
                          constraints.maxWidth > 600 ? 32.0 : 20.0,
                        ),
                        child: Form(
                          key: context.read<AuthenticatedProvider>().formKey,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // cargar el icono de la aplicación
                              if (!keyboardVisible || screenHeight > 700)
                                AppIconWidget(),
                              SizedBox(height: keyboardVisible ? 8 : 16),
                              Text(
                                'InmobilSearch',
                                style: TextStyle(
                                  fontSize: constraints.maxWidth > 600 ? 32 : 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                              SizedBox(height: keyboardVisible ? 8 : 16),
                              Text(
                                'Inicia sesión para continuar',
                                style: TextStyle(
                                  fontSize: constraints.maxWidth > 600 ? 18 : 16,
                                  color: Colors.grey,
                                ),
                              ),
                              SizedBox(height: keyboardVisible ? 16 : 24),
                        if (context.watch<AuthenticatedProvider>().message != null)
                          MessageWidget(
                            message: context.watch<AuthenticatedProvider>().message!,
                            type: context.watch<AuthenticatedProvider>().messageType,
                          ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: context.watch<AuthenticatedProvider>().emailController,
                          focusNode: context.watch<AuthenticatedProvider>().emailFocusNode,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          onFieldSubmitted: (_) {
                            FocusScope.of(context).requestFocus(context.read<AuthenticatedProvider>().passwordFocusNode);
                          },
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon: Icon(Icons.email),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your email';
                            }
                            if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: context.watch<AuthenticatedProvider>().passwordController,
                          focusNode: context.watch<AuthenticatedProvider>().passwordFocusNode,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) {
                            initLogin();
                          },
                          obscureText: !context.watch<AuthenticatedProvider>().isPasswordVisible,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock),
                            border: OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: Icon(Icons.visibility),
                              onPressed: () => context.read<AuthenticatedProvider>().isPasswordVisible = !context.read<AuthenticatedProvider>().isPasswordVisible,
                            ),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            return null;
                          },
                        ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: context.watch<AuthenticatedProvider>().isLoading ? null : initLogin,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color(0xFF2E7D32),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8.0),
                                    ),
                                  ),
                                  child: context.watch<AuthenticatedProvider>().isLoading
                                      ? const CircularProgressIndicator(
                                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                        )
                                      : const Text(
                                          'Iniciar Sesión',
                                          style: TextStyle(fontSize: 16),
                                        ),
                                ),
                              ),
                              SizedBox(height: keyboardVisible ? 12 : 20),
                              Flexible(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Flexible(
                                      child: Text(
                                        "¿No tienes cuenta?",
                                        style: TextStyle(fontSize: 14),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Flexible(
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pushReplacementNamed('/register');
                                        },
                                        child: const Text(
                                          'Regístrate aquí',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (!keyboardVisible) ...[
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 1,
                                      width: 40,
                                      color: Colors.grey.shade400,
                                    ),
                                    const Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                                      child: Text(
                                        'o',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      height: 1,
                                      width: 40,
                                      color: Colors.grey.shade400,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pushReplacementNamed('/homeVisitante');
                                  },
                                  child: const Text(
                                    'continuar como invitado',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  @override
  Future<void> navigateToHomeCliente() async {
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // Navegar a la pantalla de bienvenida del cliente
    Navigator.of(context).pushReplacementNamed('/homeCliente');
  }

  @override
  Future<void> navigateToHomePropietario() async {
    await Future.delayed(const Duration(seconds: 1));

    if (!mounted) return;

    // Simply navigate to home screen without actual authentication
    Navigator.of(context).pushReplacementNamed('/homePropietario');
  }
}
