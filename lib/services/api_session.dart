class ApiSession {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'https://qalamku.strkom.id/api',
  );

  static const String googleWebClientId =
      '623767658536-1q93qr88m4pbshla7nad9vfmbbkfma21.apps.googleusercontent.com';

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

  /// Header untuk upload multipart (tanpa Content-Type JSON).
  static Map<String, String> authHeaders({String? token}) {
    final activeToken =
        (token != null && token.isNotEmpty) ? token : accessToken;
    return {
      'ngrok-skip-browser-warning': 'true',
      if (activeToken.isNotEmpty) 'Authorization': 'Bearer $activeToken',
    };
  }

  /// Mengubah path relatif server (/uploads/...) menjadi URL penuh.
  static String? resolveAssetUrl(String? raw) {
    final value = raw?.trim() ?? '';
    if (value.isEmpty) return null;
    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }
    if (value.startsWith('/')) {
      final uri = Uri.parse(baseUrl);
      final portPart = (uri.hasPort && uri.port != 80 && uri.port != 443)
          ? ':${uri.port}'
          : '';
      return '${uri.scheme}://${uri.host}$portPart$value';
    }
    return null;
  }
}
