import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'package:resepkita_app/app/modules/auth/views/login_view.dart';
import 'package:resepkita_app/app/modules/auth/views/register_view.dart';
import 'package:resepkita_app/app/modules/home/views/home_view.dart';
import 'package:resepkita_app/app/modules/detail/views/detail_view.dart';
import 'package:resepkita_app/app/modules/notes/views/notes_view.dart';
import 'package:resepkita_app/app/modules/profile/views/profile_view.dart';
import 'package:resepkita_app/app/modules/settings/views/settings_view.dart';

import 'app_routes.dart';

class AppPages {
  AppPages._();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final isAuthenticated = FirebaseAuth.instance.currentUser != null;

    Widget page;

    switch (settings.name) {
      case AppRoutes.login:
        page = isAuthenticated ? HomeView() : const LoginView();
        break;

      case AppRoutes.register:
        page = isAuthenticated ? HomeView() : const RegisterView();
        break;

      case AppRoutes.home:
        page = isAuthenticated ? HomeView() : const LoginView();
        break;

      case AppRoutes.detail:
        page = isAuthenticated ? DetailView() : const LoginView();
        break;

      case AppRoutes.notes:
        page = isAuthenticated ? NotesView() : const LoginView();
        break;

      case AppRoutes.profile:
        page = isAuthenticated ? const ProfileView() : const LoginView();
        break;

      case AppRoutes.settings:
        page = isAuthenticated ? const SettingsView() : const LoginView();
        break;

      default:
        page = isAuthenticated ? HomeView() : const LoginView();
    }

    return MaterialPageRoute(builder: (_) => page, settings: settings);
  }
}
