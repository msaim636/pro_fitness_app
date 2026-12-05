import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      // Change the Row of rings to a Wrap or SingleChildScrollView
      content = content.replaceAll(
        'Row(\n              mainAxisAlignment: MainAxisAlignment.spaceBetween,\n              children: [\n                _buildOverviewRing(',
        'SingleChildScrollView(\n              scrollDirection: Axis.horizontal,\n              physics: const BouncingScrollPhysics(),\n              child: Row(\n                mainAxisAlignment: MainAxisAlignment.spaceBetween,\n                children: [\n                  _buildOverviewRing('
      );
      // Ensure we add the closing bracket for SingleChildScrollView. 
      // The Row ends at:
      //                'Renewals',
      //              ),
      //            ],
      //          ),
      content = content.replaceAll(
        '  \'Renewals\',\n                ),\n              ],\n            ),',
        '  \'Renewals\',\n                  ),\n                ],\n              ),\n            ),'
      );
      
      // Fix bottom nav padding for small devices
      // Instead of relying on hardcoded padding, let's make the nav item dynamically size or use SafeArea
      
      file.writeAsStringSync(content);
    }
  }
}
