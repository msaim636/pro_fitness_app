import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    // 1. Audit Logs Screen
    final auditFile = File('$app/lib/features/audit_logs/audit_logs_screen.dart');
    if (auditFile.existsSync()) {
      String content = auditFile.readAsStringSync();
      // Change Row to SingleChildScrollView > Row
      content = content.replaceAll(
        'child: Row(\n                children: [',
        'child: SingleChildScrollView(\n                scrollDirection: Axis.horizontal,\n                physics: const BouncingScrollPhysics(),\n                child: Row(\n                  children: ['
      );
      // Remove Expanded from _filterChip
      content = content.replaceAll(
        'return Expanded(\n      child: GestureDetector(',
        'return GestureDetector('
      );
      // Fix parenthesis of Expanded
      content = content.replaceAll(
        '),\n      ),\n    );\n  }\n',
        '),\n    );\n  }\n'
      );
      auditFile.writeAsStringSync(content);
    }
    
    // 2. Announcements Screen
    final annFile = File('$app/lib/features/announcements/announcements_screen.dart');
    if (annFile.existsSync()) {
      String content = annFile.readAsStringSync();
      content = content.replaceAll(
        'child: Row(\n                children: [',
        'child: SingleChildScrollView(\n                scrollDirection: Axis.horizontal,\n                physics: const BouncingScrollPhysics(),\n                child: Row(\n                  children: ['
      );
      content = content.replaceAll(
        'return Expanded(\n      child: GestureDetector(',
        'return GestureDetector('
      );
      content = content.replaceAll(
        '),\n      ),\n    );\n  }\n',
        '),\n    );\n  }\n'
      );
      annFile.writeAsStringSync(content);
    }
    
    // 3. Staff List Screen
    final staffFile = File('$app/lib/features/staff/staff_list_screen.dart');
    if (staffFile.existsSync()) {
      String content = staffFile.readAsStringSync();
      content = content.replaceAll(
        'child: Row(\n                  children: [',
        'child: SingleChildScrollView(\n                  scrollDirection: Axis.horizontal,\n                  physics: const BouncingScrollPhysics(),\n                  child: Row(\n                    children: ['
      );
      // Staff filter chips don't have Expanded, they are directly GestureDetector
      staffFile.writeAsStringSync(content);
    }
  }
}
