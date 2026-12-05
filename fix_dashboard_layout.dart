import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      
      content = content.replaceFirst(
        'return Padding(\n        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),\n        child: Column(\n          crossAxisAlignment: CrossAxisAlignment.start,\n          children: [\n            FadeSlideIn(index: 0, child: _buildHeader()),\n            const SizedBox(height: 24),\n            FadeSlideIn(index: 1, child: _buildOverviewCard()),\n            const SizedBox(height: 16),\n            Expanded(child: FadeSlideIn(index: 2, child: _buildChartCard())),\n            const SizedBox(height: 16),\n            FadeSlideIn(index: 3, child: _buildTotalActiveCard()),\n            const SizedBox(height: 20),\n          ],\n        ),\n      );',
        'return ListView(\n        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),\n        physics: const BouncingScrollPhysics(),\n        children: [\n          FadeSlideIn(index: 0, child: _buildHeader()),\n          const SizedBox(height: 24),\n          FadeSlideIn(index: 1, child: _buildOverviewCard()),\n          const SizedBox(height: 16),\n          SizedBox(height: 280, child: FadeSlideIn(index: 2, child: _buildChartCard())),\n          const SizedBox(height: 16),\n          FadeSlideIn(index: 3, child: _buildTotalActiveCard()),\n          const SizedBox(height: 20),\n        ],\n      );'
      );
      
      file.writeAsStringSync(content);
    }
  }
}
