// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'portal_track_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

PortalTrackDto _$PortalTrackDtoFromJson(Map<String, dynamic> json) =>
    $checkedCreate('PortalTrackDto', json, ($checkedConvert) {
      final val = PortalTrackDto(
        id: $checkedConvert(
          'id',
          (v) => v as String,
          readValue: PortalTrackDto._id,
        ),
        trackCode: $checkedConvert(
          'trackCode',
          (v) => v as String?,
          readValue: PortalTrackDto._code,
        ),
        trackName: $checkedConvert(
          'trackName',
          (v) => v as String,
          readValue: PortalTrackDto._name,
        ),
      );
      return val;
    });

Map<String, dynamic> _$PortalTrackDtoToJson(PortalTrackDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'trackCode': instance.trackCode,
      'trackName': instance.trackName,
    };
