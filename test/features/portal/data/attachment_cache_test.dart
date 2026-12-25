import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/features/portal/data/remote/attachment_cache.dart';

void main() {
  late Directory tempDir;
  late AttachmentCache cache;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('ddut_att_cache_test_');
    cache = AttachmentCache.withDirectory(() async => tempDir);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('different tracks and revisions produce distinct cache paths', () async {
    final trackA = await cache.pathFor(
      'CNTT-KS-K26-1.0-1025060-CNPM-r1',
      'Đề cương.pdf',
    );
    final trackB = await cache.pathFor(
      'CNTT-KS-K26-1.0-1025060-HTTT-r1',
      'Đề cương.pdf',
    );
    final rev2 = await cache.pathFor(
      'CNTT-KS-K26-1.0-1025060-CNPM-r2',
      'Đề cương.pdf',
    );

    expect(trackA, isNot(trackB));
    expect(trackA, isNot(rev2));
    expect(trackA.endsWith('.pdf'), isTrue);
  });

  test('long filename is truncated safely while preserving extension', () async {
    final longName = '${'tai-lieu-hoc-phan-' * 12}ban-hanh.docx';
    final path = await cache.pathFor(
      'CNTT-KS-K26-1.0-1025060-CNPM-r3',
      longName,
    );
    final fileName = path.split('/').last;

    expect(fileName.length, lessThanOrEqualTo(AttachmentCache.maxFileNameLength));
    expect(fileName.endsWith('.docx'), isTrue);
  });
}
