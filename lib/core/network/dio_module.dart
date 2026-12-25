import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import 'api_config.dart';
import 'api_key_interceptor.dart';
import 'session_expiry_interceptor.dart';

@module
abstract class NetworkModule {
  @singleton
  Dio dio(
    ApiKeyInterceptor apiKey,
    SessionExpiryInterceptor expiry,
  ) => Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl.replaceFirst(RegExp(r'/+$'), ''),
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
    ),
  )..interceptors.addAll([apiKey, expiry]);
}
