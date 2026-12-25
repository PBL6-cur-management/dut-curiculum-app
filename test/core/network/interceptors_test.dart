import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/core/network/api_config.dart';
import 'package:dut_curriculum_app/core/network/api_key_interceptor.dart';
import 'package:dut_curriculum_app/core/network/api_paths.dart';
import 'package:dut_curriculum_app/core/network/session_expiry_interceptor.dart';
import 'package:dut_curriculum_app/core/session/session_events.dart';

import '../../support/stub_http_adapter.dart';

void main() {
  const root = 'https://synthetic.example';
  const testKey = 'ddut_test_key_123';
  late SessionEvents events;
  late StubHttpAdapter adapter;
  late Dio dio;
  late int expiredCount;
  late StreamSubscription<void> subscription;

  ResponseBody json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  setUp(() {
    events = SessionEvents();
    expiredCount = 0;
    subscription = events.expired.listen((_) => expiredCount++);
    adapter = StubHttpAdapter(
      (options) => options.path == ApiPaths.v1Semesters
          ? json(200, {'items': []})
          : json(401, {'code': 'API_KEY_INVALID', 'message': 'Khóa không hợp lệ'}),
    );
    dio = Dio(BaseOptions(baseUrl: '$root/api'))
      ..httpClientAdapter = adapter
      ..interceptors.addAll([
        ApiKeyInterceptor.withKey(testKey),
        SessionExpiryInterceptor(events),
      ]);
  });

  tearDown(() async {
    await subscription.cancel();
    await events.dispose();
  });

  test('every /v1 request carries the X-Api-Key header', () async {
    await dio.get<Object?>(ApiPaths.v1Semesters);
    expect(adapter.requests.single.headers[ApiConfig.apiKeyHeader], testKey);
    expect(
      adapter.requests.single.uri.toString(),
      '$root/api/v1/hoc-ky',
    );
  });

  test('401 on /v1 API does not announce session expiry', () async {
    await expectLater(
      dio.get<Object?>(ApiPaths.v1Cohorts),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expiredCount, 0);
  });

  test('401 on non-v1 path announces session expiry', () async {
    await expectLater(
      dio.get<Object?>('/protected'),
      throwsA(isA<DioException>()),
    );
    await Future<void>.delayed(Duration.zero);
    expect(expiredCount, 1);
  });
}
