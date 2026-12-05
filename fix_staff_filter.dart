import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final staffFile = File('$app/lib/features/staff/staff_list_screen.dart');
    if (staffFile.existsSync()) {
      String content = staffFile.readAsStringSync();
      
      // Update background color
      content = content.replaceAll(
        'color: isSelected\n                ? const Color(0xFFFF5722).withValues(alpha: 0.18)\n                : Theme.of(context).cardColor,',
        'color: isSelected\n                ? const Color(0xFFFF5722)\n                : Theme.of(context).cardColor,'
      );
      
      // Update text color
      content = content.replaceAll(
        'color: isSelected ? const Color(0xFFFF5722) : (Theme.of(context).textTheme.bodySmall?.color ?? \nColors.grey),',
        'color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),'
      );
      // Wait, the newline \n is just how PowerShell printed it. In the actual file it might be different. Let's use Regex.
      
      final patternBg = RegExp(r"color:\s*isSelected\s*\?\s*const\s*Color\(0xFFFF5722\)\.withValues\(alpha:\s*0\.18\)\s*:\s*Theme\.of\(context\)\.cardColor,");
      content = content.replaceFirstMapped(patternBg, (match) {
        return "color: isSelected ? const Color(0xFFFF5722) : Theme.of(context).cardColor,";
      });
      
      final patternText = RegExp(r"color:\s*isSelected\s*\?\s*const\s*Color\(0xFFFF5722\)\s*:\s*\(Theme\.of\(context\)\.textTheme\.bodySmall\?\.color\s*\?\?\s*Colors\.grey\),");
      content = content.replaceFirstMapped(patternText, (match) {
        return "color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),";
      });
      
      // I also notice in the user's picture 1, the border radius is fully rounded (pill shape).
      // In picture 2 (audit logs), the border radius is slightly rounded (10 or 12).
      // If the user wants the DESIGN to be like picture 2, maybe they mean the border radius too?
      // "picture one mein jo ha uska design b picture 2 jesa rakho"
      // Let's also update the borderRadius and padding to match picture 2 exactly.
      
      final patternBorder = RegExp(r"borderRadius:\s*BorderRadius\.circular\(20\),");
      content = content.replaceFirstMapped(patternBorder, (match) {
        return "borderRadius: BorderRadius.circular(10),";
      });

      final patternPadding = RegExp(r"padding:\s*const\s*EdgeInsets\.symmetric\(horizontal:\s*12,\s*vertical:\s*6\),");
      content = content.replaceFirstMapped(patternPadding, (match) {
        // Audit logs has padding: EdgeInsets.symmetric(vertical: 8) and Expanded child.
        // But staff list uses Row without Expanded, so we need horizontal padding.
        // Let's use horizontal 16, vertical 8 for a nice look that matches audit logs height.
        return "padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),";
      });

      staffFile.writeAsStringSync(content);
    }
  }
}
