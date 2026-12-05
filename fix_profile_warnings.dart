import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/profile/profile_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      // Remove unused _isLoading
      content = content.replaceAll('  bool _isLoading = false;\n\n', '');
      // Fix withOpacity
      content = content.replaceAll('.withOpacity(', '.withValues(alpha: ');
      file.writeAsStringSync(content);
    }
  }
}
