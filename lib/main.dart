import 'features/staff_dashboard/staff_dashboard_screen.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import 'features/music_queue/music_queue_screen.dart';
import 'features/music_requests/music_requests_screen.dart';

import 'package:google_fonts/google_fonts.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/registration/registration_screen.dart';
import 'features/registration/qr_success_screen.dart';
import 'features/check_in/check_in_screen.dart';
import 'features/auth/login_screen.dart';
import 'features/auth/register_screen.dart';
import 'features/profile/profile_screen.dart';
import 'features/auth/member_setup_screen.dart';
import 'features/member_dashboard/member_dashboard_screen.dart';
import 'features/member_slot_booking/member_slot_booking_screen.dart';
import 'services/supabase_service.dart';

// Supabase configuration
const String supabaseUrl = 'https://wrehxmpfieccblhpsjxr.supabase.co';
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndyZWh4bXBmaWVjY2JsaHBzanhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc3NTIxNzUsImV4cCI6MjEwMzMyODE3NX0.Ib1TfJAA8ets7hSS_2-Ikz0AcVgxFY74RPFa4sQyfes';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseAnonKey);

  runApp(const ProviderScope(child: ProFitnessApp()));
}

class ProFitnessApp extends ConsumerWidget {
  const ProFitnessApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Pro Fitness Studio',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF5722),
          surface: Color(0xFF1C1C1E),
          onSurface: Color(0xFFFFFFFF),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1C1C1E),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        cardColor: const Color(0xFF1C1C1E),
        snackBarTheme: SnackBarThemeData(
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          backgroundColor: const Color(0xFF1C1C1E),
          contentTextStyle: GoogleFonts.inter(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          elevation: 6,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
        ),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  @override
  void initState() {
    super.initState();
    _checkInitialAuth();

    Supabase.instance.client.auth.onAuthStateChange.listen((data) async {
      if (!mounted) return;
      final AuthChangeEvent event = data.event;
      if (event == AuthChangeEvent.signedIn) {
        final role = await SupabaseService().getUserRole();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            if (role == 'member') {
              context.go('/member_dashboard');
            } else if (role == 'staff') {
              context.go('/staff_dashboard');
            } else {
              context.go('/dashboard');
            }
          }
        });
      } else if (event == AuthChangeEvent.signedOut) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/login');
        });
      }
    });
  }

  Future<void> _checkInitialAuth() async {
    final session = Supabase.instance.client.auth.currentSession;
    if (session != null) {
      final role = await SupabaseService().getUserRole();
      if (mounted) {
        if (role == 'member') {
          context.go('/member_dashboard');
        } else if (role == 'staff') {
          context.go('/staff_dashboard');
        } else {
          context.go('/dashboard');
        }
      }
    } else {
      if (mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go('/login');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFF0A0A0A),
      body: Center(child: CircularProgressIndicator(color: Color(0xFFFF5722))),
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/music_queue',
      builder: (context, state) => const MusicQueueScreen(),
    ),
    GoRoute(
      path: '/music_requests',
      builder: (context, state) {
        final gymId = state.extra as String?;
        if (gymId == null) {
          return const Scaffold(body: Center(child: Text('Error: No gym ID')));
        }
        return MusicRequestsScreen(gymId: gymId);
      },
    ),
    GoRoute(
      path: '/slots',
      builder: (context, state) => const MemberSlotBookingScreen(),
    ),
    GoRoute(path: '/', builder: (context, state) => const AuthWrapper()),
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/member_setup',
      builder: (context, state) => const MemberSetupScreen(),
    ),
    GoRoute(
      path: '/member_dashboard',
      builder: (context, state) => const MemberDashboardScreen(),
    ),
    GoRoute(
      path: '/staff_dashboard',
      builder: (context, state) => const StaffDashboardScreen(),
    ),
    GoRoute(
      path: '/dashboard',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/register',
      builder: (context, state) =>
          const RegisterScreen(), // This is auth register
    ),
    GoRoute(
      path: '/member_register', // Renamed this so it doesn't conflict with auth /register
      builder: (context, state) => const RegistrationScreen(),
    ),
    GoRoute(
      path: '/qr_success',
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        return QrSuccessScreen(memberData: data);
      },
    ),
    GoRoute(
      path: '/check_in',
      builder: (context, state) => const CheckInScreen(),
    ),
    GoRoute(
      path: '/analytics',
      builder: (context, state) => const AnalyticsScreen(),
    ),
    GoRoute(
      path: '/profile',
      builder: (context, state) => const ProfileScreen(),
    ),
  ],
);
