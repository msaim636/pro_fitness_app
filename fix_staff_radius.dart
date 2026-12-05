import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final staffFile = File('$app/lib/features/staff/staff_list_screen.dart');
    if (staffFile.existsSync()) {
      String content = staffFile.readAsStringSync();
      content = content.replaceAll(
        'borderRadius: BorderRadius.circular(20),',
        'borderRadius: BorderRadius.circular(10),'
      );
      staffFile.writeAsStringSync(content);
    }
  }
}
