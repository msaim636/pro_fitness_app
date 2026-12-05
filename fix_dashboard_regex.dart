import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      
      final pattern = RegExp(r"Text\(\s*'TODAY\\'S OVERVIEW',\s*style:\s*GoogleFonts\.bebasNeue\([\s\S]*?letterSpacing:\s*1\.2,\s*\),\s*\),");
      content = content.replaceFirstMapped(pattern, (match) {
        String m = match.group(0)!;
        m = m.replaceFirst('Text(', 'Expanded(child: Text(');
        m = m.replaceFirst("'TODAY\\'S OVERVIEW',", "'TODAY\\'S OVERVIEW', maxLines: 1, overflow: TextOverflow.ellipsis,");
        m = m + ')'; // Close Expanded
        return m;
      });

      final pattern2 = RegExp(r"Text\(\s*'Weekly Check-ins',\s*style:\s*GoogleFonts\.bebasNeue\([\s\S]*?fontWeight:\s*FontWeight\.bold,\s*\),\s*\),");
      content = content.replaceFirstMapped(pattern2, (match) {
        String m = match.group(0)!;
        m = m.replaceFirst('Text(', 'Expanded(child: Text(');
        m = m.replaceFirst("'Weekly Check-ins',", "'Weekly Check-ins', maxLines: 1, overflow: TextOverflow.ellipsis,");
        m = m + ')';
        return m;
      });

      final pattern3 = RegExp(r"Text\(\s*'MEMBERSHIP STATUS',\s*style:\s*GoogleFonts\.bebasNeue\([\s\S]*?letterSpacing:\s*1\.2,\s*\),\s*\),");
      content = content.replaceFirstMapped(pattern3, (match) {
        String m = match.group(0)!;
        m = m.replaceFirst('Text(', 'Expanded(child: Text(');
        m = m.replaceFirst("'MEMBERSHIP STATUS',", "'MEMBERSHIP STATUS', maxLines: 1, overflow: TextOverflow.ellipsis,");
        m = m + ')';
        return m;
      });

      file.writeAsStringSync(content);
    }
  }
}
