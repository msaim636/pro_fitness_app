import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

import 'features/dashboard/dashboard_screen.dart';
import 'features/analytics/analytics_screen.dart';
import 'features/registration/registration_screen.dart';
import 'features/registration/qr_success_screen.dart';
import 'features/check_in/check_in_screen.dart';

// Supabase configuration
const String supabaseUrl = 'https://wrehxmpfieccblhpsjxr.supabase.co';
const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndyZWh4bXBmaWVjY2JsaHBzanhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc3NTIxNzUsImV4cCI6MjEwMzMyODE3NX0.Ib1TfJAA8ets7hSS_2-Ikz0AcVgxFY74RPFa4sQyfes';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase
  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseAnonKey,
  );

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
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const DashboardScreen(),
    ),
    GoRoute(
      path: '/register',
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
  ],
);
