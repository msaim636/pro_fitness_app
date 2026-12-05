import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final dir = Directory('$app/lib');
    if (!dir.existsSync()) continue;
    
    final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      String content = file.readAsStringSync();
      bool modified = false;
      
      if (content.contains('.withOpacity(')) {
        content = content.replaceAllMapped(
          RegExp(r'\.withOpacity\(([^)]+)\)'), 
          (match) => '.withValues(alpha: ${match.group(1)})'
        );
        modified = true;
      }
      
      if (content.contains('activeColor:')) {
        // Only replace inside Switch widgets if possible, but safe enough if it's app settings
        if (file.path.contains('app_settings_screen')) {
           content = content.replaceAll('activeColor:', 'activeThumbColor:');
           modified = true;
        }
      }

      if (modified) {
        file.writeAsStringSync(content);
      }
    }
  }
}
