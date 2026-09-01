import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (final file in files) {
    var content = file.readAsStringSync();
    content = content.replaceAll('const Text(', 'Text(');
    content = content.replaceAll('const Padding(', 'Padding('); // in case
    file.writeAsStringSync(content);
  }
}
