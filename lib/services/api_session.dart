class ApiSession {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://qalamku.strkom.id/api',
  );

  /// Isi dengan OAuth 2.0 Web Client ID dari Google Cloud Console
  /// (harus sama dengan GOOGLE_CLIENT_ID di .env qalamku-backend).
  static const String googleWebClientId = '623767658536-1q93qr88m4pbshla7nad9vfmbbkfma21.apps.googleusercontent.com';

  static String accessToken = '';
  static String userName = 'Pengguna';

  static Map<String, String> headers({String? token}) {
    final activeToken =
        (token != null && token.isNotEmpty) ? token : accessToken;
    return {
      'Content-Type': 'application/json',
      'ngrok-skip-browser-warning': 'true',
      if (activeToken.isNotEmpty) 'Authorization': 'Bearer $activeToken',
    };
  }
}