import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      
      content = content.replaceAll('),)\n                Text(', '),\n                ),\n                Text(');
      content = content.replaceAll('),)\n                _buildOverviewRing(', '),\n                ),\n                _buildOverviewRing(');
      content = content.replaceAll('),)\n                  child: Row(', '),\n                ),\n                  child: Row(');
      
      file.writeAsStringSync(content);
    }
  }
}
