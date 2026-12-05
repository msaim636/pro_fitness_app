import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/auth/staff_setup_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    content = content.replaceAll('MemberSetup', 'StaffSetup');
    content = content.replaceAll('memberCode', 'staffCode');
    content = content.replaceAll('Registration Number (e.g. PFS-123...)', '6-Digit Staff Code (e.g. 123456)');
    file.writeAsStringSync(content);
  }
}
