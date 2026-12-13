class ApiSession {
  static const String baseUrl = String.fromEnvironment(
    'BASE_URL',
    defaultValue: 'http://localhost:3000/api',
  );

  static String accessToken = '';
  static String userName = 'Pengguna';
}