const fs = require('fs');
const file = 'lib/features/check_in/check_in_screen.dart';
let code = fs.readFileSync(file, 'utf8');

// 1. Fix _formatPlanName
let formatStart = code.indexOf('String _formatPlanName(String plan) {');
let formatEnd = code.indexOf('}', formatStart) + 1;
let newFormat = String _formatPlanName(String plan) {
    if (plan.toLowerCase() == 'monthly') return 'Monthly';
    if (plan.toLowerCase() == 'quarterly') return 'Quarterly';
    if (plan.toLowerCase() == 'half_yearly') return 'Half Yearly';
    if (plan.toLowerCase() == 'yearly') return 'Yearly';
    return plan;
  };
code = code.substring(0, formatStart) + newFormat + code.substring(formatEnd);

// 2. Fix Card Position (use LayoutBuilder for the cards)
let posStart = code.indexOf('          // 5. Result Cards');
let posEnd = code.indexOf('        ],', posStart);
let newPos =           // 5. Result Cards (Positioned exactly below scanner)
          LayoutBuilder(
            builder: (context, constraints) {
              return Positioned(
                top: constraints.maxHeight / 2 + 90, // 90 pixels below center (safely below the 280px scanner box)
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
              );
            }
          ),
;
code = code.substring(0, posStart) + newPos + code.substring(posEnd);

// 3. Fix totalSlots logic in _buildSuccessCard
code = code.replace(
    int days = expiryDate.difference(startDate).inDays;\n    int totalSlots = days > 0 ? days : 30;,
    inal planStr = _scannedMember!['plan_type']?.toString().toLowerCase() ?? '';
    int totalSlots = 30;
    if (planStr == 'monthly') totalSlots = 30;
    else if (planStr == 'quarterly') totalSlots = 90;
    else if (planStr == 'half_yearly') totalSlots = 180;
    else if (planStr == 'yearly') totalSlots = 365;
    else {
      int days = expiryDate.difference(startDate).inDays;
      totalSlots = days > 0 ? days : 30;
    }
);

fs.writeFileSync(file, code);
