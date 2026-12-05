import 'dart:io';

void main() async {
  final supabaseService = File('lib/services/supabase_service.dart');
  var serviceContent = await supabaseService.readAsString();

  serviceContent = serviceContent.replaceFirst(
    "'phone': phone,",
    "'phone': phone.isEmpty ? null : phone,"
  );

  await supabaseService.writeAsString(serviceContent);
}
