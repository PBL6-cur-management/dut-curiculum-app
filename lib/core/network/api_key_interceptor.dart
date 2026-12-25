import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'api_config.dart';
import 'api_paths.dart';

@injectable
class ApiKeyInterceptor extends Interceptor {
  ApiKeyInterceptor() : _apiKey = ApiConfig.apiKey;

  ApiKeyInterceptor.withKey(this._apiKey);

  final String _apiKey;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (options.path.startsWith(ApiPaths.v1Prefix) && _apiKey.isNotEmpty) {
      options.headers[ApiConfig.apiKeyHeader] = _apiKey;
    }
    handler.next(options);
  }
}
