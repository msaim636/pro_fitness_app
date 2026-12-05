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

    // Sometimes `const` is not on the same line. A better way: just search for `const ` up to 2 lines before.
    // But let's start simple.
    for (int i = 0; i < lines.length; i++) {
      if (lines[i].contains('Theme.of(context)')) {
        // Remove `const ` from the current line
        if (lines[i].contains('const ')) {
          lines[i] = lines[i].replaceAll(RegExp(r'\bconst \b'), '');
          changed = true;
        }
        // Remove `const ` from previous line if it ends with `(` or similar and has const
        if (i > 0 && lines[i - 1].contains('const ')) {
           lines[i - 1] = lines[i - 1].replaceAll(RegExp(r'\bconst \b'), '');
           changed = true;
        }
        // and 2 lines before
        if (i > 1 && lines[i - 2].contains('const ')) {
           lines[i - 2] = lines[i - 2].replaceAll(RegExp(r'\bconst \b'), '');
           changed = true;
        }
      }
    }

    if (changed) {
      await file.writeAsString(lines.join('\n'));
    }
  }
}
