import 'dart:io';

void main() async {
  final file = File('lib/features/registration/registration_screen.dart');
  var content = await file.readAsString();
  
  content = content.replaceFirst(
    "'Phone Number (Optional)',\n                        Icons.phone_outlined,\n                        keyboardType: TextInputType.phone,\n                        isRequired: false,",
    "'Phone Number',\n                        Icons.phone_outlined,\n                        keyboardType: TextInputType.phone,\n                        isRequired: true,"
  );
  
  await file.writeAsString(content);

  final supabaseService = File('lib/services/supabase_service.dart');
  var serviceContent = await supabaseService.readAsString();

  serviceContent = serviceContent.replaceFirst(
    "'phone': phone.isEmpty ? null : phone,",
    "'phone': phone,"
  );

  await supabaseService.writeAsString(serviceContent);
}
