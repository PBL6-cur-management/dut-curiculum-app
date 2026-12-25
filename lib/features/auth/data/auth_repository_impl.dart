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
    final tempFile = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.tmp',
    );
    final payload = jsonEncode({
      'id': user.id,
      'username': user.username,
      'userCode': user.userCode,
      'fullName': user.fullName,
      'email': user.email,
    });
    try {
      await tempFile.writeAsString(payload, flush: true);
      await tempFile.rename(file.path);
    } catch (_) {
      await _deleteFileBestEffort(tempFile);
      rethrow;
    }
    return user;
  }

  @override
  Future<SessionUser?> currentUser() async {
    final file = await _sessionFile();
    if (!await file.exists()) {
      return null;
    }
    final Object? decoded;
    try {
      final raw = await file.readAsString();
      decoded = jsonDecode(raw);
    } on FormatException {
      await _deleteFileBestEffort(file);
      return null;
    }
    if (decoded is! Map<String, dynamic>) {
      await _deleteFileBestEffort(file);
      return null;
    }
    try {
      final id = decoded['id'];
      final username = decoded['username'];
      final userCode = decoded['userCode'];
      final fullName = decoded['fullName'];
      final email = decoded['email'];
      if (id is! String ||
          id.trim().isEmpty ||
          username is! String ||
          username.trim().isEmpty ||
          userCode is! String ||
          userCode.trim().isEmpty ||
          fullName is! String ||
          fullName.trim().isEmpty ||
          email is! String?) {
        await _deleteFileBestEffort(file);
        return null;
      }
      return SessionUser(
        id: id,
        username: username,
        userCode: userCode,
        fullName: fullName,
        email: email,
        mustChangePassword: false,
        roleNames: const ['Sinh viên dDUT'],
      );
    } on TypeError {
      await _deleteFileBestEffort(file);
      return null;
    }
  }

  @override
  Future<void> logout() async {
    final file = await _sessionFile();
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> _deleteFileBestEffort(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Best-effort cleanup of corrupt or temporary files.
    }
  }

  Future<File> _sessionFile() async {
    final dir = await _supportDirectory();
    return File('${dir.path}/$_sessionFileName');
  }
}
