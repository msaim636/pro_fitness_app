import re

with open('lib/features/check_in/check_in_screen.dart', 'r', encoding='utf-8') as f:
    content = f.read()

new_card = '''  Widget _buildSuccessCard() {
    final expiryDate = DateTime.parse(_scannedMember!['expiry_date']);
    final startDate = DateTime.parse(_scannedMember!['start_date']);
    final formattedExpiry = DateFormat('MMM d, yyyy').format(expiryDate);
    final checkIns = _scannedMember!['check_in_count'] ?? 0;
    
    // Dynamic slots based on actual dates
    int totalSlots = expiryDate.difference(startDate).inDays;
    if (totalSlots <= 0) totalSlots = 30; // fallback

    final bool isExpired = _scannedMember!['is_expired'] == true;
    final bool alreadyCheckedIn = _scannedMember!['already_checked_in'] == true;

    Color statusColor = const Color(0xFF4CAF50); // Green
    String titleText = 'Active Member';
    IconData statusIcon = Icons.check_circle_outline;

    if (isExpired) {
      statusColor = Colors.redAccent;
      titleText = 'Membership Expired';
      statusIcon = Icons.cancel_outlined;
    } else if (alreadyCheckedIn) {
      statusColor = const Color(0xFFFFB300); // Amber
      titleText = 'Already Checked In';
      statusIcon = Icons.info_outline;
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: statusColor.withOpacity(0.4), width: 1.5),
      ),
      child: Stack(
        children: [
          Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(statusIcon, color: statusColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(titleText, style: GoogleFonts.inter(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('Valid until ', style: GoogleFonts.inter(color: const Color(0xFF8E8E93), fontSize: 13)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Divider(color: Colors.white.withOpacity(0.1), height: 1),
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
                  child: Text('Scan Next Member', style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          Positioned(
            top: -10,
            right: -10,
            child: IconButton(
              icon: const Icon(Icons.close, color: mutedColor),
              onPressed: _closeCard,
            ),
          ),
        ],
      ),
    );
  }'''

# Replace from   Widget _buildSuccessCard() { to the end of the method before   Widget _buildErrorCard() {
pattern = re.compile(r'  Widget _buildSuccessCard\(\) \{.*?(?=  Widget _buildErrorCard\(\) \{)', re.DOTALL)
new_content = pattern.sub(new_card + '\n\n', content)

with open('lib/features/check_in/check_in_screen.dart', 'w', encoding='utf-8') as f:
    f.write(new_content)
