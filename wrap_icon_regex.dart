import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Replace behavior
    content = content.replaceAll(
      'GestureDetector(\n        onTap: () {',
      'GestureDetector(\n        behavior: HitTestBehavior.opaque,\n        onTap: () {'
    );
    
    // Wrap Builder(...)
    final builderRegex = RegExp(r"Builder\(\s*builder:\s*\(context\)\s*\{[\s\S]*?return\s*Icon\([\s\S]*?\}\s*,\s*\),");
    content = content.replaceFirstMapped(builderRegex, (match) {
      return """AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFFFF5722).withValues(alpha: 0.15) : Colors.transparent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: ${match.group(0)}
            ),""";
    });

    file.writeAsStringSync(content);
  }
}
