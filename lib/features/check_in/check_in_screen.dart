import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../../services/supabase_service.dart';

enum ScanState { scanning, processing, success, error }

class CheckInScreen extends StatefulWidget {
  const CheckInScreen({super.key});

  @override
  State<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends State<CheckInScreen> with SingleTickerProviderStateMixin {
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
    _laserController = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    cameraController.dispose();
    super.dispose();
  }

  String _formatPlanName(String plan) {
    if (plan.toLowerCase() == 'monthly') return 'Ladies Monthly';
    if (plan.toLowerCase() == 'quarterly') return 'Ladies Quarterly';
    if (plan.toLowerCase() == 'half_yearly') return 'Ladies Half Yearly';
    if (plan.toLowerCase() == 'yearly') return 'Ladies Yearly';
    return plan;
  }

  void _handleScan(BarcodeCapture capture) async {
    if (_scanState != ScanState.scanning) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isNotEmpty) {
      final String? code = barcodes.first.rawValue;
      if (code != null && code.startsWith('PFS-')) {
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
        } catch (e) {
          if (!mounted) return;
          setState(() {
            _errorMessage = e.toString().replaceAll('Exception:', '').trim();
            _scanState = ScanState.error;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          // 1. Camera Feed
          MobileScanner(
            controller: cameraController,
            onDetect: _handleScan,
          ),
          
          // 2. Overlay & Scanner Frame
          Positioned.fill(
            child: CustomPaint(
              painter: ScannerOverlayPainter(),
            ),
          ),
          
          // 3. Laser Animation
          if (_scanState == ScanState.scanning)
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _laserController,
                builder: (context, child) {
                  // Cutout is 280x280, centered but offset -80 Y
                  final size = MediaQuery.of(context).size;
                  final cutoutTop = (size.height / 2) - 80 - (280 / 2);
                  final laserY = cutoutTop + (_laserController.value * 280);
                  
                  return Positioned(
                    top: laserY,
                    left: (size.width / 2) - 140,
                    width: 280,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        color: orangeColor,
                        boxShadow: [
                          BoxShadow(color: orangeColor.withValues(alpha: 0.8), blurRadius: 8, spreadRadius: 2),
                          BoxShadow(color: orangeColor.withValues(alpha: 0.4), blurRadius: 16, spreadRadius: 4),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          
          // 4. UI Elements (Header, Text, Result Card)
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Check-in',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Position member QR code within the frame',
                  style: TextStyle(color: Color(0xFF8E8E93), fontSize: 14),
                ),
                const Spacer(),
                
                // Result Card
                if (_scanState == ScanState.success && _scannedMember != null)
                  _buildSuccessCard(),
                
                if (_scanState == ScanState.error)
                  _buildErrorCard(),
                  
                if (_scanState == ScanState.processing)
                  _buildProcessingCard(),
                  
                const SizedBox(height: 120), // Bottom padding for navbar
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSuccessCard() {
    final expiryDate = DateTime.parse(_scannedMember!['expiry_date']);
    final formattedExpiry = DateFormat('MMM d, yyyy').format(expiryDate);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFF4CAF50).withValues(alpha: 0.4), width: 1.5),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF2E7D32).withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_outline, color: Color(0xFF4CAF50), size: 28),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Active Member', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text('Valid until $formattedExpiry', style: TextStyle(color: Color(0xFF8E8E93), fontSize: 13)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatColumn('NAME', _scannedMember!['name'].toString().split(' ').first),
              _buildStatColumn('PLAN', _formatPlanName(_scannedMember!['plan_type'])),
              _buildStatColumn('CHECK-INS', '23 / 30'), // Default string to match design for now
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
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                setState(() {
                  _scannedMember = null;
                  _scanState = ScanState.scanning;
                });
              },
              child: const Text('Scan Next Member', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
        border: Border.all(color: Colors.red.withValues(alpha: 0.3), width: 1.5),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 48),
          const SizedBox(height: 16),
          const Text('Scan Failed', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(_errorMessage ?? 'Unknown error', style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 14), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: cardColor,
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                setState(() {
                  _errorMessage = null;
                  _scanState = ScanState.scanning;
                });
              },
              child: const Text('Try Again', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            Text('Validating...', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 10, letterSpacing: 0.5, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.saveLayer(Offset.zero & size, Paint());
    
    // Dim background
    canvas.drawColor(Colors.black.withValues(alpha: 0.85), BlendMode.src);
    
    final cutoutSize = 280.0;
    // Offset the cutout slightly upwards
    final rect = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2 - 80), width: cutoutSize, height: cutoutSize);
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
    final qrRect = Rect.fromCenter(center: Offset(size.width / 2, size.height / 2 - 80), width: qrSize, height: qrSize);
    // Draw a simple mock QR code layout
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(qrRect.left, qrRect.top, 40, 40), const Radius.circular(8)), watermarkPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(qrRect.right - 40, qrRect.top, 40, 40), const Radius.circular(8)), watermarkPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(qrRect.left, qrRect.bottom - 40, 40, 40), const Radius.circular(8)), watermarkPaint);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(qrRect.right - 40, qrRect.bottom - 40, 20, 20), const Radius.circular(4)), watermarkPaint);
    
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
    canvas.drawPath(Path()..moveTo(cr.left, cr.top + length)..lineTo(cr.left, cr.top)..lineTo(cr.left + length, cr.top), cornerPaint);
    // Top Right
    canvas.drawPath(Path()..moveTo(cr.right, cr.top + length)..lineTo(cr.right, cr.top)..lineTo(cr.right - length, cr.top), cornerPaint);
    // Bottom Left
    canvas.drawPath(Path()..moveTo(cr.left, cr.bottom - length)..lineTo(cr.left, cr.bottom)..lineTo(cr.left + length, cr.bottom), cornerPaint);
    // Bottom Right
    canvas.drawPath(Path()..moveTo(cr.right, cr.bottom - length)..lineTo(cr.right, cr.bottom)..lineTo(cr.right - length, cr.bottom), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
