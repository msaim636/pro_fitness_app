import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';

import '../../services/supabase_service.dart';
import '../../theme/app_fonts.dart';

enum ScanState { scanning, processing, success, error }

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen>
    with SingleTickerProviderStateMixin {
  final MobileScannerController cameraController = MobileScannerController();

  ScanState _scanState = ScanState.scanning;
  Map<String, dynamic>? _scannedMember;
  String? _errorMessage;

  // Scanner Laser Animation
  late AnimationController _laserController;

  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  String _formatPlanName(String plan) {
    if (plan.toLowerCase() == 'monthly') return 'Monthly';
    if (plan.toLowerCase() == 'quarterly') return 'Quarterly';
    if (plan.toLowerCase() == 'half_yearly') return 'Half Yearly';
    if (plan.toLowerCase() == 'yearly') return 'Yearly';
    return plan;
  }

  double _scannerSize(double width) =>
      math.min(280.0, (width - 32).clamp(140.0, 280.0).toDouble());

  double _scannerVerticalOffset(double height, double scanSize) =>
      -((height - scanSize) / 2 - 60).clamp(0.0, 80.0).toDouble();

  void _handleScan(BarcodeCapture capture) async {
    if (_scanState != ScanState.scanning) return;

    for (final barcode in capture.barcodes) {
      final code = barcode.rawValue?.trim();
      if (code == null || code.isEmpty) continue;

      setState(() {
        _scanState = ScanState.processing;
      });

      try {
        final member = await supabaseService.checkInMember(code);
        if (!mounted) return;
        setState(() {
          _scannedMember = member;
          _scanState = ScanState.success;
        });
        if (member['is_expired'] == true) {
          await _showExpiredMemberDialog(member);
        } else if (member['already_checked_in'] != true) {
          await _showCheckedInDialog(member);
        }
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _errorMessage = e.toString().replaceAll('Exception:', '').trim();
          _scanState = ScanState.error;
        });
      }
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          return Stack(
            children: [
              // 1. Camera Feed
              MobileScanner(
                controller: cameraController,
                onDetect: _handleScan,
              ),

              // 2. Overlay & Scanner Frame
              Positioned.fill(
                child: CustomPaint(
                  painter: ScannerOverlayPainter(
                    cutoutSize: _scannerSize(constraints.maxWidth),
                    verticalOffset: _scannerVerticalOffset(
                      constraints.maxHeight,
                      _scannerSize(constraints.maxWidth),
                    ),
                  ),
                ),
              ),

              // 3. Laser Animation
              if (_scanState == ScanState.scanning)
                Positioned.fill(
                  child: AnimatedBuilder(
                    animation: _laserController,
                    builder: (context, child) {
                      return LayoutBuilder(
                        builder: (context, innerConstraints) {
                          final height = innerConstraints.maxHeight;
                          final scanSize = _scannerSize(
                            innerConstraints.maxWidth,
                          );
                          final verticalOffset = _scannerVerticalOffset(
                            height,
                            scanSize,
                          );
                          final cutoutTop =
                              height / 2 + verticalOffset - scanSize / 2;
                          final laserY =
                              cutoutTop +
                              4 +
                              (_laserController.value * (scanSize - 8));

                          return Transform.translate(
                            offset: Offset(0, laserY),
                            child: Align(
                              alignment: Alignment.topCenter,
                              child: Container(
                                width: scanSize,
                                height: 2,
                                decoration: BoxDecoration(
                                  color: orangeColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: orangeColor.withValues(alpha: 0.8),
                                      blurRadius: 8,
                                      spreadRadius: 2,
                                    ),
                                    BoxShadow(
                                      color: orangeColor.withValues(alpha: 0.4),
                                      blurRadius: 16,
                                      spreadRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),

              // 4. UI Elements (Header, Text)
              SafeArea(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                      child: Row(
                        children: [
                          Text(
                            'CHECK-IN',
                            style: AppFonts.heading(
                              color: Colors.white,
                              fontSize: 32,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Position member QR code within the frame',
                      style: TextStyle(color: Color(0xFF8E8E93), fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              // 5. Result Cards (Positioned exactly below scanner)
              Positioned.fill(
                left: 0,
                right: 0,
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: SafeArea(
                    top: false,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_scanState == ScanState.success &&
                                _scannedMember != null)
                              _buildSuccessCard(),
                            if (_scanState == ScanState.error)
                              _buildErrorCard(),
                            if (_scanState == ScanState.processing)
                              _buildProcessingCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _closeCard() {
    setState(() {
      _scannedMember = null;
      _errorMessage = null;
      _scanState = ScanState.scanning;
    });
  }

  Future<void> _showExpiredMemberDialog(Map<String, dynamic> member) {
    final expiry = DateTime.tryParse(member['expiry_date']?.toString() ?? '');
    final expiryText = expiry == null
        ? 'Expiry date unavailable'
        : 'Membership expired on ${DateFormat('MMM d, yyyy').format(expiry.toLocal())}.';
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: cardColor,
        icon: const Icon(Icons.gpp_bad, color: Color(0xFFFF3B30), size: 40),
        title: const Text(
          'Membership Expired',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          '${member['name'] ?? 'This member'} cannot check in. $expiryText',
          style: const TextStyle(color: Color(0xFFD1D1D6)),
          textAlign: TextAlign.center,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('OK', style: TextStyle(color: Color(0xFFFF5722))),
          ),
        ],
      ),
    );
  }

  Future<void> _showCheckedInDialog(Map<String, dynamic> member) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: cardColor,
        insetPadding: const EdgeInsets.symmetric(horizontal: 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: Color(0xFF4CAF50),
                size: 44,
              ),
              const SizedBox(height: 10),
              const Text(
                'Checked In',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${member['name'] ?? 'Member'} checked in successfully.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFF8E8E93)),
              ),
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text(
                  'OK',
                  style: TextStyle(color: orangeColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessCard() {
    final expiryDate = DateTime.parse(_scannedMember!['expiry_date']);
    final startDate = DateTime.parse(_scannedMember!['start_date']);
    final formattedExpiry = DateFormat('MMM d, yyyy').format(expiryDate);

    final planStr =
        _scannedMember!['plan_type']?.toString().toLowerCase() ?? '';
    int totalSlots = 30;
    if (planStr == 'monthly') {
      totalSlots = 30;
    } else if (planStr == 'quarterly') {
      totalSlots = 90;
    } else if (planStr == 'half_yearly') {
      totalSlots = 180;
    } else if (planStr == 'yearly') {
      totalSlots = 365;
    } else {
      int days = expiryDate.difference(startDate).inDays;
      totalSlots = days > 0 ? days : 30;
    }

    int checkIns = _scannedMember!['check_in_count'] ?? 0;

    bool isExpired = _scannedMember!['is_expired'] ?? false;
    bool alreadyCheckedIn = _scannedMember!['already_checked_in'] ?? false;

    Color mainColor = const Color(0xFF4CAF50); // Green
    String title = 'Active Member';
    IconData icon = Icons.check_circle_outline;

    if (isExpired) {
      mainColor = const Color(0xFFFF3B30); // Red
      title = 'Membership Expired';
      icon = Icons.error_outline;
    } else if (alreadyCheckedIn) {
      mainColor = const Color(0xFFFFD54F); // Amber
      title = 'Already Checked In';
      icon = Icons.info_outline;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: mainColor.withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: mainColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: mainColor, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Valid until $formattedExpiry',
                      style: const TextStyle(
                        color: Color(0xFF8E8E93),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF8E8E93)),
                onPressed: _closeCard,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
          const SizedBox(height: 20),
          Wrap(
            spacing: 20,
            runSpacing: 12,
            alignment: WrapAlignment.spaceBetween,
            children: [
              _buildStatColumn('NAME', _scannedMember!['name'].toString()),
              _buildStatColumn('PLAN', _formatPlanName(planStr)),
              _buildStatColumn('CHECK-INS', '$checkIns / $totalSlots'),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: orangeColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _closeCard,
              child: const Text(
                'Scan Next Member',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.red.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          const Text(
            'Scan Failed',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _errorMessage ?? 'Unknown error',
            style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cardColor,
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: _closeCard,
              child: const Text(
                'Try Again',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProcessingCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Center(
        child: Column(
          children: const [
            CircularProgressIndicator(color: orangeColor),
            SizedBox(height: 16),
            Text(
              'Validating...',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF8E8E93),
            fontSize: 10,
            letterSpacing: 0.5,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  final double cutoutSize;
  final double verticalOffset;

  const ScannerOverlayPainter({
    this.cutoutSize = 280,
    this.verticalOffset = -80,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint());

    // Dim background
    canvas.drawColor(Colors.black.withValues(alpha: 0.85), BlendMode.src);

    final rect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 + verticalOffset),
      width: cutoutSize,
      height: cutoutSize,
    );
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(24));

    // Clear cutout
    canvas.drawRRect(rrect, Paint()..blendMode = BlendMode.clear);
    canvas.restore();

    // Draw faint QR watermark inside cutout
    // We'll emulate it by drawing a few faint rounded rects in the center
    final watermarkPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;
    canvas.save();
    canvas.clipRRect(rrect);
    final qrSize = 120.0;
    final qrRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 + verticalOffset),
      width: qrSize,
      height: qrSize,
    );
    // Draw a simple mock QR code layout
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(qrRect.left, qrRect.top, 40, 40),
        const Radius.circular(8),
      ),
      watermarkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(qrRect.right - 40, qrRect.top, 40, 40),
        const Radius.circular(8),
      ),
      watermarkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(qrRect.left, qrRect.bottom - 40, 40, 40),
        const Radius.circular(8),
      ),
      watermarkPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(qrRect.right - 40, qrRect.bottom - 40, 20, 20),
        const Radius.circular(4),
      ),
      watermarkPaint,
    );

    // Draw grid inside the cutout
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    int lines = 7;
    double spacing = cutoutSize / lines;
    for (int i = 1; i < lines; i++) {
      double y = rect.top + spacing * i;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), gridPaint);
      double x = rect.left + spacing * i;
      canvas.drawLine(Offset(x, rect.top), Offset(x, rect.bottom), gridPaint);
    }
    canvas.restore();

    // Draw 4 orange corners outside the cutout
    final cornerPaint = Paint()
      ..color = const Color(0xFFFF5722)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    final length = 32.0;
    final padding = 4.0;
    final cr = rect.inflate(padding);

    // Top Left
    canvas.drawPath(
      Path()
        ..moveTo(cr.left, cr.top + length)
        ..lineTo(cr.left, cr.top)
        ..lineTo(cr.left + length, cr.top),
      cornerPaint,
    );
    // Top Right
    canvas.drawPath(
      Path()
        ..moveTo(cr.right, cr.top + length)
        ..lineTo(cr.right, cr.top)
        ..lineTo(cr.right - length, cr.top),
      cornerPaint,
    );
    // Bottom Left
    canvas.drawPath(
      Path()
        ..moveTo(cr.left, cr.bottom - length)
        ..lineTo(cr.left, cr.bottom)
        ..lineTo(cr.left + length, cr.bottom),
      cornerPaint,
    );
    // Bottom Right
    canvas.drawPath(
      Path()
        ..moveTo(cr.right, cr.bottom - length)
        ..lineTo(cr.right, cr.bottom)
        ..lineTo(cr.right - length, cr.bottom),
      cornerPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) =>
      oldDelegate.cutoutSize != cutoutSize ||
      oldDelegate.verticalOffset != verticalOffset;
}
