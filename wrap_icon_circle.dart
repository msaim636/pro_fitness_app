import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    content = content.replaceAll(
      'padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),\n              decoration: BoxDecoration(\n                color: isSelected ? const Color(0xFFFF5722).withValues(alpha: 0.15) : Colors.transparent,\n                borderRadius: BorderRadius.circular(16),\n              ),',
      'padding: const EdgeInsets.all(10),\n              decoration: BoxDecoration(\n                color: isSelected ? const Color(0xFFFF5722).withValues(alpha: 0.15) : Colors.transparent,\n                shape: BoxShape.circle,\n              ),'
    );

    file.writeAsStringSync(content);
  }
}
