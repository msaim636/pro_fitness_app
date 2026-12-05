import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import 'features/auth/member_login_screen.dart';
import 'features/auth/member_setup_screen.dart';
import 'features/member_dashboard/member_dashboard_screen.dart';
import 'features/member_slot_booking/member_slot_booking_screen.dart';
import 'features/music_requests/music_requests_screen.dart';
import 'features/profile/profile_screen.dart';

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
  runApp(const ProviderScope(child: ProFitnessMemberApp()));
}

class ProFitnessMemberApp extends ConsumerWidget {
  const ProFitnessMemberApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Pro Fitness Studio',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      routerConfig: _router,
    );
  }
}

class MemberAuthWrapper extends StatefulWidget {
  const MemberAuthWrapper({super.key});

  @override
  State<MemberAuthWrapper> createState() => _MemberAuthWrapperState();
}

class _MemberAuthWrapperState extends State<MemberAuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkAuth();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      if (!mounted) return;
      if (data.event == AuthChangeEvent.signedIn) {
        context.go('/member_dashboard');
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
        context.go('/member_dashboard');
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
    GoRoute(path: '/', builder: (context, state) => const MemberAuthWrapper()),
    GoRoute(path: '/login', builder: (context, state) => const MemberLoginScreen()),
    GoRoute(path: '/member_setup', builder: (context, state) => const MemberSetupScreen()),
    GoRoute(path: '/member_dashboard', builder: (context, state) => const MemberDashboardScreen()),
    GoRoute(path: '/slots', builder: (context, state) => const MemberSlotBookingScreen()),
    GoRoute(
      path: '/music_requests',
      builder: (context, state) {
        final gymId = state.extra as String?;
        if (gymId == null) {
          return Scaffold(
            backgroundColor: Color(0xFF0A0A0A),
            body: Center(child: Text('Gym session not found', style: TextStyle(color: Theme.of(context).colorScheme.onSurface))),
          );
        }
        return MusicRequestsScreen(gymId: gymId);
      },
    ),
    GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
    GoRoute(path: '/settings', builder: (context, state) => const AppSettingsScreen()),
  ],
);
