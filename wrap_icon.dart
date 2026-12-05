import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // Find the Builder block start
    final builderStart = content.indexOf('Builder(');
    if (builderStart == -1) continue;
    
    // First, let's make sure HitTestBehavior.opaque is added to GestureDetector
    content = content.replaceAll(
      'GestureDetector(\n        onTap: () {',
      'GestureDetector(\n        behavior: HitTestBehavior.opaque,\n        onTap: () {'
    );
    
    // Now replace the Builder block with AnimatedContainer wrapped Builder
    content = content.replaceAll(
      'Builder(\n                builder: (context) {',
      'AnimatedContainer(\n              duration: const Duration(milliseconds: 200),\n              padding: const EdgeInsets.all(8),\n              decoration: BoxDecoration(\n                color: isSelected ? const Color(0xFFFF5722).withValues(alpha: 0.15) : Colors.transparent,\n                shape: BoxShape.circle,\n              ),\n              child: Builder(\n                builder: (context) {'
    );
    
    // We also need to add a closing bracket for AnimatedContainer before const SizedBox(height: 4)
    content = content.replaceAll(
      '},\n              ),\n            const SizedBox(height: 4),',
      '},\n              ),\n            ),\n            const SizedBox(height: 4),'
    );
    // Wait, the double comma fix made it `},\n            ),`
    content = content.replaceAll(
      '},\n            ),\n          const SizedBox(height: 4),',
      '},\n            ),\n            ),\n          const SizedBox(height: 4),'
    );

    file.writeAsStringSync(content);
  }
}
