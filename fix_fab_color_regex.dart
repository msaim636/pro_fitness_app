import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final annFile = File('$app/lib/features/announcements/announcements_screen.dart');
    if (annFile.existsSync()) {
      String content = annFile.readAsStringSync();
      
      final pattern = RegExp(r"floatingActionButton:\ FloatingActionButton\.extended\([\s\S]*?backgroundColor:\ const\ Color\(0xFFFF5722\),[\s\S]*?foregroundColor:\ Theme\.of\(context\)\.colorScheme\.onSurface,");
      content = content.replaceFirstMapped(pattern, (match) {
        return match.group(0)!.replaceAll('Theme.of(context).colorScheme.onSurface', 'Colors.white');
      });
      
      annFile.writeAsStringSync(content);
    }
  }
}
