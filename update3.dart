import 'dart:io';

void main() {
  var f = File('lib/features/members/members_screen.dart');
  var content = f.readAsStringSync();
  content = content.replaceFirst(
    "import 'package:flutter/material.dart';",
    "import 'package:flutter/material.dart';\nimport '../../widgets/skeleton.dart';"
  );
  content = content.replaceFirst(
    "const Center(child: CircularProgressIndicator(color: orangeColor))",
    "const SkeletonWidget()"
  );
  f.writeAsStringSync(content);
}
