import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // 1. Update the select query to include id
    content = content.replaceFirst(
      ".select('name, staff_code, role')",
      ".select('id, name, staff_code, role')"
    );
    
    // 2. Pre-fill the controller using staffData
    final oldController = "final fullNameController = TextEditingController(text: user?.userMetadata?['full_name'] ?? '');";
    final newController = "final fullNameController = TextEditingController(text: _staffData?['name'] ?? user?.userMetadata?['full_name'] ?? '');";
    content = content.replaceFirst(oldController, newController);
    
    // 3. Update the save logic
    final oldSave = '''                      try {
                        await Supabase.instance.client.auth.updateUser(
                          UserAttributes(data: {'full_name': fullNameController.text.trim()}),
                        );
                        if (context.mounted) {
                          Navigator.pop(ctx);
                          setState(() {}); // refresh UI
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
                        }''';
                        
    final newSave = '''                      try {
                        final newName = fullNameController.text.trim();
                        // 1. Update auth user metadata
                        await Supabase.instance.client.auth.updateUser(
                          UserAttributes(data: {'full_name': newName}),
                        );
                        // 2. Update staff table
                        if (_staffData != null && _staffData!['id'] != null) {
                          await Supabase.instance.client
                              .from('staff')
                              .update({'name': newName})
                              .eq('id', _staffData!['id']);
                        }
                        
                        if (context.mounted) {
                          Navigator.pop(ctx);
                          // 3. Optimistic update for real-time change
                          if (_staffData != null) {
                            setState(() {
                              _staffData!['name'] = newName;
                            });
                          } else {
                            setState(() {}); // refresh Auth metadata fallback
                          }
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Profile updated successfully!')));
                        }''';
    content = content.replaceFirst(oldSave, newSave);
    
    file.writeAsStringSync(content);
  }
}
