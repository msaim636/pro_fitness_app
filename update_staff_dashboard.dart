import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/staff_dashboard/staff_dashboard_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Add import
    content = content.replaceFirst(
      "import '../music_queue/music_queue_screen.dart';",
      "import '../music_queue/music_queue_screen.dart';\nimport '../profile/profile_screen.dart';"
    );
    
    // Replace _buildSettings() with ProfileScreen(showBackButton: false)
    content = content.replaceFirst(
      '_buildSettings(),',
      'const ProfileScreen(showBackButton: false),'
    );
    
    // We can leave the _buildSettings method there, it just won't be called, or we can remove it. Let's just leave it for now to avoid regex headaches.
    
    file.writeAsStringSync(content);
  }
}
