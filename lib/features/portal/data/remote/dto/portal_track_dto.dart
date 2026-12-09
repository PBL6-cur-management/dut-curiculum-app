import 'package:json_annotation/json_annotation.dart';

import '../../../domain/model/curriculum_track.dart';

part 'portal_track_dto.g.dart';

@JsonSerializable()
class PortalTrackDto {
  const PortalTrackDto({required this.id, this.trackCode, required this.trackName});

  factory PortalTrackDto.fromJson(Map<String, dynamic> json) =>
      _$PortalTrackDtoFromJson(json);

  @JsonKey(readValue: _id)
  final String id;
  @JsonKey(readValue: _code)
  final String? trackCode;
  @JsonKey(readValue: _name)
  final String trackName;

  // Accept the catalog reference and the flattened portal reference.
  static Object? _id(Map json, String key) => json[key] ?? json['trackId'];
  static Object? _code(Map json, String key) => json[key] ?? json['code'];
  static Object? _name(Map json, String key) => json[key] ?? json['name'];

  Map<String, dynamic> toJson() => _$PortalTrackDtoToJson(this);

  CurriculumTrack toDomain() =>
      CurriculumTrack(id: id, code: trackCode, name: trackName);
}
