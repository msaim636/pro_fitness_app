import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    // 1. Update GlowingRingPainter class
    content = content.replaceAll(
      'class GlowingRingPainter extends CustomPainter {',
      'class GlowingRingPainter extends CustomPainter {\n  final Color bgColor;'
    );
    content = content.replaceAll(
      'GlowingRingPainter({required this.progress, required this.color});',
      'GlowingRingPainter({required this.progress, required this.color, required this.bgColor});'
    );
    content = content.replaceAll(
      '..color = Colors.white.withValues(alpha: 0.05)',
      '..color = bgColor'
    );
    content = content.replaceAll(
      'oldDelegate.color != color;',
      'oldDelegate.color != color || oldDelegate.bgColor != bgColor;'
    );
    
    // 2. Update the invocation in _buildOverviewRing
    content = content.replaceAll(
      'painter: GlowingRingPainter(progress: animValue, color: color),',
      'painter: GlowingRingPainter(progress: animValue, color: color, bgColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1)),'
    );

    file.writeAsStringSync(content);
  }
}
