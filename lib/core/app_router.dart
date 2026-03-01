import 'package:flutter/material.dart';
import '../views/auth/login_view.dart';
import '../views/auth/register_view.dart';
import '../views/main/home_view.dart';
import '../views/main/search_view.dart';
import '../views/main/messages_view.dart';
import '../views/main/profile_view.dart';
import '../views/main/navigation_view.dart';
import '../views/auth/splash_view.dart';

class AppRouter {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String navigation = '/navigation';
  static const String home = '/home';
  static const String search = '/search';
  static const String messages = '/messages';
  static const String profile = '/profile';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashView(),
          settings: settings,
        );
      case login:
        return MaterialPageRoute(
          builder: (_) => const LoginView(),
          settings: settings,
        );
      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterView(),
          settings: settings,
        );
      case navigation:
        return MaterialPageRoute(
          builder: (_) => const NavigationView(),
          settings: settings,
        );
      case home:
        return MaterialPageRoute(
          builder: (_) => const HomeView(),
          settings: settings,
        );
      case search:
        return MaterialPageRoute(
          builder: (_) => const SearchView(),
          settings: settings,
        );
      case messages:
        return MaterialPageRoute(
          builder: (_) => const MessagesView(),
          settings: settings,
        );
      case profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileView(),
          settings: settings,
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const SplashView(),
          settings: settings,
        );
    }
  }

  static Future<T?> pushNamed<T>(BuildContext context, String route, {Object? arguments}) {
    return Navigator.of(context).pushNamed<T>(route, arguments: arguments);
  }

  static Future<T?> pushReplacementNamed<T>(BuildContext context, String route, {Object? arguments}) {
    return Navigator.of(context).pushReplacementNamed<T, T>(route, arguments: arguments);
  }

  static void pop<T>(BuildContext context, [T? result]) {
    Navigator.of(context).pop<T>(result);
  }

  static Future<T?> pushNamedAndClearStack<T>(BuildContext context, String route, {Object? arguments}) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(
      route,
      (route) => false,
      arguments: arguments,
    );
  }
}
