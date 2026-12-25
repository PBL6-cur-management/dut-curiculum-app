import 'dart:convert';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/model/session_user.dart';
import '../domain/repository/auth_repository.dart';

/// Local simulated student session for the dDUT replica shell.
/// Curriculum, PLO, and syllabus data are fetched from the CTĐT partner API
/// (`/api/v1/*`) using the configured `X-Api-Key`.
@Singleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl() : _supportDirectory = getApplicationSupportDirectory;

  AuthRepositoryImpl.withDirectory(this._supportDirectory);

  static const _sessionFileName = 'ddut_session.json';
  static const _demoUsername = 'demo.sinhvien';
  static const _demoFullName = 'Sinh viên dDUT (Mô phỏng)';
  static const _demoStudentCode = '102260001';

  final Future<Directory> Function() _supportDirectory;

  @override
  Future<SessionUser> login(String username, String password) async {
    final normalized = username.trim();
    final isDemo = normalized.toLowerCase() == _demoUsername;
    final user = SessionUser(
      id: 'local:$normalized',
      username: normalized,
      userCode: isDemo ? _demoStudentCode : normalized.toUpperCase(),
      fullName: isDemo ? _demoFullName : 'Sinh viên $normalized',
      email: normalized.contains('@') ? normalized : '$normalized@sv1.dut.udn.vn',
      mustChangePassword: false,
      roleNames: const ['Sinh viên dDUT'],
    );
    final file = await _sessionFile();
    await file.writeAsString(
      jsonEncode({
        'id': user.id,
        'username': user.username,
        'userCode': user.userCode,
        'fullName': user.fullName,
        'email': user.email,
      }),
    );
    return user;
  }

  @override
  Future<SessionUser?> currentUser() async {
    final file = await _sessionFile();
    if (!await file.exists()) {
      return null;
    }
    final raw = await file.readAsString();
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }
    final username = decoded['username'] as String?;
    final fullName = decoded['fullName'] as String?;
    final userCode = decoded['userCode'] as String?;
    final id = decoded['id'] as String?;
    if (username == null || fullName == null || userCode == null || id == null) {
      return null;
    }
    return SessionUser(
      id: id,
      username: username,
      userCode: userCode,
      fullName: fullName,
      email: decoded['email'] as String?,
      mustChangePassword: false,
      roleNames: const ['Sinh viên dDUT'],
    );
  }

  @override
  Future<void> logout() async {
    final file = await _sessionFile();
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<File> _sessionFile() async {
    final dir = await _supportDirectory();
    return File('${dir.path}/$_sessionFileName');
  }
}
