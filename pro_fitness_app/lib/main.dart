import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/registration/registration_screen.dart';
import 'features/registration/qr_success_screen.dart';
import 'features/check_in/check_in_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/slots/slots_screen.dart';
import 'features/music_queue/music_queue_screen.dart';
import 'features/announcements/announcements_screen.dart';
import 'features/audit_logs/audit_logs_screen.dart';

import 'features/settings/app_settings_screen.dart';
import 'theme/theme_provider.dart';
import 'theme/app_theme.dart';

// Supabase configuration
const String supabaseUrl = 'https://wrehxmpfieccblhpsjxr.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndyZWh4bXBmaWVjY2JsaHBzanhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc3NTIxNzUsImV4cCI6MjEwMzMyODE3NX0.Ib1TfJAA8ets7hSS_2-Ikz0AcVgxFY74RPFa4sQyfes';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);
  runApp(const ProviderScope(child: ProFitnessAdminApp()));
}

class ProFitnessAdminApp extends ConsumerWidget {
  const ProFitnessAdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Pro Fitness Super Admin',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}

class AdminAuthWrapper extends StatefulWidget {
  const AdminAuthWrapper({super.key});

  @override
  State<AdminAuthWrapper> createState() => _AdminAuthWrapperState();
}

class _AdminAuthWrapperState extends State<AdminAuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkAuth();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      if (data.event == AuthChangeEvent.signedIn) {
        context.go('/dashboard');
      } else if (data.event == AuthChangeEvent.signedOut) {
        context.go('/login');
      }
    });
  }

  void _checkAuth() {
    final session = Supabase.instance.client.auth.currentSession;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (session != null) {
        context.go('/dashboard');
      } else {
        context.go('/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: CircularProgressIndicator(color: Color(0xFFFF5722)),
      ),
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const AdminAuthWrapper()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/register', builder: (context, state) => const RegisterScreen()),
    GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
    GoRoute(path: '/analytics', builder: (context, state) => const AnalyticsScreen()),
    GoRoute(path: '/member_register', builder: (context, state) => const RegistrationScreen()),
    GoRoute(
      path: '/qr_success',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        return QrSuccessScreen(memberData: data);
      },
    ),
    GoRoute(path: '/check_in', builder: (context, state) => const CheckInScreen()),
    GoRoute(path: '/slots', builder: (context, state) => const SlotsScreen()),
    GoRoute(path: '/music_queue', builder: (context, state) => const MusicQueueScreen()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const AppSettingsScreen()),
    GoRoute(path: '/announcements', builder: (context, state) => const AnnouncementsScreen()),
    GoRoute(path: '/audit_logs', builder: (context, state) => const AuditLogsScreen()),
  ],
);
