abstract final class ApiConfig {
  static const rawBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://ctdt.oguri-lab.io.vn/api',
  );
  static const rawApiKey = String.fromEnvironment('DDUT_API_KEY');
  static String get baseUrl => rawBaseUrl.trim();
  static String get apiKey => rawApiKey.trim();
  static const apiKeyHeader = 'x-api-key';
  static const connectTimeout = Duration(seconds: 15);
  static const receiveTimeout = Duration(seconds: 30);
  static const programCatalogPageSize = 50;
  static const unauthorizedStatus = 401;
  static const sessionRequiredCode = 'SESSION_REQUIRED';
  static const passwordChangeRequiredCode = 'PASSWORD_CHANGE_REQUIRED';
  static const networkErrorCode = 'NETWORK';
  static const httpErrorCode = 'HTTP';
}
