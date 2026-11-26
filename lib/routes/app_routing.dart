import 'package:flutter/material.dart';

import '../models/character_card_model.dart';
import '../models/character_model.dart';
import '../screens/card_form_page.dart';
import '../screens/explore_detail_page.dart';
import '../screens/login_page.dart';
import '../screens/main_page.dart';
import '../screens/register_page.dart';
import '../screens/splash_screen.dart';

/// Argumen untuk halaman form card (tambah / edit / tambah dari Explore)
class CardFormArgs {
  final CharacterCardModel? card; // diisi saat EDIT
  final String? prefillTitle; // diisi saat tambah dari Explore
  final String? prefillImage;
  final String? prefillNotes;
  final String? prefillRace;
  final String? prefillKi;

  CardFormArgs({
    this.card,
    this.prefillTitle,
    this.prefillImage,
    this.prefillNotes,
    this.prefillRace,
    this.prefillKi,
  });
}

class AppRouting {
  // ---------- NAMA ROUTE ----------
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String main = '/main';
  static const String exploreDetail = '/explore-detail';
  static const String cardForm = '/card-form';

  // ---------- onGenerateRoute ----------
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => const SplashScreen());
      case login:
        return MaterialPageRoute(builder: (_) => const LoginPage());
      case register:
        return MaterialPageRoute(builder: (_) => const RegisterPage());
      case main:
        return MaterialPageRoute(builder: (_) => const MainPage());
      case exploreDetail:
        // data karakter dikirim lewat arguments
        final character = settings.arguments as CharacterModel;
        return MaterialPageRoute(
            builder: (_) => ExploreDetailPage(character: character));
      case cardForm:
        final args = settings.arguments as CardFormArgs? ?? CardFormArgs();
        return MaterialPageRoute(builder: (_) => CardFormPage(args: args));
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(child: Text('Route ${settings.name} tidak ditemukan')),
          ),
        );
    }
  }
}
