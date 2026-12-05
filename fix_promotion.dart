import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    final oldCategory = """
    // Determine category based on role
    String category = 'Trainer';
    if (_staffData != null) {
      if (_staffData['category'] != null) {
        category = _staffData['category'];
      } else if (_staffData['role'] != null) {
        final role = _staffData['role'].toString().toLowerCase();
        if (role == 'coach') category = 'Trainer';
        else if (role == 'staff') category = 'Management Staff';
        else if (role == 'admin') category = 'Admin';
      }
    }
""";
    final newCategory = """
    // Determine category based on role
    String category = 'Trainer';
    final data = _staffData;
    if (data != null) {
      if (data['category'] != null) {
        category = data['category'];
      } else if (data['role'] != null) {
        final role = data['role'].toString().toLowerCase();
        if (role == 'coach') category = 'Trainer';
        else if (role == 'staff') category = 'Management Staff';
        else if (role == 'admin') category = 'Admin';
      }
    }
""";
    content = content.replaceFirst(oldCategory, newCategory);
    
    file.writeAsStringSync(content);
  }
}
