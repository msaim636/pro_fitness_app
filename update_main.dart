import 'dart:io';

void main() {
  final file = File('staff_app/lib/main.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Add import
    content = content.replaceFirst(
      "import 'features/auth/staff_login_screen.dart';",
      "import 'features/auth/staff_login_screen.dart';\nimport 'features/auth/staff_setup_screen.dart';"
    );
    
    // Add route
    content = content.replaceFirst(
      "GoRoute(path: '/login', builder: (context, state) => const StaffLoginScreen()),",
      "GoRoute(path: '/login', builder: (context, state) => const StaffLoginScreen()),\n    GoRoute(path: '/setup', builder: (context, state) => const StaffSetupScreen()),"
    );
    
    file.writeAsStringSync(content);
  }
}
