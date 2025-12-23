import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/platform/platform_detector.dart';
import 'core/websocket/websocket_lifecycle_manager.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'injection.dart';

/// Root application widget with WebSocket lifecycle management
class SoTalkApp extends StatefulWidget {
  const SoTalkApp({super.key});

  @override
  State<SoTalkApp> createState() => _SoTalkAppState();
}

class _SoTalkAppState extends State<SoTalkApp> {
  WebSocketLifecycleManager? _wsLifecycleManager;

  @override
  void initState() {
    super.initState();
    _wsLifecycleManager = getIt<WebSocketLifecycleManager>();
  }

  @override
  void dispose() {
    _wsLifecycleManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Dark mode only
    return PlatformDetector.isIOS
        ? _buildCupertinoApp()
        : _buildMaterialApp();
  }

  /// Build CupertinoApp for iOS (dark mode)
  Widget _buildCupertinoApp() {
    return CupertinoApp.router(
      title: 'SoTalk',
      debugShowCheckedModeBanner: false,

      // Cupertino theme - dark mode only
      theme: const CupertinoThemeData(
        brightness: Brightness.dark,
        primaryColor: CupertinoColors.systemPurple,
      ),

      // Router configuration
      routerConfig: AppRouter.router,

      // Localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English
      ],

      // App builder with BLoC providers
      builder: (context, child) {
        // Wrap with Material theme for widgets that need it
        return Theme(
          data: AppTheme.darkTheme,
          child: _buildAppContent(child),
        );
      },
    );
  }

  /// Build MaterialApp for Android/Web/Desktop (dark mode)
  Widget _buildMaterialApp() {
    return MaterialApp.router(
      title: 'SoTalk',
      debugShowCheckedModeBanner: false,

      // Theme configuration - dark mode only
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,

      // Router configuration
      routerConfig: AppRouter.router,

      // Localization
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', ''), // English
      ],

      // App builder with BLoC providers
      builder: (context, child) => _buildAppContent(child),
    );
  }

  /// Build app content with BLoC providers (shared between iOS and Android)
  Widget _buildAppContent(Widget? child) {
    return MultiBlocProvider(
      providers: [
        // Auth BLoC - Global provider for authentication state
        BlocProvider<AuthBloc>(
          create: (context) =>
              getIt<AuthBloc>()..add(const CheckAuthStatusEvent()),
        ),
      ],
      child: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) async {
          // Initialize WebSocket when user is authenticated
          if (state is Authenticated) {
            // Get access token from secure storage
            final authLocalDataSource = getIt<AuthLocalDataSource>();
            final accessToken = await authLocalDataSource.getAccessToken();

            if (accessToken != null && accessToken.isNotEmpty) {
              _wsLifecycleManager?.initialize(accessToken);
            }
          } else if (state is Unauthenticated) {
            // Disconnect WebSocket when logged out
            _wsLifecycleManager?.dispose();
          }
        },
        child: child ?? const SizedBox.shrink(),
      ),
    );
  }
}
