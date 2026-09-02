import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:gal/gal.dart';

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
    final image = await _screenshotController.capture(
      delay: const Duration(milliseconds: 10),
    );
    if (image == null) return;

    final dir = await getTemporaryDirectory();
    final shareDir = Directory('${dir.path}/share_plus');
    if (!await shareDir.exists()) {
      await shareDir.create(recursive: true);
    }
    final file = File('${shareDir.path}/member_qr.png');
    await file.writeAsBytes(image);

    String? phone = widget.memberData['phone'] as String?;
    if (phone != null && phone.startsWith('NONE_')) {
      phone = null; // Treat as no phone
    }

    if (phone != null && phone.trim().isNotEmpty) {
      await _openWhatsAppChat(phone.trim(), file.path);
    } else {
      _showPhoneDialog(file.path);
    }
  }

  Future<void> _sendSms() async {
    String? phone = widget.memberData['phone'] as String?;
    if (phone == null || phone.isEmpty || phone.startsWith('NONE_')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No valid phone number provided for this member'),
        ),
      );
      return;
    }

    final memberCode = widget.memberData['memberCode'] ?? '';
    final name = widget.memberData['name'] ?? '';
    final message =
        "Hi $name,\nWelcome to Pro Fitness Studio!\nYour Registration Number is: $memberCode\n\nUse this Registration Number in the Pro Fitness app to setup your password and access your dashboard.";

    final uri = Uri.parse("sms:$phone?body=${Uri.encodeComponent(message)}");
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not open SMS app')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  static const platform = MethodChannel('com.profitness/whatsapp');

  Future<void> _openWhatsAppChat(String phone, String imagePath) async {
    // Format the phone number to start with country code if not already
    String formattedPhone = phone.replaceAll(RegExp(r'[^0-9]'), '');
    if (formattedPhone.startsWith('0')) {
      formattedPhone = '92${formattedPhone.substring(1)}'; // Default to Pakistan country code +92
    }

    final memberCode = widget.memberData['memberCode'] ?? '';
    final name = widget.memberData['name'] ?? '';
    final text =
        'Hi $name,\n\nWelcome to Pro Fitness Studio!\nYour Registration Number is: $memberCode\n\nUse this Registration Number in the Pro Fitness app to setup your password and access your dashboard.\n\n(QR Code link:\nhttps://api.qrserver.com/v1/create-qr-code/?size=500x500&data=$memberCode)';

    // Copy to clipboard as a fallback because WhatsApp sometimes drops text when sharing images on the first launch
    await Clipboard.setData(ClipboardData(text: text));

    try {
      await platform.invokeMethod('shareToWhatsApp', {
        'phone': formattedPhone,
        'text': text,
        'imagePath': imagePath,
      });
    } catch (e) {
      // Fallback to share sheet if WhatsApp is not installed
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(imagePath)], text: text);
    }
  }

  void _showPhoneDialog(String imagePath) {
    final TextEditingController phoneController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: Text(
            'Enter WhatsApp Number',
            style: GoogleFonts.inter(color: Colors.white),
          ),
          content: TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            style: GoogleFonts.inter(color: Colors.white),
            decoration: InputDecoration(
              hintText: 'e.g. 03001234567',
              hintStyle: GoogleFonts.inter(color: mutedColor),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: orangeColor),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: orangeColor),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: GoogleFonts.barlowCondensed(color: mutedColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: orangeColor),
              onPressed: () async {
                Navigator.pop(context);
                final enteredPhone = phoneController.text.trim();
                if (enteredPhone.isNotEmpty) {
                  await _openWhatsAppChat(enteredPhone, imagePath);
                } else {
                  // ignore: deprecated_member_use
                  await Share.shareXFiles([
                    XFile(imagePath),
                  ], text: 'Here is your Pro Fitness Studio Member QR Code!');
                }
              },
              child: Text(
                'Share',
                style: GoogleFonts.inter(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveToGallery() async {
    bool hasAccess = await Gal.hasAccess();
    if (!hasAccess) {
      hasAccess = await Gal.requestAccess();
    }

    if (hasAccess) {
      final image = await _screenshotController.capture(
        delay: const Duration(milliseconds: 10),
      );
      if (image == null) return;

      try {
        await Gal.putImageBytes(
          image,
          name: "Member_QR_${widget.memberData['memberCode'] ?? 'PFS'}",
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('QR Code saved successfully!'),
            backgroundColor: greenColor,
            duration: Duration(seconds: 2),
          ),
        );
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Failed to save image.'),
            backgroundColor: orangeColor,
          ),
        );
      }
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Storage permission is required to save QR Code.'),
          backgroundColor: orangeColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final String memberCode = widget.memberData['memberCode'] ?? '';
    final String name = widget.memberData['name'] ?? '';
    String phone = widget.memberData['phone'] ?? 'Not provided';
    if (phone.startsWith('NONE_')) {
      phone = 'Not provided';
    }
    final String plan = widget.memberData['plan'] ?? '';
    final String amount = widget.memberData['amount']?.toString() ?? '';

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        centerTitle: false,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 8.0, bottom: 8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFF1C1C1E),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
        title: Text(
          'MEMBER QR',
          style: GoogleFonts.bebasNeue(
            color: Colors.white,
            fontSize: 28,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          children: [
            // The QR Card and Details that will be screenshotted
            Screenshot(
              controller: _screenshotController,
              child: Container(
                color: bgColor, // Provide a solid background for the screenshot
                child: Column(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: greenColor.withValues(alpha: 0.5),
                          width: 1.5,
                        ),
                      ),
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.check_circle,
                            color: greenColor,
                            size: 56,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Registration Successful!',
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Code: $memberCode',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              color: mutedColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 24),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: QrImageView(
                              data: memberCode,
                              version: QrVersions.auto,
                              size: 200.0,
                              backgroundColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Scan this QR for Check-in',
                            style: GoogleFonts.inter(
                              color: mutedColor,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Member Details (Read-only)
                    Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      padding: const EdgeInsets.all(24),
                      width: double.infinity,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PERSONAL DETAILS',
                            style: GoogleFonts.inter(
                              color: mutedColor,
                              fontSize: 12,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow(Icons.person_outline, name),
                          const SizedBox(height: 16),
                          _buildDetailRow(Icons.phone_outlined, phone),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20.0),
                            child: Divider(
                              color: Colors.white.withValues(alpha: 0.1),
                              height: 1,
                            ),
                          ),
                          Text(
                            'MEMBERSHIP PLAN',
                            style: GoogleFonts.inter(
                              color: mutedColor,
                              fontSize: 12,
                              letterSpacing: 1.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 16),
                          _buildDetailRow(
                            Icons.card_membership,
                            plan.toUpperCase(),
                          ),
                          if (amount.isNotEmpty && amount != 'N/A') ...[
                            const SizedBox(height: 16),
                            _buildDetailRow(Icons.attach_money, 'Rs. $amount'),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: orangeColor, // Theme primary orange
                        foregroundColor: Colors.white,
                        elevation: 4,
                        shadowColor: orangeColor.withValues(alpha: 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _shareToWhatsApp,
                      icon: const Icon(Icons.share, size: 20),
                      label: Text(
                        'Share to WhatsApp',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFF1C1C1E,
                        ), // Theme dark card color
                        foregroundColor: Colors.white,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(
                          color: Color(0xFF2C2C2E),
                          width: 1.5,
                        ),
                      ),
                      onPressed: _saveToGallery,
                      icon: const Icon(Icons.download, size: 20),
                      label: Text(
                        'Save QR Code',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1C1C1E),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  side: const BorderSide(color: Color(0xFF2C2C2E), width: 1.5),
                ),
                onPressed: _sendSms,
                icon: const Icon(Icons.message, size: 20),
                label: Text(
                  'Send Setup SMS',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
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
