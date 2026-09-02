import 'dart:io';

void main() {
  final file = File('lib/features/members/members_screen.dart');
  var content = file.readAsStringSync();
  content = content.replaceAll('const Text(', 'Text(');
  file.writeAsStringSync(content);
}
