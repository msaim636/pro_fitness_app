import 'dart:io';

void main() {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];
  final badPatterns = [
    RegExp(r'^\s*const\s+const\s+Color.*$', multiLine: true),
    RegExp(r'^\s*const\s+\(Theme\.of\(context\).*$', multiLine: true),
    RegExp(r'^\s*static\s+Color\s+Theme\.of\(context\).*$', multiLine: true),
    RegExp(r'^\s*\(Theme\.of\(context\).*=\s*Color.*$', multiLine: true),
    RegExp(r'^\s*const\s+Color.*=\s*Color.*$', multiLine: true),
  ];

  for (final app in apps) {
    final libDir = Directory('$app/lib');
    if (!libDir.existsSync()) continue;
    
    final files = libDir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      String content = file.readAsStringSync();
      bool changed = false;
      
      for (final pat in badPatterns) {
        if (pat.hasMatch(content)) {
          content = content.replaceAll(pat, '');
          changed = true;
        }
      }
      
      if (changed) {
        file.writeAsStringSync(content);
        print('Cleaned garbage in ${file.path}');
      }
    }
  }
}
