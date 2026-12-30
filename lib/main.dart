import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'core/apiservices/token_storage_service.dart';
import 'core/network/api_client.dart';
import 'core/services/location_service.dart';
import 'core/theme/brand.dart';
import 'core/widgets/ui_kit.dart';
import 'features/auth/data/repositories/session_repository.dart';
import 'features/auth/presentation/cubits/session_cubit.dart';
import 'features/auth/presentation/views/sign_in_screen.dart';
import 'features/driver/data/repositories/driver_repository.dart';
import 'features/driver/data/repositories/location_reporter.dart';
import 'features/driver/presentation/cubits/assignments_cubit.dart';
import 'features/driver/presentation/cubits/duty_cubit.dart';
import 'features/driver/presentation/cubits/earnings_cubit.dart';
import 'features/driver/presentation/views/driver_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  _installErrorHandlers();

  final tokens = TokenStorageService(const FlutterSecureStorage());
  final api = ApiClient(tokens);
  final drivers = DriverRepository(api);

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => SessionRepository(api, tokens)),
        RepositoryProvider.value(value: drivers),
        RepositoryProvider(
          create: (_) => LocationReporter(LocationService(), drivers),
        ),
      ],
      child: BlocProvider(
        create: (context) => SessionCubit(context.read<SessionRepository>()),
        child: const DeliveryApp(),
      ),
    ),
  );
}

/// Last line of defence for errors nothing else caught.
void _installErrorHandlers() {
  PlatformDispatcher.instance.onError = (error, stack) {
    debugPrint('Unhandled: $error\n$stack');
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Material(
      child: Center(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Text('حصل خطأ في عرض الشاشة'),
        ),
      ),
    );
  }
}

class DeliveryApp extends StatelessWidget {
  const DeliveryApp({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<SessionCubit, SessionState>(
    buildWhen: (a, b) => a.status != b.status,
    builder: (context, state) => switch (state.status) {
      SessionStatus.checking => _app('checking', const _Splash()),
      SessionStatus.signedOut => _app('out', const SignInScreen()),
      // Rider cubits sit above the navigator and die on sign-out.
      SessionStatus.signedIn => MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => DutyCubit(
              context.read<DriverRepository>(),
              context.read<LocationReporter>(),
            ),
          ),
          BlocProvider(
            create: (context) => AssignmentsCubit(
              context.read<DriverRepository>(),
              context.read<LocationReporter>(),
            ),
          ),
          BlocProvider(
            create: (context) =>
                EarningsCubit(context.read<DriverRepository>())..load(),
          ),
        ],
        child: _app('in', const DriverShell()),
      ),
    },
  );

  Widget _app(String key, Widget home) => MaterialApp(
    key: ValueKey(key),
    title: 'سمارت كير توصيل',
    debugShowCheckedModeBanner: false,
    theme: Brand.theme,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    home: home,
  );
}

class _Splash extends StatelessWidget {
  const _Splash();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: FadeSlideIn(
        child: Icon(Icons.local_pharmacy_rounded, size: 72, color: Brand.blue),
      ),
    ),
  );
}
