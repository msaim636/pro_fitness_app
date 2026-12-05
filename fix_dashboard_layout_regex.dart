import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/dashboard/dashboard_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      
      final pattern = RegExp(r"return Padding\([\s\S]*?padding: const EdgeInsets\.symmetric\(horizontal: 20, vertical: 10\),[\s\S]*?child: Column\([\s\S]*?crossAxisAlignment: CrossAxisAlignment\.start,[\s\S]*?children: \([\s\S]*?\)([\s\S]*?)Expanded\(child: FadeSlideIn\(index: 2, child: _buildChartCard\(\)\)\),([\s\S]*?)\],[\s\S]*?\),[\s\S]*?\);");
      // Actually it's easier to just match from "return Padding(" to ");" where Expanded is used.
      
      final simplePattern = RegExp(r"return Padding\(\s*padding: const EdgeInsets\.symmetric\(horizontal: 20, vertical: 10\),\s*child: Column\(\s*crossAxisAlignment: CrossAxisAlignment\.start,\s*children: \[([\s\S]*?)Expanded\(child: FadeSlideIn\(index: 2, child: _buildChartCard\(\)\)\),([\s\S]*?)\]\s*,\s*\)\s*,\s*\);");
      
      content = content.replaceFirstMapped(simplePattern, (match) {
        return "return ListView(\n        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),\n        physics: const BouncingScrollPhysics(),\n        children: [\n${match.group(1)}SizedBox(height: 280, child: FadeSlideIn(index: 2, child: _buildChartCard())),\n${match.group(2)}        ],\n      );";
      });

      file.writeAsStringSync(content);
    }
  }
}
