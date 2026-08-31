import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/localization_extensions.dart';
import '../providers/data_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/language_menu_button.dart';
import '../widgets/app_logo.dart';

class AuthPage extends ConsumerStatefulWidget {
  final ValueChanged<Locale> onLocaleChanged;

  const AuthPage({super.key, required this.onLocaleChanged});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return context.l10n.emailRequiredError;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      return context.l10n.emailInvalidError;
    }

    return null;
  }

  String? _validatePassword(String? value) {
    final password = value ?? '';

    if (password.isEmpty) {
      return context.l10n.passwordRequiredError;
    }

    if (!_isLogin && password.length < 6) {
      return context.l10n.passwordLengthError;
    }

    return null;
  }

  Future<void> _submit() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    // Salvo le traduzioni prima degli await, così non devo riutilizzare il
    // BuildContext se la schermata viene sostituita dopo l'accesso.
    final l10n = context.l10n;
    final email = _emailController.text.trim();
    // Tengo i servizi prima degli await: il login puo' chiudere questa pagina.
    final authService = ref.read(authServiceProvider);
    final userService = ref.read(userServiceProvider);

    // Non faccio trim sulla password perché anche gli spazi possono farne parte.
    final password = _passwordController.text;

    try {
      if (_isLogin) {
        final credential = await authService.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        // Se una vecchia registrazione si era interrotta, il login ripristina
        // il documento profilo senza creare duplicati.
        final user = credential.user;
        if (user != null) {
          await userService.creaProfiloSeNonEsiste(
            user.uid,
            user.email ?? email,
          );
        }
      } else {
        final credential = await authService.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        final user = credential.user;

        if (user == null) {
          throw StateError('Firebase non ha restituito il nuovo utente.');
        }

        // La password resta in Authentication; in Firestore salvo i dati del profilo.
        await userService.creaProfiloSeNonEsiste(user.uid, user.email ?? email);
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        _showError(_getAuthErrorMessage(error.code));
      }
    } on FirebaseException {
      // I messaggi restituiti da Firebase non seguono la lingua dell'app.
      _showError(l10n.databaseUpdateError);
    } catch (_) {
      _showError(l10n.unexpectedError);
    } finally {
      // Dopo un await la pagina potrebbe essere già stata sostituita dalla home.
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _switchMode() {
    if (_isLoading) {
      return;
    }

    setState(() {
      _isLogin = !_isLogin;
      _errorMessage = null;
      _obscurePassword = true;
    });

    _passwordController.clear();
  }

  void _showError(String message) {
    if (!mounted) {
      return;
    }

    setState(() {
      _errorMessage = message;
    });
  }

  String _getAuthErrorMessage(String code) {
    final l10n = context.l10n;

    switch (code) {
      case 'invalid-email':
        return l10n.invalidEmailError;
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return l10n.invalidCredentialsError;
      case 'email-already-in-use':
        return l10n.emailAlreadyInUseError;
      case 'weak-password':
        return l10n.weakPasswordError;
      case 'network-request-failed':
        return l10n.networkError;
      case 'too-many-requests':
        return l10n.tooManyRequestsError;
      case 'operation-not-allowed':
        return l10n.operationNotAllowedError;
      default:
        return l10n.authGenericError;
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.grey),
      prefixIcon: Icon(icon, color: AppTheme.primaryColor),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white10,
      contentPadding: const EdgeInsets.all(16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: AppTheme.primaryColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppTheme.secondaryColor,
              AppTheme.secondaryColor.withValues(alpha: 0.9),
              AppTheme.primaryColor.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // La lingua si può scegliere anche prima di effettuare l'accesso.
              Positioned(
                top: 8,
                right: 8,
                child: LanguageMenuButton(
                  onLocaleChanged: widget.onLocaleChanged,
                ),
              ),
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    // Evita che il form diventi troppo largo su tablet e desktop.
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: AutofillGroup(
                      child: Form(
                        key: _formKey,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Riutilizzo lo stesso widget per mantenere il logo coerente
                            // sia durante il caricamento sia nella schermata di accesso.
                            const AppLogo(size: 96, animated: true),
                            const SizedBox(height: 16),
                            Text(
                              l10n.appTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                                shadows: [
                                  Shadow(
                                    color: AppTheme.primaryColor,
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // AnimatedSwitcher rende più fluido il passaggio
                            // tra la modalità di accesso e quella di registrazione.
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              transitionBuilder: (child, animation) {
                                final offsetAnimation = Tween<Offset>(
                                  begin: const Offset(0, 0.15),
                                  end: Offset.zero,
                                ).animate(animation);

                                return FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: offsetAnimation,
                                    child: child,
                                  ),
                                );
                              },
                              child: Text(
                                _isLogin
                                    ? l10n.authLoginSubtitle
                                    : l10n.authRegisterSubtitle,
                                key: ValueKey<bool>(_isLogin),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: AppTheme.mutedTextColor,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            const SizedBox(height: 48),
                            TextFormField(
                              controller: _emailController,
                              enabled: !_isLoading,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputDecoration(
                                label: l10n.emailLabel,
                                icon: Icons.email_outlined,
                              ),
                              validator: _validateEmail,
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              enabled: !_isLoading,
                              obscureText: _obscurePassword,
                              textInputAction: TextInputAction.done,
                              autofillHints: [
                                _isLogin
                                    ? AutofillHints.password
                                    : AutofillHints.newPassword,
                              ],
                              autocorrect: false,
                              enableSuggestions: false,
                              style: const TextStyle(color: Colors.white),
                              decoration: _inputDecoration(
                                label: l10n.passwordLabel,
                                icon: Icons.lock_outlined,
                                suffixIcon: IconButton(
                                  tooltip: _obscurePassword
                                      ? l10n.showPassword
                                      : l10n.hidePassword,
                                  onPressed: _isLoading
                                      ? null
                                      : () {
                                          setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          });
                                        },
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                              validator: _validatePassword,
                              onFieldSubmitted: (_) {
                                _submit();
                              },
                            ),
                            if (_errorMessage != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                _errorMessage!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _submit,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppTheme.primaryColor,
                                  foregroundColor: Colors.white,
                                  disabledBackgroundColor: AppTheme.primaryColor
                                      .withValues(alpha: 0.5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                                child: _isLoading
                                    ? const SizedBox.square(
                                        dimension: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        _isLogin
                                            ? l10n.loginAction
                                            : l10n.registerAction,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 1,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextButton(
                              onPressed: _isLoading ? null : _switchMode,
                              child: Text(
                                _isLogin
                                    ? l10n.switchToRegister
                                    : l10n.switchToLogin,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
