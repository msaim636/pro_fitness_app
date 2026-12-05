import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/widgets/skeleton.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Replace baseColor and highlightColor
    content = content.replaceAll(
      'baseColor: Theme.of(context).cardColor,',
      'baseColor: Theme.of(context).brightness == Brightness.dark ? Theme.of(context).cardColor : Colors.grey.shade300,',
    );
    
    content = content.replaceAll(
      'highlightColor: const Color(0xFF2C2C2E),',
      'highlightColor: Theme.of(context).brightness == Brightness.dark ? const Color(0xFF2C2C2E) : Colors.grey.shade100,',
    );
    
    // The placeholder inner color is often set to Theme.of(context).colorScheme.onSurface
    // It's better to just use Colors.white, because Shimmer uses the shape as a mask.
    content = content.replaceAll(
      'color: Theme.of(context).colorScheme.onSurface,',
      'color: Colors.white,',
    );
    content = content.replaceAll(
      'color: Theme.of(context).colorScheme.onSurface',
      'color: Colors.white',
    );

    file.writeAsStringSync(content);
  }
}
