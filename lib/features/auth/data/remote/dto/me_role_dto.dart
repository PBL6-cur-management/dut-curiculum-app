import 'package:json_annotation/json_annotation.dart';

part 'me_role_dto.g.dart';

@JsonSerializable()
class MeRoleDto {
  const MeRoleDto({required this.roleName, this.roleCode, this.scopeType, this.scopeUnit, this.derived});

  factory MeRoleDto.fromJson(Map<String, dynamic> json) =>
      _$MeRoleDtoFromJson(json);

  final String roleName;
  final String? roleCode;
  final String? scopeType;
  final Map<String, dynamic>? scopeUnit;
  final bool? derived;

  Map<String, dynamic> toJson() => _$MeRoleDtoToJson(this);
}
