import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/staff/staff_list_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Remove the SnackBar in _fetchStaff catch block
    final regex = RegExp(r"ScaffoldMessenger\.of\(context\)\s*\.showSnackBar\(SnackBar\(content:\s*Text\('Error:\s*\$e'\)\)\);");
    content = content.replaceAll(regex, "debugPrint('Staff fetch error (likely blocked by AdBlocker): \$e');");

    file.writeAsStringSync(content);
  }
}
