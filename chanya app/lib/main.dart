import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth/auth_recovery.dart';
import 'screens/reset_password_screen.dart';
import 'services/officer_alert_notification_service.dart';
import 'supabase_config.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await OfficerAlertNotificationService.instance.initialize();

  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
    authOptions: const FlutterAuthClientOptions(
      authFlowType: AuthFlowType.pkce,
      detectSessionInUri: true,
    ),
  );

  runApp(const WildGuardApp());
}

class WildGuardApp extends StatefulWidget {
  const WildGuardApp({super.key});

  @override
  State<WildGuardApp> createState() => _WildGuardAppState();
}

class _WildGuardAppState extends State<WildGuardApp> {
  StreamSubscription<AuthState>? _authSub;

  @override
  void initState() {
    super.initState();
    _authSub = Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (data.event != AuthChangeEvent.passwordRecovery) return;
      AuthRecovery.pendingRecovery = true;
      if (!AuthRecovery.splashResolved) return;

      final nav = rootNavigatorKey.currentState;
      if (nav == null) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        nav.push(
          MaterialPageRoute<void>(
            fullscreenDialog: true,
            builder: (_) => const ResetPasswordScreen(),
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Wild Guard',
      debugShowCheckedModeBanner: false,
      navigatorKey: rootNavigatorKey,
      theme: AppTheme.lightTheme,
      home: const SplashScreen(),
    );
  }
}
