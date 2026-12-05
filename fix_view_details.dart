import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Replace the foregroundColor for the View Details button
    content = content.replaceAll(
      'foregroundColor: Theme.of(context).colorScheme.onSurface,',
      'foregroundColor: Colors.white,'
    );
    
    file.writeAsStringSync(content);
  }
}
