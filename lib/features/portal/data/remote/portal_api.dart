import 'dart:io';

import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import '../../../../core/network/api_config.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/network/api_paths.dart';
import '../../../../core/network/contract_exception.dart';
import '../../domain/model/cohort.dart';
import '../../domain/model/curriculum.dart';
import '../../domain/model/portal_context.dart';
import '../../domain/model/portal_program.dart';
import '../../domain/model/semester.dart';
import '../../domain/model/syllabus.dart';
import '../../domain/model/syllabus_attachment.dart';
import 'attachment_cache.dart';
import 'dto/ddut_v1_dtos.dart';

@singleton
class PortalApi {
  PortalApi(this._dio, this._strings, this._cache);

  final Dio _dio;
  final AppLocalizations _strings;
  final AttachmentCache _cache;

  Future<List<Semester>> semesters() => _get(
    ApiPaths.v1Semesters,
    (body) => DdutV1Parsers.parseSemesters(_object(body)),
  );

  Future<List<Cohort>> cohorts() => _get(
    ApiPaths.v1Cohorts,
    (body) => DdutV1Parsers.parseCohorts(_object(body)),
  );

  Future<
    ({
      String? cohortCode,
      String? semesterCode,
      List<PortalProgram> items,
      int total,
      int page,
      int pageSize,
    })
  >
  programs({
    String? cohortCode,
    String? semesterCode,
    String? search,
    int page = 1,
    int pageSize = ApiConfig.programCatalogPageSize,
  }) => _get(
    ApiPaths.v1Programs,
    (body) => DdutV1Parsers.parseProgramCatalog(_object(body)),
    query: {
      if (cohortCode != null && cohortCode.trim().isNotEmpty)
        'cohortCode': cohortCode.trim(),
      if (semesterCode != null && semesterCode.trim().isNotEmpty)
        'semesterCode': semesterCode.trim(),
      if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
      'page': page,
      'pageSize': pageSize,
    },
  );

  Future<Curriculum> programVersion(String programCode, String versionNumber) =>
      _get(
        ApiPaths.v1ProgramVersion(programCode, versionNumber),
        (body) => DdutV1Parsers.parseProgramVersion(_object(body)),
      );

  Future<Syllabus> syllabus(
    PortalContext context,
    String courseCode, {
    String? trackCode,
  }) => _get(
    ApiPaths.v1Syllabus(courseCode),
    (body) => DdutV1Parsers.parseSyllabus(_object(body)),
    query: _syllabusQuery(context, trackCode: trackCode),
  );

  Future<String> downloadAttachment(
    PortalContext context,
    String courseCode,
    SyllabusAttachment attachment, {
    String? trackCode,
    int? revisionNumber,
    void Function(int received, int total)? onProgress,
  }) async {
    final normalizedTrack = trackCode?.trim();
    final cacheKeyParts = <String>[
      context.programCode,
      context.versionNumber,
      courseCode,
      if (normalizedTrack != null && normalizedTrack.isNotEmpty)
        normalizedTrack,
      if (revisionNumber != null) 'r$revisionNumber',
    ];
    final targetPath = await _cache.pathFor(
      cacheKeyParts.join('-'),
      attachment.fileName,
    );
    final tempPath =
        '$targetPath.${DateTime.now().microsecondsSinceEpoch}.tmp';
    final tempFile = File(tempPath);
    try {
      await _dio.download(
        ApiPaths.v1SyllabusAttachment(courseCode, attachment.fileName),
        tempPath,
        queryParameters: _syllabusQuery(context, trackCode: trackCode),
        onReceiveProgress: onProgress,
        deleteOnError: true,
      );
      await tempFile.rename(targetPath);
      return targetPath;
    } on DioException catch (error) {
      await _deleteIfExists(tempFile);
      throw _apiException(error);
    } catch (_) {
      await _deleteIfExists(tempFile);
      rethrow;
    }
  }

  Map<String, dynamic> _syllabusQuery(
    PortalContext context, {
    String? trackCode,
  }) => {
    'program': context.programCode,
    'programVersion': context.versionNumber,
    if (trackCode != null && trackCode.trim().isNotEmpty)
      'trackCode': trackCode.trim(),
  };

  Future<T> _get<T>(
    String path,
    T Function(Object? body) decode, {
    Map<String, dynamic>? query,
  }) async {
    try {
      final response = await _dio.get<Object?>(path, queryParameters: query);
      return decode(response.data);
    } on DioException catch (error) {
      throw _apiException(error);
    } on ContractException catch (error) {
      throw ContractException(_strings.invalidResponse(error.message));
    } on FormatException catch (error) {
      throw ContractException(_strings.invalidResponse(error.toString()));
    }
  }

  ApiException _apiException(DioException error) => ApiException.fromDio(
    error,
    networkMessage: _strings.networkError,
    rateLimitMessage: _strings.rateLimitedWithRetry,
    genericRateLimitMessage: _strings.rateLimitedGeneric,
  );

  Future<void> _deleteIfExists(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } on FileSystemException {
      // Best-effort temp file cleanup.
    }
  }

  Map<String, dynamic> _object(Object? body) {
    if (body is Map<String, dynamic>) {
      return body;
    }
    throw ContractException(body.runtimeType.toString());
  }
}
