import "package:flutter/material.dart";
import "package:dio/dio.dart";

import "../../storage/auth_storage.dart";
import "../../api/api_client.dart";
import "../../services/auth_service.dart";
import "../../api/api_exception.dart";

import "../Home/Home.dart"; // adjust if your path/class name is different

enum NutrioSnack { success, info, warning, error }

void showNutrioSnackBar(
    BuildContext context, {
      required String message,
      NutrioSnack type = NutrioSnack.info,
      String? actionLabel,
      VoidCallback? onAction,
    }) {
  final cs = Theme.of(context).colorScheme;

  Color bg;
  Color fg;
  IconData icon;

  switch (type) {
    case NutrioSnack.success:
      bg = cs.primaryContainer;
      fg = cs.onPrimaryContainer;
      icon = Icons.check_circle_rounded;
      break;
    case NutrioSnack.info:
      bg = cs.tertiaryContainer;
      fg = cs.onTertiaryContainer;
      icon = Icons.info_rounded;
      break;
    case NutrioSnack.warning:
      bg = cs.secondaryContainer;
      fg = cs.onSecondaryContainer;
      icon = Icons.warning_amber_rounded;
      break;
    case NutrioSnack.error:
      bg = cs.errorContainer;
      fg = cs.onErrorContainer;
      icon = Icons.error_rounded;
      break;
  }

  final snackBar = SnackBar(
    backgroundColor: bg,
    content: Row(
      children: [
        Icon(icon, size: 22, color: fg),
        const SizedBox(width: 12),
        Expanded(child: Text(message, style: TextStyle(color: fg))),
      ],
    ),
    action: (actionLabel != null && onAction != null)
        ? SnackBarAction(label: actionLabel, onPressed: onAction, textColor: fg)
        : null,
    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  );

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(snackBar);
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  bool _loading = false;
  bool _obscure = true;

  final AuthStorage _storage = AuthStorage();
  late final ApiClient _apiClient = ApiClient(storage: _storage);
  late final AuthService _authService =
  AuthService(api: _apiClient, storage: _storage);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _authService.login(
        email: _email.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      showNutrioSnackBar(
        context,
        message: "Login successful ✅",
        type: NutrioSnack.success,
      );

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
            (route) => false,
      );
    } on DioException catch (e) {
      final err = e.error;
      final msg =
      (err is ApiException) ? err.message : (e.message ?? "Login failed");

      if (!mounted) return;
      showNutrioSnackBar(context, message: msg, type: NutrioSnack.error);
    } catch (e) {
      if (!mounted) return;
      showNutrioSnackBar(
        context,
        message: "Login failed: $e",
        type: NutrioSnack.error,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // ✅ Soft modern gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  cs.primaryContainer.withOpacity(0.75),
                  cs.surface,
                ],
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  children: [
                    const SizedBox(height: 8),

                    // ✅ LOGO (kept as NutrioLogo so Register can use it too)
                    NutrioLogo(cs: cs, subtitle: "Eat better. Live better."),

                    const SizedBox(height: 18),

                    // ✅ Form Card
                    Card(
                      elevation: 0,
                      color: cs.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(24),
                        side:
                        BorderSide(color: cs.outlineVariant.withOpacity(0.6)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                "Welcome back",
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Log in to continue your Nutrio journey",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              const SizedBox(height: 18),

                              TextFormField(
                                controller: _email,
                                enabled: !_loading,
                                keyboardType: TextInputType.emailAddress,
                                decoration: InputDecoration(
                                  labelText: "Email",
                                  prefixIcon: const Icon(Icons.email_rounded),
                                  filled: true,
                                  fillColor: cs.surfaceContainerHighest
                                      .withOpacity(0.55),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                                validator: _emailValidator,
                                textInputAction: TextInputAction.next,
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: _password,
                                enabled: !_loading,
                                obscureText: _obscure,
                                decoration: InputDecoration(
                                  labelText: "Password",
                                  prefixIcon: const Icon(Icons.lock_rounded),
                                  filled: true,
                                  fillColor: cs.surfaceContainerHighest
                                      .withOpacity(0.55),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(16),
                                    borderSide: BorderSide.none,
                                  ),
                                  suffixIcon: IconButton(
                                    onPressed: _loading
                                        ? null
                                        : () => setState(
                                            () => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                    ),
                                  ),
                                ),
                                validator: (v) => (v == null || v.length < 6)
                                    ? "Min 6 characters"
                                    : null,
                                onFieldSubmitted: (_) => _handleLogin(),
                              ),

                              const SizedBox(height: 10),

                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton(
                                  onPressed: _loading
                                      ? null
                                      : () => showNutrioSnackBar(
                                    context,
                                    message:
                                    "Forgot password coming soon",
                                    type: NutrioSnack.info,
                                  ),
                                  child: const Text("Forgot password?"),
                                ),
                              ),

                              const SizedBox(height: 6),

                              FilledButton(
                                onPressed: _loading ? null : _handleLogin,
                                style: FilledButton.styleFrom(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                                    : const Text(
                                  "Log In",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              OutlinedButton.icon(
                                onPressed: _loading
                                    ? null
                                    : () => showNutrioSnackBar(
                                  context,
                                  message:
                                  "Google sign-in is not wired up in this app",
                                  type: NutrioSnack.warning,
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding:
                                  const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.g_mobiledata_rounded),
                                label: const Text("Continue with Google"),
                              ),

                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Don't have an account?"),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () => Navigator.pushReplacementNamed(
                                      context,
                                      "/register",
                                    ),
                                    child: const Text("Create one"),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      "By continuing, you agree to Nutrio’s Terms & Privacy Policy.",
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(color: cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _emailValidator(String? v) {
    if (v == null || v.isEmpty) return "Email is required";
    final ok = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
        .hasMatch(v.trim().toLowerCase());
    return ok ? null : "Enter a valid email";
  }
}

/// ✅ Keep this widget PUBLIC (not _NutrioLogo) so Register can also use it
class NutrioLogo extends StatelessWidget {
  const NutrioLogo({
    super.key,
    required this.cs,
    this.subtitle = "Eat better. Live better.",
  });

  final ColorScheme cs;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 92,
          height: 92,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: cs.outlineVariant.withOpacity(0.6)),
            boxShadow: [
              BoxShadow(
                blurRadius: 18,
                offset: const Offset(0, 10),
                color: Colors.black.withOpacity(0.06),
              ),
            ],
          ),
          child: Image.asset(
            "assets/logo/logo.jpg", // ✅ correct path
            fit: BoxFit.contain,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          "Nutrio",
          style: Theme.of(context)
              .textTheme
              .headlineMedium
              ?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
