import 'dart:io';

void main() {
  final file = File('admin_app/lib/features/dashboard/dashboard_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Find _buildBottomNav
    final buildBottomNavStart = content.indexOf('Widget _buildBottomNav() {');
    final buildBottomNavEnd = content.indexOf('Widget _navItem(', buildBottomNavStart);
    
    final newBuildBottomNav = '''Widget _buildBottomNav() {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16, top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).cardColor
              : Colors.white,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navItem(0, CupertinoIcons.house_fill, CupertinoIcons.house, 'Home'),
            _navItem(1, Icons.people, Icons.people_outline, 'Members'),
            _scanButton(),
            _navItem(
              3,
              Icons.badge,
              Icons.badge_outlined,
              'Staff',
            ),
          ],
        ),
      ),
    );
  }

  ''';

    content = content.replaceRange(buildBottomNavStart, buildBottomNavEnd, newBuildBottomNav);
    
    // Find _navItem and _scanButton ends at 'class HomeView extends StatefulWidget'
    final navItemStart = content.indexOf('Widget _navItem(');
    final homeViewStart = content.indexOf('class HomeView extends StatefulWidget');
    
    final newNavItemAndScan = '''Widget _navItem(
    int index,
    IconData selectedIcon,
    IconData unselectedIcon,
    String label,
  ) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? Color(0xFFFF5722)
        : Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
          if (index == 0) _homeKey.currentState?.loadData();
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Builder(
            builder: (context) {
              String? assetPath;
              
              // Light Mode Override
              if (Theme.of(context).brightness == Brightness.light) {
                if (index == 0) { assetPath = 'assets/icons/home_light.png'; }
                else if (index == 1) { assetPath = 'assets/icons/members_light.png'; }
                else if (index == 3) { assetPath = 'assets/icons/staff_light.png'; }
                
                if (assetPath != null) {
                  return Image.asset(
                    assetPath,
                    width: 26,
                    height: 26,
                    color: color, // Tint dynamically based on selection state
                    errorBuilder: (context, error, stackTrace) => Icon(
                      isSelected ? selectedIcon : unselectedIcon,
                      color: color,
                      size: 26,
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
                  width: 26,
                  height: 26,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    isSelected ? selectedIcon : unselectedIcon,
                    color: color,
                    size: 26,
                  ),
                );
              }

              return Icon(
                isSelected ? selectedIcon : unselectedIcon,
                color: color,
                size: 26,
              );
            },
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 20 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scanButton() {
    final isSelected = _currentIndex == 2;
    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = 2);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5722).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 20 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }
}

''';
    
    content = content.replaceRange(navItemStart, homeViewStart, newNavItemAndScan);
    
    file.writeAsStringSync(content);
  }
}
