import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/auth/staff_login_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Replace STAFF SIGN IN with SIGN IN
    content = content.replaceFirst(
      "'STAFF SIGN IN'",
      "'SIGN IN'"
    );
    
    file.writeAsStringSync(content);
  }
}
