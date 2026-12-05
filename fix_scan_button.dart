import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Replace the icon color in _scanButton
    content = content.replaceAll(
      'Icon(Icons.qr_code_scanner, color: Theme.of(context).colorScheme.onSurface, size: 28)',
      'Icon(Icons.qr_code_scanner, color: Colors.white, size: 28)'
    );
    
    file.writeAsStringSync(content);
  }
}
