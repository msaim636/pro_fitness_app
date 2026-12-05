import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/widgets/skeleton.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Replace baseColor and highlightColor regardless of what they currently are
    content = content.replaceAllMapped(
      RegExp(r'baseColor:\s*[^,]+,'),
      (match) => 'baseColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF1C1C1E) : Colors.grey.shade300,'
    );
    
    content = content.replaceAllMapped(
      RegExp(r'highlightColor:\s*[^,]+,'),
      (match) => 'highlightColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2C2C2E) : Colors.grey.shade100,'
    );

    file.writeAsStringSync(content);
  }
}
