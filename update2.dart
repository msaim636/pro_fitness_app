import 'dart:io';

void main() {
  var f = File('lib/features/dashboard/dashboard_screen.dart');
  var content = f.readAsStringSync();
  content = content.replaceFirst(
    "import 'package:fl_chart/fl_chart.dart';",
    "import 'package:fl_chart/fl_chart.dart';\nimport '../../widgets/skeleton.dart';"
  );
  content = content.replaceFirst(
    "return const Center(child: CircularProgressIndicator(color: Color(0xFFFF5722)));",
    "return const DashboardSkeleton();"
  );
  f.writeAsStringSync(content);
}
