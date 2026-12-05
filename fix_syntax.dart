import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    // 1. Announcements Screen
    final annFile = File('$app/lib/features/announcements/announcements_screen.dart');
    if (annFile.existsSync()) {
      String content = annFile.readAsStringSync();
      content = content.replaceAll(
        '          ],\n        ),\n    );\n  }\n}',
        '          ],\n        ),\n      ),\n    );\n  }\n}'
      );
      annFile.writeAsStringSync(content);
    }
    
    // 2. Audit Logs Screen
    final auditFile = File('$app/lib/features/audit_logs/audit_logs_screen.dart');
    if (auditFile.existsSync()) {
      String content = auditFile.readAsStringSync();
      content = content.replaceAll(
        '          ],\n        ),\n    );\n  }\n}',
        '          ],\n        ),\n      ),\n    );\n  }\n}'
      );
      auditFile.writeAsStringSync(content);
    }
  }
}
