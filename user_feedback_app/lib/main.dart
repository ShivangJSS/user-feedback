import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/auth/auth_bloc.dart';
import 'blocs/export/export_bloc.dart';
import 'blocs/feedback/feedback_bloc.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'data/services/auth_service.dart';
import 'data/services/database_service.dart';
import 'data/services/device_info_service.dart';
import 'data/services/export_service.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/user_details_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase (requires platform config files:
  // android/app/google-services.json and/or
  // ios/Runner/GoogleService-Info.plist).
  await Firebase.initializeApp();

  // Set up the get_it service locator.
  await setupDependencyInjection();

  runApp(const UserFeedbackApp());
}

/// Root widget of the User Feedback Application.
///
/// Wires up application-wide BLoCs (Auth, Feedback draft, Export) using
/// dependencies resolved from the get_it service locator, then decides
/// the initial route based on the current authentication state.
class UserFeedbackApp extends StatelessWidget {
  const UserFeedbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (_) => AuthBloc(getIt<AuthService>())
            ..add(const AuthCheckRequested()),
        ),
        BlocProvider<FeedbackBloc>(
          create: (_) => FeedbackBloc(
            getIt<DatabaseService>(),
            getIt<DeviceInfoService>(),
          ),
        ),
        BlocProvider<ExportBloc>(
          create: (_) => ExportBloc(
            getIt<DatabaseService>(),
            getIt<ExportService>(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'User Feedback App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _RootRouter(),
      ),
    );
  }
}

/// Decides whether to show the [LoginScreen] or jump straight to the
/// [UserDetailsScreen], based on the current [AuthState].
class _RootRouter extends StatelessWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthAuthenticated) {
          return const UserDetailsScreen();
        }
        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return const LoginScreen();
      },
    );
  }
}
