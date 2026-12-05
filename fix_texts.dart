import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    // 1. Announcements Screen
    final annFile = File('$app/lib/features/announcements/announcements_screen.dart');
    if (annFile.existsSync()) {
      String content = annFile.readAsStringSync();
      
      // Fix FloatingActionButton foregroundColor
      content = content.replaceAll(
        'floatingActionButton: FloatingActionButton.extended(\n          backgroundColor: const Color(0xFFFF5722),\n          foregroundColor: Theme.of(context).colorScheme.onSurface,',
        'floatingActionButton: FloatingActionButton.extended(\n          backgroundColor: const Color(0xFFFF5722),\n          foregroundColor: Colors.white,'
      );
      
      // Fix _filterChip text color
      content = content.replaceAll(
        'color: isSelected ? Theme.of(context).colorScheme.onSurface :',
        'color: isSelected ? Colors.white :'
      );
      
      annFile.writeAsStringSync(content);
    }

    // 2. Audit Logs Screen
    final auditFile = File('$app/lib/features/audit_logs/audit_logs_screen.dart');
    if (auditFile.existsSync()) {
      String content = auditFile.readAsStringSync();
      
      // Fix _filterChip text color
      content = content.replaceAll(
        'color: isSelected ? Theme.of(context).colorScheme.onSurface :',
        'color: isSelected ? Colors.white :'
      );
      
      auditFile.writeAsStringSync(content);
    }
  }
}
