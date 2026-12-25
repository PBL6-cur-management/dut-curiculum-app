import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/features/auth/data/auth_repository_impl.dart';

void main() {
  late Directory tempDir;
  late AuthRepositoryImpl repository;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ddut_auth_test_');
    repository = AuthRepositoryImpl.withDirectory(() async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('login persists simulated dDUT student session and restores it', () async {
    expect(await repository.currentUser(), isNull);
    final signedIn = await repository.login('demo.sinhvien', 'demo');
    expect(signedIn.username, 'demo.sinhvien');
    expect(signedIn.userCode, '102260001');
    expect(signedIn.mustChangePassword, isFalse);

    final restored = await repository.currentUser();
    expect(restored, signedIn);

    await repository.logout();
    expect(await repository.currentUser(), isNull);
  });
}
