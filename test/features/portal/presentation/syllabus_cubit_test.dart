import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dut_curriculum_app/core/network/api_exception.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/material_kind.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/syllabus_attachment.dart';
import 'package:dut_curriculum_app/features/portal/presentation/syllabus/syllabus_cubit.dart';
import 'package:dut_curriculum_app/features/portal/presentation/syllabus/syllabus_state.dart';

import '../../../support/domain_samples.dart';
import '../../../support/test_doubles.dart';

void main() {
  late MockPortalUseCases portal;
  late MockAttachmentViewer viewer;

  setUpAll(() {
    registerFallbackValue(
      const SyllabusAttachment(
        fileName: 'sample.pdf',
        kind: MaterialKind.other,
        sizeBytes: 1,
      ),
    );
  });

  setUp(() {
    portal = MockPortalUseCases();
    viewer = MockAttachmentViewer();
  });

  blocTest<SyllabusCubit, SyllabusState>(
    'load fetches pinned syllabus for courseCode',
    build: () {
      when(
        () => portal.syllabus(portalContext, '1025060', trackCode: null),
      ).thenAnswer((_) async => syllabusSample());
      return SyllabusCubit(portal, viewer, portalContext, syllabusTarget);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const SyllabusState(),
      SyllabusState(isLoading: false, data: syllabusSample()),
    ],
  );

  blocTest<SyllabusCubit, SyllabusState>(
    'openAttachment passes revisionNumber, downloads via fileName, and launches viewer',
    build: () {
      when(
        () => portal.syllabus(portalContext, '1025060', trackCode: null),
      ).thenAnswer((_) async => syllabusSample());
      when(
        () => portal.downloadAttachment(
          portalContext,
          '1025060',
          any(),
          trackCode: null,
          revisionNumber: 1,
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async => '/tmp/de-cuong-1025060.pdf');
      when(
        () => viewer.open('/tmp/de-cuong-1025060.pdf'),
      ).thenAnswer((_) async {});
      return SyllabusCubit(portal, viewer, portalContext, syllabusTarget);
    },
    act: (cubit) async {
      await cubit.load();
      await cubit.openAttachment(syllabusSample().attachments.single);
    },
    verify: (_) {
      verify(
        () => portal.downloadAttachment(
          portalContext,
          '1025060',
          any(),
          trackCode: null,
          revisionNumber: 1,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
      verify(() => viewer.open('/tmp/de-cuong-1025060.pdf')).called(1);
    },
  );

  blocTest<SyllabusCubit, SyllabusState>(
    'load failure surfaces error message',
    build: () {
      when(
        () => portal.syllabus(portalContext, '1025060', trackCode: null),
      ).thenThrow(
        const ApiException(
          statusCode: 404,
          code: 'API_SYLLABUS_NOT_ISSUED',
          message: 'Chưa có đề cương',
        ),
      );
      return SyllabusCubit(portal, viewer, portalContext, syllabusTarget);
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      const SyllabusState(),
      const SyllabusState(isLoading: false, errorMessage: 'Chưa có đề cương'),
    ],
  );
}
