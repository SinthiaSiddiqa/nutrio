import 'package:flutter/material.dart';
import 'Componenets/Login_and_Register/Login.dart';
import 'Componenets/Login_and_Register/Register.dart';
import 'Componenets/Home/Home.dart';

/// Global theme controller used by MyApp and Settings
final ValueNotifier<ThemeMode> themeModeNotifier =
ValueNotifier<ThemeMode>(ThemeMode.light);

class NutrioRouter {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: const RouteSettings(name: '/login'),
        );
      case '/register':
        return MaterialPageRoute(
          builder: (_) => const RegisterPage(),
          settings: const RouteSettings(name: '/register'),
        );
      case '/home':
        return MaterialPageRoute(
          builder: (_) => const HomePage(),
          settings: const RouteSettings(name: '/home'),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const LoginPage(),
          settings: const RouteSettings(name: '/login'),
        );
    }
  }
}
