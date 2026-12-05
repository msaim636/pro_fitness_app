import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    // 1. members_screen.dart
    final memFile = File('$app/lib/features/members/members_screen.dart');
    if (memFile.existsSync()) {
      String content = memFile.readAsStringSync();
      content = content.replaceAll(
        'child: Icon(Icons.person_add, color: Theme.of(context).colorScheme.onSurface),',
        'child: Icon(Icons.person_add, color: Colors.white),'
      );
      content = content.replaceAll(
        'color: Theme.of(context).colorScheme.onSurface,\n                          size: 20,',
        'color: Colors.white,\n                          size: 20,'
      );
      memFile.writeAsStringSync(content);
    }
    
    // 2. staff_list_screen.dart
    final staffFile = File('$app/lib/features/staff/staff_list_screen.dart');
    if (staffFile.existsSync()) {
      String content = staffFile.readAsStringSync();
      content = content.replaceAll(
        'child: Icon(Icons.person_add, color: Theme.of(context).colorScheme.onSurface),',
        'child: Icon(Icons.person_add, color: Colors.white),'
      );
      staffFile.writeAsStringSync(content);
    }
  }
}
