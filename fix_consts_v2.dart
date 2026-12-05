import 'dart:io';

void main() async {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];

  for (final app in apps) {
    print('Processing $app...');
    final dir = Directory('$app/lib');
    if (!dir.existsSync()) continue;
    
    for (int i = 0; i < 15; i++) { // Run multiple passes
      final hasErrors = await fixConstErrors(dir.path);
      if (!hasErrors) {
        print('No more const errors in $app!');
        break;
      }
    }
  }
}

Future<bool> fixConstErrors(String path) async {
  print('Running dart analyze...');
  final result = await Process.run('dart', ['analyze', '--format=machine', path]);
  final lines = result.stdout.toString().split('\n');
  bool found = false;

  Map<String, List<int>> fileToLines = {};

  for (final line in lines) {
    if (line.trim().isEmpty) continue;
    final parts = line.split('|');
    if (parts.length > 7) {
      final code = parts[2];
      final filepath = parts[3];
      final lineNum = int.tryParse(parts[4]) ?? 1;

      if (['invalid_constant', 'const_eval_method_invocation', 'const_with_non_constant_argument', 'non_constant_default_value', 'const_initialized_with_non_constant_value'].contains(code)) {
        found = true;
        fileToLines.putIfAbsent(filepath, () => []).add(lineNum - 1);
      }
    }
  }

  for (final entry in fileToLines.entries) {
    final file = File(entry.key);
    if (!file.existsSync()) continue;
    final fileLines = await file.readAsLines();
    
    // Sort line numbers descending so we can modify without messing up indices (though we modify in-place)
    final indices = entry.value.toSet().toList();
    for (final idx in indices) {
      if (idx >= 0 && idx < fileLines.length) {
        // Find ALL 'const ' and remove them on this line, because we know this line has an invalid const.
        if (fileLines[idx].contains('const ')) {
          fileLines[idx] = fileLines[idx].replaceAll(RegExp(r'\bconst\s+'), '');
        } else {
          // Check previous lines if 'const ' is not here
          for (int j = idx - 1; j >= 0 && j >= idx - 30; j--) {
            if (fileLines[j].contains('const ')) {
              fileLines[j] = fileLines[j].replaceAll(RegExp(r'\bconst\s+'), '');
              break;
            }
          }
        }
      }
    }
    await file.writeAsString(fileLines.join('\n'));
  }

  return found;
}
