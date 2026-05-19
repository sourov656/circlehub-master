import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Core application-wide constants for CircleHub.
///
/// Values that may differ per environment are loaded from `.env` via
/// [flutter_dotenv]. All other constants are compile-time literals.
class AppConstants {
  AppConstants._();

  // ─── App Info ────────────────────────────────────────────────────────────
  static const String appName = 'CircleHub';
  static const String appVersion = '1.0.0';

  // ─── API ─────────────────────────────────────────────────────────────────
  /// Reads `API_BASE_URL` from `.env`; falls back to production URL.
  static String get baseUrl =>
      dotenv.env['API_BASE_URL'] ?? 'https://circlehubjnu.vercel.app';

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 30);

  // ─── Secure Storage Keys ─────────────────────────────────────────────────
  static const String accessTokenKey = 'ch_access_token';
  static const String userKey = 'ch_user';

  // ─── Pagination ──────────────────────────────────────────────────────────
  static const int defaultPageSize = 20;
  static const int homePreviewLimit = 5;

  // ─── Item Types ──────────────────────────────────────────────────────────
  static const String typeLost = 'lost';
  static const String typeFound = 'found';
  static const String typeShare = 'share';

  // ─── Item Categories ─────────────────────────────────────────────────────
  static const List<String> itemCategories = [
    'electronics',
    'personal',
    'documents',
    'clothing',
    'accessories',
    'books',
    'other',
  ];
}
