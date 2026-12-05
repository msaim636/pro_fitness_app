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
    if (file.path.contains('profile_screen.dart')) continue;

    var content = await file.readAsString();
    bool changed = false;

    final newContent = content.replaceAll('Colors.white', 'Theme.of(context).colorScheme.onSurface');
    if (newContent != content) {
      content = newContent;
      changed = true;
    }

    if (changed) {
      await file.writeAsString(content);
    }
  }
}
