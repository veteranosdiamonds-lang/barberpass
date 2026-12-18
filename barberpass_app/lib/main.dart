import 'package:barberpass_app/app.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

export 'package:barberpass_app/app.dart';

Future<void> main() async {
  const sentryDsn = String.fromEnvironment(
    'SENTRY_DSN',
    defaultValue: 'https://90e690b8d0874b34d4896ebf97b2bece@o4512623523463168.ingest.us.sentry.io/4512623533686784',
  );

  await SentryFlutter.init(
    (options) {
      options.dsn = sentryDsn;
      // Keep personal data and session replay disabled by default.
      options.tracesSampleRate = 0.1;
    },
    appRunner: launchBarberPass,
  );
}
