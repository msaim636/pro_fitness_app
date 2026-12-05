import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/staff_login_screen.dart';
import 'features/auth/staff_setup_screen.dart';
import 'features/staff_dashboard/staff_dashboard_screen.dart';
import 'features/check_in/check_in_screen.dart';
import 'features/music_queue/music_queue_screen.dart';
import 'features/slots/slots_screen.dart';

import 'features/profile/profile_screen.dart'; // Need this for /profile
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
  runApp(const ProviderScope(child: ProFitnessStaffApp()));
}

class ProFitnessStaffApp extends ConsumerWidget {
  const ProFitnessStaffApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Pro Fitness Staff & Trainers',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}

class StaffAuthWrapper extends StatefulWidget {
  const StaffAuthWrapper({super.key});

  @override
  State<StaffAuthWrapper> createState() => _StaffAuthWrapperState();
}

class _StaffAuthWrapperState extends State<StaffAuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkAuth();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      if (data.event == AuthChangeEvent.signedIn) {
        context.go('/staff_dashboard');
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
        context.go('/staff_dashboard');
      } else {
        context.go('/login');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      body: Center(
        child: CircularProgressIndicator(color: Color(0xFFFF5722)),
      ),
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const StaffAuthWrapper()),
    GoRoute(path: '/login', builder: (context, state) => const StaffLoginScreen()),
    GoRoute(path: '/setup', builder: (context, state) => const StaffSetupScreen()),
    GoRoute(path: '/staff_dashboard', builder: (context, state) => const StaffDashboardScreen()),
    GoRoute(path: '/check_in', builder: (context, state) => const CheckInScreen()),
    GoRoute(path: '/music_queue', builder: (context, state) => const MusicQueueScreen()),
    GoRoute(path: '/slots', builder: (context, state) => const SlotsScreen()),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const AppSettingsScreen()),
  ],
);
