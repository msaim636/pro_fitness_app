import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final annFile = File('$app/lib/features/announcements/announcements_screen.dart');
    if (annFile.existsSync()) {
      String content = annFile.readAsStringSync();
      
      // Fix FloatingActionButton foregroundColor
      content = content.replaceFirst(
        'foregroundColor: Theme.of(context).colorScheme.onSurface,\n          icon: const Icon(Icons.add),\n          label: Text(\n            \'NEW NOTICE\',',
        'foregroundColor: Colors.white,\n          icon: const Icon(Icons.add),\n          label: Text(\n            \'NEW NOTICE\','
      );
      
      annFile.writeAsStringSync(content);
    }
  }
}
