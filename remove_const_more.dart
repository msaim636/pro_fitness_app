import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (final file in files) {
    var content = file.readAsStringSync();
    
    // Some widgets often declared as const but now hold GoogleFonts
    final widgets = ['TextField', 'InputDecoration', 'Row', 'Column', 'Center', 'Padding', 'Container', 'Card', 'Expanded', 'Align', 'TextSpan', 'RichText'];
    
    for (final w in widgets) {
      content = content.replaceAll('const $w(', '$w(');
    }
    
    file.writeAsStringSync(content);
  }
}
