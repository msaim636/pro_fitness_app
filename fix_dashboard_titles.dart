import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      
      // Fix TODAY'S OVERVIEW
      content = content.replaceAll(
        'Text(\n                  \'TODAY\\\'S OVERVIEW\',',
        'Expanded(\n                  child: Text(\n                    \'TODAY\\\'S OVERVIEW\',\n                    maxLines: 1,\n                    overflow: TextOverflow.ellipsis,'
      );
      // It has letterSpacing: 1.2,
      //                  ),
      //                ),
      content = content.replaceAll(
        'letterSpacing: 1.2,\n                  ),\n                ),',
        'letterSpacing: 1.2,\n                  ),\n                ),\n                ),'
      );

      // Fix Weekly Check-ins
      content = content.replaceAll(
        'Text(\n                  \'Weekly Check-ins\',',
        'Expanded(\n                  child: Text(\n                    \'Weekly Check-ins\',\n                    maxLines: 1,\n                    overflow: TextOverflow.ellipsis,'
      );
      content = content.replaceAll(
        'fontWeight: FontWeight.bold,\n                  ),\n                ),',
        'fontWeight: FontWeight.bold,\n                  ),\n                ),\n                ),'
      );

      // Fix MEMBERSHIP STATUS
      content = content.replaceAll(
        'Text(\n                  \'MEMBERSHIP STATUS\',',
        'Expanded(\n                  child: Text(\n                    \'MEMBERSHIP STATUS\',\n                    maxLines: 1,\n                    overflow: TextOverflow.ellipsis,'
      );
      // It has letterSpacing: 1.2,
      content = content.replaceFirst(
        'letterSpacing: 1.2,\n                  ),\n                ),',
        'letterSpacing: 1.2,\n                  ),\n                ),\n                ),'
      );

      file.writeAsStringSync(content);
    }
  }
}
