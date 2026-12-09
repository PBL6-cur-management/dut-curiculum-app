// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'me_role_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MeRoleDto _$MeRoleDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('MeRoleDto', json, ($checkedConvert) {
      final val = MeRoleDto(
        roleName: $checkedConvert('roleName', (v) => v as String),
        roleCode: $checkedConvert('roleCode', (v) => v as String?),
        scopeType: $checkedConvert('scopeType', (v) => v as String?),
        scopeUnit: $checkedConvert(
          'scopeUnit',
          (v) => v as Map<String, dynamic>?,
        ),
        derived: $checkedConvert('derived', (v) => v as bool?),
      );
      return val;
    });

Map<String, dynamic> _$MeRoleDtoToJson(MeRoleDto instance) => <String, dynamic>{
  'roleName': instance.roleName,
  'roleCode': instance.roleCode,
  'scopeType': instance.scopeType,
  'scopeUnit': instance.scopeUnit,
  'derived': instance.derived,
};
