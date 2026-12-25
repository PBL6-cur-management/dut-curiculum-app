import 'package:flutter_test/flutter_test.dart';
import 'package:dut_curriculum_app/common/widgets/startup_error_app.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';
import 'package:dut_curriculum_app/main.dart';

import '../../support/domain_samples.dart';

void main() {
  late AppLocalizations strings;

  setUpAll(() async => strings = await loadStrings());

  testWidgets(
    'shows the missing base URL message without an exception prefix',
    (tester) async {
      await tester.pumpWidget(
        StartupErrorApp(message: strings.missingApiBaseUrl),
      );
      await tester.pumpAndSettle();

      expect(find.text(strings.missingApiBaseUrl), findsOneWidget);
      expect(find.textContaining('Bad state'), findsNothing);
    },
  );

  test('validateStartupConfig rejects blank URL, invalid URL, and blank API key', () {
    expect(
      validateStartupConfig(
        baseUrl: '   ',
        apiKey: 'secret',
        strings: strings,
      ),
      strings.missingApiBaseUrl,
    );
    expect(
      validateStartupConfig(
        baseUrl: 'ftp://invalid.example/api',
        apiKey: 'secret',
        strings: strings,
      ),
      strings.invalidApiBaseUrl,
    );
    expect(
      validateStartupConfig(
        baseUrl: 'https://',
        apiKey: 'secret',
        strings: strings,
      ),
      strings.invalidApiBaseUrl,
    );
    expect(
      validateStartupConfig(
        baseUrl: 'https://ctdt.oguri-lab.io.vn/api',
        apiKey: '   ',
        strings: strings,
      ),
      strings.missingApiKey,
    );
    expect(
      validateStartupConfig(
        baseUrl: '  https://ctdt.oguri-lab.io.vn/api  ',
        apiKey: ' valid_key ',
        strings: strings,
      ),
      isNull,
    );
  });

  test('sanitizeStartupError redacts API key', () {
    expect(
      sanitizeStartupError(
        StateError('Failed with key ddut_secret_123'),
        apiKey: 'ddut_secret_123',
      ),
      'Bad state: Failed with key [REDACTED]',
    );
  });
}
