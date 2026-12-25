import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/core/network/contract_exception.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/course_requisite.dart';
import 'package:dut_curriculum_app/features/portal/domain/model/material_kind.dart';

void main() {
  test('MaterialKind parses known wire values and rejects unknown', () {
    expect(MaterialKind.parse('SIGNED_SYLLABUS'), MaterialKind.signedSyllabus);
    expect(MaterialKind.parse('TEXTBOOK'), MaterialKind.textbook);
    expect(MaterialKind.parse('LECTURE_SLIDES'), MaterialKind.lectureSlides);
    expect(MaterialKind.parse('OTHER'), MaterialKind.other);
    expect(() => MaterialKind.parse('UNKNOWN'), throwsA(isA<ContractException>()));
  });

  test('RequisiteType parses known wire values and rejects unknown', () {
    expect(RequisiteType.parse('PREREQUISITE'), RequisiteType.prerequisite);
    expect(RequisiteType.parse('PRIOR'), RequisiteType.prior);
    expect(RequisiteType.parse('COREQUISITE'), RequisiteType.corequisite);
    expect(() => RequisiteType.parse('INVALID'), throwsA(isA<ContractException>()));
  });
}
