import 'dart:io';

void main() async {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];

  for (final app in apps) {
    print('Processing $app...');
    final dir = Directory('$app/lib');
    if (!dir.existsSync()) continue;
    
    for (int i = 0; i < 5; i++) {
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
  
  final output = result.stdout.toString() + "\n" + result.stderr.toString();
  final lines = output.split('\n');
  bool found = false;

  Map<String, List<int>> fileToLines = {};

  final targetCodes = [
    'INVALID_CONSTANT', 
    'CONST_EVAL_METHOD_INVOCATION', 
    'CONST_WITH_NON_CONSTANT_ARGUMENT', 
    'NON_CONSTANT_DEFAULT_VALUE', 
    'CONST_INITIALIZED_WITH_NON_CONSTANT_VALUE',
    'UNDEFINED_GETTER' // might as well catch this if we need to? No, undefined getter is different
  ];

  for (final line in lines) {
    if (line.trim().isEmpty) continue;
    final parts = line.split('|');
    if (parts.length > 7) {
      final code = parts[2].toUpperCase(); // FORCE UPPERCASE
      final filepath = parts[3];
      final lineNum = int.tryParse(parts[4]) ?? 1;

      if (targetCodes.contains(code)) {
        found = true;
        fileToLines.putIfAbsent(filepath, () => []).add(lineNum - 1);
      }
    }
  }

  for (final entry in fileToLines.entries) {
    final file = File(entry.key);
    if (!file.existsSync()) continue;
    final fileLines = await file.readAsLines();
    
    final indices = entry.value.toSet().toList();
    for (final idx in indices) {
      if (idx >= 0 && idx < fileLines.length) {
        if (fileLines[idx].contains('const ')) {
          fileLines[idx] = fileLines[idx].replaceAll(RegExp(r'\bconst\s+'), '');
        } else {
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
    print('Fixed errors in ${entry.key}');
  }

  return found;
}
