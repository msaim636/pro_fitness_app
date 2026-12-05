import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Find the save logic for full name
    final oldSavePattern = RegExp(r"try \{\s*await Supabase\.instance\.client\.auth\.updateUser\(\s*UserAttributes\(data: \{'full_name': fullNameController\.text\.trim\(\)\}\),\s*\);\s*if \(context\.mounted\) \{\s*Navigator\.pop\(ctx\);\s*setState\(\(\) \{\}\);\s*// refresh UI\s*ScaffoldMessenger\.of\(context\)\.showSnackBar\(const SnackBar\(content: Text\('Profile updated successfully!'\)\)\);\s*\}");
    
    final newSave = '''try {
                        final newName = fullNameController.text.trim();
                        await Supabase.instance.client.auth.updateUser(
                          UserAttributes(data: {'full_name': newName}),
                        );
                        if (_staffData != null && _staffData!['id'] != null) {
                          await Supabase.instance.client
                              .from('staff')
                              .update({'name': newName})
                              .eq('id', _staffData!['id']);
                        }
                        if (context.mounted) {
                          Navigator.pop(ctx);
                          if (_staffData != null) {
                            setState(() { _staffData!['name'] = newName; });
                          } else {
                            setState(() {}); 
                          }
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
                        }''';
                        
    content = content.replaceFirst(oldSavePattern, newSave);
    
    
    // For password, let's log the user out after a password change for safety
    final oldPassPattern = RegExp(r"try \{\s*await Supabase\.instance\.client\.auth\.updateUser\(\s*UserAttributes\(password: passwordController\.text\),\s*\);\s*if \(context\.mounted\) \{\s*Navigator\.pop\(ctx\);\s*ScaffoldMessenger\.of\(context\)\.showSnackBar\(const SnackBar\(content: Text\('Password changed successfully!'\)\)\);\s*\}");
    
    final newPass = '''try {
                        await Supabase.instance.client.auth.updateUser(
                          UserAttributes(password: passwordController.text),
                        );
                        if (context.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Password changed successfully! Please login again.')));
                          _logout(context);
                        }''';
                        
    content = content.replaceFirst(oldPassPattern, newPass);
    
    file.writeAsStringSync(content);
  }
}
