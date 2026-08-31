import 'dart:io';

void main() {
  var f = File('lib/features/slots/slots_screen.dart');
  var content = f.readAsStringSync();
  content = content.replaceFirst(
    "import 'package:flutter/material.dart';",
    "import 'package:flutter/material.dart';\nimport '../../widgets/skeleton.dart';"
  );
  content = content.replaceAll(
    "const Center(child: CircularProgressIndicator(color: orangeColor))",
    "const SkeletonWidget()"
  );
  content = content.replaceAll(
    "const Center(child: CircularProgressIndicator(color: Color(0xFFFF5722)))",
    "const SkeletonWidget()"
  );
  f.writeAsStringSync(content);
}
