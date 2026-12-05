import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    final oldFetch = '''    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final data = await Supabase.instance.client
            .from('staff')
            .select('name, staff_code, category')
            .eq('auth_id', user.id)
            .maybeSingle();''';
            
    final newFetch = '''    final user = Supabase.instance.client.auth.currentUser;
    if (user != null && user.email != null) {
      try {
        // The email is usually staffCode@profitness.com
        final staffCodeExtracted = user.email!.split('@')[0];
        
        final data = await Supabase.instance.client
            .from('staff')
            .select('name, staff_code, category')
            .eq('staff_code', staffCodeExtracted)
            .maybeSingle();''';
            
    content = content.replaceFirst(oldFetch, newFetch);
    
    file.writeAsStringSync(content);
  }
}
