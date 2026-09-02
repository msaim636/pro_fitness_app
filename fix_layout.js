const fs = require('fs');
const file = 'lib/features/check_in/check_in_screen.dart';
let code = fs.readFileSync(file, 'utf8');

// Replace the top Header styling
code = code.replace(
  const Text(
                        'Check-in',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
  Text('CHECK-IN', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 32, letterSpacing: 1.5))
);

// We need to add import for GoogleFonts if not present
if (!code.includes('package:google_fonts/google_fonts.dart')) {
    code = code.replace(import 'package:flutter/material.dart';, import 'package:flutter/material.dart';\nimport 'package:google_fonts/google_fonts.dart';);
}

// Replace the UI layout: remove the Spacer and move the cards to a Positioned at the bottom
let uiStart = code.indexOf('          // 4. UI Elements');
let uiEnd = code.indexOf('  Widget _buildSuccessCard() {');
let newUi =           // 4. UI Elements (Header, Text)
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Text('CHECK-IN', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 32, letterSpacing: 1.5)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Position member QR code within the frame',
                  style: TextStyle(color: Color(0xFF8E8E93), fontSize: 14),
                ),
              ],
            ),
          ),
          
          // 5. Result Cards (Positioned at bottom)
          Positioned(
            bottom: 100, // keep it below scanner and above bottom nav
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (_scanState == ScanState.success && _scannedMember != null)
                  _buildSuccessCard(),
                if (_scanState == ScanState.error)
                  _buildErrorCard(),
                if (_scanState == ScanState.processing)
                  _buildProcessingCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
;
code = code.substring(0, uiStart) + newUi + '\n' + code.substring(uiEnd);

fs.writeFileSync(file, code);
