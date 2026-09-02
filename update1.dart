import 'dart:io';

void main() {
  var f = File('lib/features/analytics/analytics_screen.dart');
  var content = f.readAsStringSync();
  content = content.replaceFirst(
    "import 'package:fl_chart/fl_chart.dart';",
    "import 'package:fl_chart/fl_chart.dart';\nimport '../../widgets/skeleton.dart';"
  );
  content = content.replaceFirst(
    "body: Center(child: CircularProgressIndicator(color: Color(0xFFFF5722))),",
    "body: const DashboardSkeleton(),"
  );
  f.writeAsStringSync(content);
}
