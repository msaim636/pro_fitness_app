const fs = require('fs');
const file = 'lib/features/check_in/check_in_screen.dart';
let code = fs.readFileSync(file, 'utf8');

let startIndex = code.indexOf('  Widget _buildSuccessCard() {');
let endIndex = code.indexOf('  Widget _buildErrorCard() {');

let newCard =   void _closeCard() {
    setState(() {
      _scannedMember = null;
      _scanState = ScanState.scanning;
    });
  }

  Widget _buildSuccessCard() {
    final expiryDate = DateTime.parse(_scannedMember!['expiry_date']);
    final startDate = DateTime.parse(_scannedMember!['start_date']);
    final formattedExpiry = DateFormat('MMM d, yyyy').format(expiryDate);
    
    int days = expiryDate.difference(startDate).inDays;
    int totalSlots = days > 0 ? days : 30;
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
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Valid until \', style: const TextStyle(color: Color(0xFF8E8E93), fontSize: 13)),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStatColumn('NAME', _scannedMember!['name'].toString().split(' ').first),
              _buildStatColumn('PLAN', _formatPlanName(_scannedMember!['plan_type'])),
              _buildStatColumn('CHECK-INS', '\ / \'),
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
              onPressed: _closeCard,
              child: const Text('Scan Next Member', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

;

code = code.substring(0, startIndex) + newCard + code.substring(endIndex);
fs.writeFileSync(file, code);
