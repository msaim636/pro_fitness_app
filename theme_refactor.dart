import 'dart:io';
import 'dart:convert';

void main() async {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];

  for (final app in apps) {
    final dir = Directory('$app/lib');
    if (!dir.existsSync()) continue;
    await replaceColors(dir);
    await fixConstErrors(dir);
  }
}

Future<void> replaceColors(Directory dir) async {
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  for (final file in files) {
    var content = await file.readAsString();
    bool modified = false;

    final replacements = {
      r'static const Color bgColor = Color(0xFF0A0A0A);': '',
      r'static const Color cardColor = Color(0xFF1C1C1E);': '',
      r'const cardColor = Color(0xFF1C1C1E);': '',
      r'\bbgColor\b': 'Theme.of(context).scaffoldBackgroundColor',
      r'\bcardColor\b': 'Theme.of(context).cardColor',
      r'const Color\(0xFF0A0A0A\)': 'Theme.of(context).scaffoldBackgroundColor',
      r'Color\(0xFF0A0A0A\)': 'Theme.of(context).scaffoldBackgroundColor',
      r'const Color\(0xFF1C1C1E\)': 'Theme.of(context).cardColor',
      r'Color\(0xFF1C1C1E\)': 'Theme.of(context).cardColor',
      r'const Color\(0xFF8E8E93\)': 'Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey',
      r'Color\(0xFF8E8E93\)': 'Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey',
    };

    for (final entry in replacements.entries) {
      final newContent = content.replaceAll(RegExp(entry.key), entry.value);
      if (newContent != content) {
        content = newContent;
        modified = true;
      }
    }

    if (modified) {
      await file.writeAsString(content);
    }
  }
}

Future<void> fixConstErrors(Directory dir) async {
  for (int i = 0; i < 5; i++) {
    print('Running dart analyze on ${dir.path} (Pass ${i + 1})');
    final result = await Process.run('dart', ['analyze', '--format=machine', dir.path]);
    
    final lines = result.stdout.toString().split('\n');
    bool errorsFound = false;

    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      final parts = line.split('|');
      if (parts.length > 7) {
        final errorCode = parts[2];
        final filepath = parts[3];
        final lineNum = int.tryParse(parts[4]) ?? 1;
        
        if (['invalid_constant', 'const_with_non_constant_argument', 'non_constant_list_element', 'non_constant_map_value'].contains(errorCode)) {
          errorsFound = true;
          final file = File(filepath);
          if (file.existsSync()) {
            final fileLines = await file.readAsLines();
            final idx = lineNum - 1;
            if (idx >= 0 && idx < fileLines.length) {
              fileLines[idx] = fileLines[idx].replaceAll(RegExp(r'\bconst \b'), '');
              await file.writeAsString(fileLines.join('\n'));
            }
          }
        }
      }
    }

    if (!errorsFound) break;
  }
}
