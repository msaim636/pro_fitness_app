import re

with open('lib/features/registration/qr_success_screen.dart', 'r', encoding='utf-8') as f:
    code = f.read()

if 'url_launcher' not in code:
    code = code.replace("import 'package:share_plus/share_plus.dart';", "import 'package:share_plus/share_plus.dart';\nimport 'package:url_launcher/url_launcher.dart';")

share_whatsapp_new = '''  Future<void> _shareToWhatsApp() async {
    final image = await _screenshotController.capture(delay: const Duration(milliseconds: 10));
    if (image == null) return;

    final dir = await getTemporaryDirectory();
    final file = File('/member_qr.png');
    await file.writeAsBytes(image);
    
    final phone = widget.memberData['phone'] as String?;

    if (phone != null && phone.trim().isNotEmpty) {
      await _openWhatsAppChat(phone.trim(), file.path);
    } else {
      _showPhoneDialog(file.path);
    }
  }

  Future<void> _openWhatsAppChat(String phone, String imagePath) async {
    String formattedPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (formattedPhone.startsWith('0')) {
      formattedPhone = '92' + formattedPhone.substring(1);
    }
    
    final memberCode = widget.memberData['memberCode'] ?? '';
    final name = widget.memberData['name'] ?? '';
    final text = 'Hi ,\\n\\nWelcome to Pro Fitness Studio!\\nYour Member Code is: \\n\\n(Please send the saved QR Code image here manually)';
    
    final url = Uri.parse('whatsapp://send?phone=&text=');
    
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      await Share.shareXFiles([XFile(imagePath)], text: 'Here is your Pro Fitness Studio Member QR Code!');
    }
  }'''

code = re.sub(r"  Future<void> _shareToWhatsApp\(\).*?(?=  void _showPhoneDialog)", share_whatsapp_new + "\n\n", code, flags=re.DOTALL)

dialog_new = '''                Navigator.pop(context);
                final enteredPhone = phoneController.text.trim();
                if (enteredPhone.isNotEmpty) {
                  await _openWhatsAppChat(enteredPhone, imagePath);
                } else {
                  await Share.shareXFiles([XFile(imagePath)], text: 'Here is your Pro Fitness Studio Member QR Code!');
                }'''
code = re.sub(r"                Navigator\.pop\(context\);\s*// Share with the selected intent\..*?await Share\.shareXFiles.*?text: 'Here is your Pro Fitness Studio Member QR Code!'\);", dialog_new, code, flags=re.DOTALL)

code = code.replace(
    "title: const Text('Member QR', style: TextStyle(fontWeight: FontWeight.bold)),",
    "title: Text('Member QR', style: GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)),\n        centerTitle: false,\n        elevation: 0,"
)
code = code.replace(
    "iconTheme: const IconThemeData(color: orangeColor),",
    "iconTheme: const IconThemeData(color: Colors.white),"
)
code = code.replace("Text('Registration Successful!', style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))", "Text('Registration Successful!', style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white))")
code = code.replace("Text('Code: ', style: GoogleFonts.inter(fontSize: 15, color: mutedColor))", "Text('Code: ', style: GoogleFonts.inter(fontSize: 16, color: mutedColor, fontWeight: FontWeight.w500))")
code = code.replace("Text('PERSONAL DETAILS', style: GoogleFonts.inter(color: mutedColor, fontSize: 11, letterSpacing: 1.2))", "Text('PERSONAL DETAILS', style: GoogleFonts.inter(color: mutedColor, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w600))")
code = code.replace("Text('MEMBERSHIP PLAN', style: GoogleFonts.inter(color: mutedColor, fontSize: 11, letterSpacing: 1.2))", "Text('MEMBERSHIP PLAN', style: GoogleFonts.inter(color: mutedColor, fontSize: 12, letterSpacing: 1.5, fontWeight: FontWeight.w600))")

with open('lib/features/registration/qr_success_screen.dart', 'w', encoding='utf-8') as f:
    f.write(code)
print('Done!')
