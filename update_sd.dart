import 'dart:io';

void main() async {
  final file = File('lib/features/staff_dashboard/staff_dashboard_screen.dart');
  var content = await file.readAsString();
  content = content.replaceFirst("const MembersScreen(),", "const MembersScreen(isOwner: false),");
  await file.writeAsString(content);
}
