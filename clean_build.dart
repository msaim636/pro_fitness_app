import 'dart:io';

void main() async {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];

  for (final app in apps) {
    final dir = Directory('$app/lib');
    if (!dir.existsSync()) continue;
    
    final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
    for (final file in files) {
      final lines = await file.readAsLines();
      bool changed = false;
      final newLines = <String>[];

      for (var line in lines) {
        final t = line.trim();
        if (t.startsWith('const Color(0xFFFF5722) =') ||
            t.startsWith('Theme.of(context).cardColor =') ||
            t.startsWith('(Theme.of(context).textTheme.bodySmall?.color') ||
            t.startsWith('Theme.of(context).scaffoldBackgroundColor =')) {
          changed = true;
          continue;
        }
        newLines.add(line);
      }

      if (changed) {
        await file.writeAsString(newLines.join('\n'));
      }
    }
  }
}
