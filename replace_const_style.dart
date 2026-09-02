import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (final file in files) {
    var content = file.readAsStringSync();
    content = content.replaceAll('const style =', 'final style =');
    content = content.replaceAll('const style =', 'final style =');
    content = content.replaceAll('const TextStyle style =', 'final TextStyle style =');
    
    // Some are invalid_constant e.g. padding: const EdgeInsets.only(top: 10), child: Text(text, style: style) -> wait, if Text is NOT const, maybe its parent is const? 
    // Wait! Let's just fix it automatically using a script that calls dart fix if possible, or I can just fix it.
    
    file.writeAsStringSync(content);
  }
}
