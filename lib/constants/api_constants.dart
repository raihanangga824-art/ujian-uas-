import 'package:flutter/foundation.dart' show kIsWeb;

/// Semua URL & endpoint dikumpulkan di sini.
/// DILARANG menulis URL langsung di UI atau Service.
class ApiConstant {
  // ---------------- BASE URL ----------------
  // Emulator Android  -> 10.0.2.2 (alias localhost laptop)
  // Chrome (web)      -> 127.0.0.1
  // HP fisik          -> ganti dengan IP laptop, mis. http://192.168.1.10:8000/api
  static String get baseUrlLaravel =>
      kIsWeb ? 'http://10.10.10.77:8000/api' : 'http://10.10.10.77:8000/api';

  static const String publicApiUrl = 'https://dragonball-api.com/api';

  // ---------------- AUTH ----------------
  static const String register = '/register';
  static const String login = '/login';
  static const String user = '/user';
  static const String logout = '/logout';

  // ---------------- CRUD ----------------
  static const String factions = '/factions'; // Tabel 1
  static const String characterCards = '/character-cards'; // Tabel 2

  // ---------------- PUBLIC API ----------------
  static const String characters = '/characters?limit=30';
  static String get charactersUrl => '$publicApiUrl$characters';

  // ---------------- LOCAL STORAGE KEY ----------------
  static const String tokenKey = 'auth_token';
}
