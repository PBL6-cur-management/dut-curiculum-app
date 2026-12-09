import 'package:equatable/equatable.dart';

class SessionUser extends Equatable {
  const SessionUser({
    required this.id,
    required this.username,
    required this.userCode,
    required this.fullName,
    required this.email,
    required this.mustChangePassword,
    required this.roleNames,
    this.activeRoleCode,
    this.availableRoles = const [],
    this.permissions = const [],
    this.canApprove = false,
  });

  final String id;
  final String username;
  final String userCode;
  final String fullName;
  final String? email;
  final bool mustChangePassword;
  final List<String> roleNames;
  final String? activeRoleCode;
  final List<SessionRole> availableRoles;
  final List<String> permissions;
  final bool canApprove;

  SessionUser copyWith({bool? mustChangePassword}) => SessionUser(
    id: id,
    username: username,
    userCode: userCode,
    fullName: fullName,
    email: email,
    mustChangePassword: mustChangePassword ?? this.mustChangePassword,
    roleNames: roleNames,
    activeRoleCode: activeRoleCode,
    availableRoles: availableRoles,
    permissions: permissions,
    canApprove: canApprove,
  );

  @override
  List<Object?> get props => [
    id,
    username,
    userCode,
    fullName,
    email,
    mustChangePassword,
    roleNames,
    activeRoleCode,
    availableRoles,
    permissions,
    canApprove,
  ];
}

class SessionRole extends Equatable {
  const SessionRole({required this.code, required this.name});
  final String? code;
  final String name;
  @override
  List<Object?> get props => [code, name];
}
