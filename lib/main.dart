import 'package:flutter/material.dart';
import 'package:dut_curriculum_app/l10n/app_localizations.dart';

import 'app.dart';
import 'common/widgets/startup_error_app.dart';
import 'core/di/getit_utils.dart';
import 'core/network/api_config.dart';
import 'features/auth/presentation/session/session_cubit.dart';

String? validateStartupConfig({
  required String baseUrl,
  required String apiKey,
  required AppLocalizations strings,
}) {
  final trimmedUrl = baseUrl.trim();
  if (trimmedUrl.isEmpty) {
    return strings.missingApiBaseUrl;
  }
  final uri = Uri.tryParse(trimmedUrl);
  final validScheme =
      uri != null && (uri.scheme == 'http' || uri.scheme == 'https');
  if (!validScheme || uri.host.isEmpty) {
    return strings.invalidApiBaseUrl;
  }
  if (apiKey.trim().isEmpty) {
    return strings.missingApiKey;
  }
  return null;
}

String sanitizeStartupError(Object error, {required String apiKey}) {
  var text = error.toString().trim();
  final trimmedKey = apiKey.trim();
  if (trimmedKey.isNotEmpty) {
    text = text.replaceAll(trimmedKey, '[REDACTED]');
  }
  return text;
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final strings = lookupAppLocalizations(const Locale('vi'));
  // Throwing here, before any runApp, leaves the device frozen on the native
  // launch screen with the reason visible only in logcat.
  final configError = validateStartupConfig(
    baseUrl: ApiConfig.baseUrl,
    apiKey: ApiConfig.apiKey,
    strings: strings,
  );
  if (configError != null) {
    runApp(StartupErrorApp(message: configError));
    return;
  }
  try {
    await configureDependencies();
    runApp(App(session: getIt<SessionCubit>()));
  } catch (error, stackTrace) {
    final safeError = sanitizeStartupError(error, apiKey: ApiConfig.apiKey);
    final safeStack = sanitizeStartupError(
      stackTrace,
      apiKey: ApiConfig.apiKey,
    );
    debugPrint('Startup initialization failed: $safeError\n$safeStack');
    runApp(
      StartupErrorApp(
        message: safeError.isEmpty
            ? strings.startupError
            : strings.startupErrorWithReason(safeError),
      ),
    );
  }
}
