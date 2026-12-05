import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Remove the menu item for Personal Information
    final menuItemPattern = RegExp(r"_buildMenuItem\(context, Icons\.person_outline, 'Personal Information', 'View and update your profile details', \(\) => _showPersonalInformationDialog\(context\)\),");
    content = content.replaceFirst(menuItemPattern, '');
    
    file.writeAsStringSync(content);
  }
}
