import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Replace the select query
    final oldSelect = ".select('name, staff_code, category')";
    final newSelect = ".select('name, staff_code, role')";
    content = content.replaceFirst(oldSelect, newSelect);
    
    // Replace the fallback for category
    final oldCategory = "final category = _staffData?['category'] ?? 'Trainer';";
    final newCategory = """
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
    content = content.replaceFirst(oldCategory, newCategory);
    
    // Also remove the empty catch block so we can see the error in console if it fails
    final oldCatch = '''        } catch (e) {
          if (mounted) setState(() => _isLoading = false);
        }''';
    final newCatch = '''        } catch (e) {
          print('Error fetching staff data: \$e');
          if (mounted) setState(() => _isLoading = false);
        }''';
    content = content.replaceFirst(oldCatch, newCatch);
    
    file.writeAsStringSync(content);
  }
}
