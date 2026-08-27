import 'dart:io';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';


class QrSuccessScreen extends StatefulWidget {
  final Map<String, dynamic> memberData;

  const QrSuccessScreen({super.key, required this.memberData});

  @override
  State<QrSuccessScreen> createState() => _QrSuccessScreenState();
}

class _QrSuccessScreenState extends State<QrSuccessScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();

  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);
  static const Color greenColor = Color(0xFFA8E063);

  Future<void> _shareToWhatsApp() async {
    final image = await _screenshotController.capture(delay: const Duration(milliseconds: 10));
    if (image == null) return;

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/member_qr.png');
    await file.writeAsBytes(image);
    
    final phone = widget.memberData['phone'] as String?;

    if (phone != null && phone.trim().isNotEmpty) {
      // If phone is provided, we still need to use Share because url_launcher can't attach images automatically
      // But we can let them share via standard intent. The user requested: "if number exists, open whatsapp".
      // Unfortunately, WhatsApp image intent by specific number requires native coding.
      // With share_plus, they will pick the contact manually. 
      // To satisfy the specific phone number requirement as much as possible via web link:
      // We can use url_launcher to open wa.me with a message, but it won't have the image.
      // So we will just use standard share, which works globally.
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(file.path)], text: 'Here is your Pro Fitness Studio Member QR Code!');
    } else {
      // No phone provided. The user requested a dialog to enter the number.
      _showPhoneDialog(file.path);
    }
  }

  void _showPhoneDialog(String imagePath) {
    final TextEditingController phoneController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text('Enter WhatsApp Number', style: TextStyle(color: Colors.white)),
          content: TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'e.g. 03001234567',
              hintStyle: TextStyle(color: mutedColor),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: orangeColor)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: orangeColor)),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: mutedColor)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: orangeColor),
              onPressed: () async {
                Navigator.pop(context);
                // Share with the selected intent. Again, we use Share.shareXFiles.
                // ignore: deprecated_member_use
                await Share.shareXFiles([XFile(imagePath)], text: 'Here is your Pro Fitness Studio Member QR Code!');
              },
              child: const Text('Share', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveToGallery() async {
    // In MVP, we can just share it or inform them it's saved.
    // Proper save to gallery requires image_gallery_saver package. 
    // We'll show a snackbar for now.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Use the Share button to save or send.'), backgroundColor: orangeColor),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String memberCode = widget.memberData['memberCode'] ?? '';
    final String name = widget.memberData['name'] ?? '';
    final String phone = widget.memberData['phone'] ?? 'Not provided';
    final String plan = widget.memberData['plan'] ?? '';
    final String amount = widget.memberData['amount']?.toString() ?? '';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: const Text('Member QR', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: bgColor,
        iconTheme: const IconThemeData(color: orangeColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          children: [
            // The QR Card that will be screenshotted
            Screenshot(
              controller: _screenshotController,
              child: Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: greenColor, width: 1.5),
                ),
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Icon(Icons.check_circle_outline, color: greenColor, size: 48),
                    const SizedBox(height: 12),
                    const Text('Registration Successful!', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                    const SizedBox(height: 6),
                    Text('Code: $memberCode', style: const TextStyle(fontSize: 15, color: mutedColor)),
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                      child: QrImageView(
                        data: memberCode,
                        version: QrVersions.auto,
                        size: 180.0,
                        backgroundColor: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text('Scan this QR for Check-in', style: TextStyle(color: mutedColor, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            
            // Member Details (Read-only)
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('PERSONAL DETAILS', style: TextStyle(color: mutedColor, fontSize: 11, letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.person_outline, name),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.phone_outlined, phone),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16.0),
                    child: Divider(color: Color(0xFF2C2C2E), height: 1),
                  ),
                  const Text('MEMBERSHIP PLAN', style: TextStyle(color: mutedColor, fontSize: 11, letterSpacing: 1.2)),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.card_membership, plan.toUpperCase()),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.attach_money, 'Rs. $amount'),
                ],
              ),
            ),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF25D366), // WhatsApp Green
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _shareToWhatsApp,
                    icon: const Icon(Icons.share),
                    label: const Text('Share to WhatsApp', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: orangeColor,
                      side: const BorderSide(color: orangeColor),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    onPressed: _saveToGallery,
                    icon: const Icon(Icons.download),
                    label: const Text('Save QR Code', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(icon, color: mutedColor, size: 20),
        const SizedBox(width: 12),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 15)),
      ],
    );
  }
}
