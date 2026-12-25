import 'package:equatable/equatable.dart';

import 'material_kind.dart';

class SyllabusAttachment extends Equatable {
  const SyllabusAttachment({
    required this.fileName,
    required this.kind,
    required this.sizeBytes,
  });

  final String fileName;
  final MaterialKind kind;
  final int sizeBytes;

  @override
  List<Object?> get props => [fileName, kind, sizeBytes];
}
