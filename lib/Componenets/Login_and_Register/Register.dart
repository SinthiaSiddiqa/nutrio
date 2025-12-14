import "package:flutter/material.dart";
import "package:dio/dio.dart";

import "Login.dart"; // NutrioLogo + showNutrioSnackBar + NutrioSnack
import "../../storage/auth_storage.dart";
import "../../api/api_client.dart";
import "../../services/auth_service.dart";
import "../../api/api_exception.dart";

import "../Home/Home.dart"; // adjust path if needed

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  bool _obscure1 = true;
  bool _obscure2 = true;

  final AuthStorage _storage = AuthStorage();
  late final ApiClient _apiClient = ApiClient(storage: _storage);
  late final AuthService _authService =
  AuthService(api: _apiClient, storage: _storage);

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (_loading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {
      await _authService.register(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
      );

      if (!mounted) return;

      showNutrioSnackBar(
        context,
        message: "Account created ✅",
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
      (err is ApiException) ? err.message : (e.message ?? "Register failed");

      if (!mounted) return;
      showNutrioSnackBar(context, message: msg, type: NutrioSnack.error);
    } catch (e) {
      if (!mounted) return;
      showNutrioSnackBar(
        context,
        message: "Register failed: $e",
        type: NutrioSnack.error,
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  InputDecoration _filledInput(
      BuildContext context, {
        required String label,
        required IconData icon,
        Widget? suffixIcon,
        String? helperText,
      }) {
    final cs = Theme.of(context).colorScheme;
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      prefixIcon: Icon(icon),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: cs.surfaceContainerHighest.withOpacity(0.55),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: Stack(
        children: [
          // ✅ background like Login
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

                    // ✅ same header style
                    NutrioLogo(
                      cs: cs,
                      subtitle: "Create your healthy routine",
                    ),

                    const SizedBox(height: 18),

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
                                "Create account",
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                "Sign up to start your Nutrio journey",
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyMedium
                                    ?.copyWith(color: cs.onSurfaceVariant),
                              ),
                              const SizedBox(height: 18),

                              TextFormField(
                                controller: _name,
                                enabled: !_loading,
                                textCapitalization: TextCapitalization.words,
                                decoration: _filledInput(
                                  context,
                                  label: "Full name",
                                  icon: Icons.person_rounded,
                                ),
                                validator: (v) => (v == null || v.trim().length < 2)
                                    ? "Enter your name"
                                    : null,
                                textInputAction: TextInputAction.next,
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: _email,
                                enabled: !_loading,
                                keyboardType: TextInputType.emailAddress,
                                decoration: _filledInput(
                                  context,
                                  label: "Email",
                                  icon: Icons.email_rounded,
                                ),
                                validator: (v) {
                                  if (v == null || v.trim().isEmpty) {
                                    return "Email is required";
                                  }
                                  final ok = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$")
                                      .hasMatch(v.trim().toLowerCase());
                                  return ok ? null : "Enter a valid email";
                                },
                                textInputAction: TextInputAction.next,
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: _password,
                                enabled: !_loading,
                                obscureText: _obscure1,
                                decoration: _filledInput(
                                  context,
                                  label: "Password",
                                  icon: Icons.lock_rounded,
                                  helperText: "Min 6 characters",
                                  suffixIcon: IconButton(
                                    onPressed: _loading
                                        ? null
                                        : () => setState(() => _obscure1 = !_obscure1),
                                    icon: Icon(
                                      _obscure1
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                    ),
                                  ),
                                ),
                                validator: (v) =>
                                (v == null || v.length < 6) ? "Min 6 characters" : null,
                                textInputAction: TextInputAction.next,
                              ),

                              const SizedBox(height: 12),

                              TextFormField(
                                controller: _confirm,
                                enabled: !_loading,
                                obscureText: _obscure2,
                                decoration: _filledInput(
                                  context,
                                  label: "Confirm password",
                                  icon: Icons.verified_user_rounded,
                                  suffixIcon: IconButton(
                                    onPressed: _loading
                                        ? null
                                        : () => setState(() => _obscure2 = !_obscure2),
                                    icon: Icon(
                                      _obscure2
                                          ? Icons.visibility_rounded
                                          : Icons.visibility_off_rounded,
                                    ),
                                  ),
                                ),
                                validator: (v) =>
                                (v != _password.text) ? "Passwords do not match" : null,
                                onFieldSubmitted: (_) => _handleRegister(),
                              ),

                              const SizedBox(height: 18),

                              FilledButton(
                                onPressed: _loading ? null : _handleRegister,
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _loading
                                    ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                                    : const Text(
                                  "Create account",
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 12),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text("Already have an account?"),
                                  TextButton(
                                    onPressed: _loading
                                        ? null
                                        : () => Navigator.pushReplacementNamed(
                                      context,
                                      "/login",
                                    ),
                                    child: const Text("Log in"),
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
}
