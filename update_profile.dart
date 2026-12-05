import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Add showBackButton parameter
    content = content.replaceFirst(
      'const ProfileScreen({super.key});',
      'final bool showBackButton;\n  const ProfileScreen({super.key, this.showBackButton = true});'
    );
    
    // Hide leading if showBackButton is false
    content = content.replaceFirst(
      'leading: Padding(',
      'leading: !widget.showBackButton ? null : Padding('
    );
    
    // Set automaticallyImplyLeading to false just in case
    content = content.replaceFirst(
      'elevation: 0,\n        leading:',
      'elevation: 0,\n        automaticallyImplyLeading: false,\n        leading:'
    );
    
    file.writeAsStringSync(content);
  }
}
