import 'dart:io';

void main() async {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];

  for (final app in apps) {
    final dir = Directory('$app/lib');
    if (!dir.existsSync()) continue;
    await processDirectory(dir);
  }
}

Future<void> processDirectory(Directory dir) async {
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  for (final file in files) {
    final lines = await file.readAsLines();
    bool changed = false;
    final newLines = <String>[];

    for (var line in lines) {
      if (line.contains('static Color Theme.of(context)') || 
          line.contains('static const Color Theme.of(context)') ||
          line.contains('static Color mutedColor = Theme.of(context)') ||
          line.contains('static const Color const Color')) {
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
