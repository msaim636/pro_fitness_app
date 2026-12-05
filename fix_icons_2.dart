import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    // 1. members_screen.dart
    final memFile = File('$app/lib/features/members/members_screen.dart');
    if (memFile.existsSync()) {
      String content = memFile.readAsStringSync();
      
      final pattern = RegExp(r"(\? Icons\.tune\s*:\ Icons\.filter_list,\s*)color:\ Theme\.of\(context\)\.colorScheme\.onSurface,(\s*size:\ 20,)");
      content = content.replaceFirstMapped(pattern, (match) {
        return "${match.group(1)}color: Colors.white,${match.group(2)}";
      });
      
      memFile.writeAsStringSync(content);
    }
  }
}
