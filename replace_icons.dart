import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  final replacement = """
            Builder(
              builder: (context) {
                String? assetPath;
                
                // Light Mode Override
                if (Theme.of(context).brightness == Brightness.light) {
                  if (index == 0) assetPath = 'assets/icons/home_light.png';
                  else if (index == 1) assetPath = 'assets/icons/members_light.png';
                  else if (index == 3) assetPath = 'assets/icons/staff_light.png';
                  
                  if (assetPath != null) {
                    return Image.asset(
                      assetPath,
                      width: 24,
                      height: 24,
                      color: color, // Tint dynamically based on selection state
                      errorBuilder: (context, error, stackTrace) => Icon(
                        isSelected ? selectedIcon : unselectedIcon,
                        color: color,
                        size: 24,
                      ),
                    );
                  }
                }

                // Dark Mode Default (or fallback)
                if (index == 0) {
                  assetPath = isSelected
                      ? 'assets/icons/home_active.png'
                      : 'assets/icons/home_inactive.png';
                } else if (index == 1) {
                  assetPath = isSelected
                      ? 'assets/icons/members_active.png'
                      : 'assets/icons/members_inactive.png';
                } else if (index == 3) {
                  assetPath = isSelected
                      ? 'assets/icons/staff_active.png'
                      : 'assets/icons/staff_inactive.png';
                }
  
                if (assetPath != null) {
                  return Image.asset(
                    assetPath,
                    width: 24,
                    height: 24,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      isSelected ? selectedIcon : unselectedIcon,
                      color: color,
                      size: 24,
                    ),
                  );
                }
  
                return Icon(
                  isSelected ? selectedIcon : unselectedIcon,
                  color: color,
                  size: 24,
                );
              },
            ),
""";

  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();
    
    final regex = RegExp(r"Builder\(\s*builder:\s*\(context\)\s*\{[\s\S]*?return\s*Icon\([\s\S]*?\}\s*,\s*\),");
    content = content.replaceFirst(regex, replacement.trim() + ",");
    
    file.writeAsStringSync(content);
  }
}
