import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

import '../../services/supabase_service.dart';

class RenewalBottomSheet extends StatefulWidget {
  final Map<String, dynamic> member;
  final VoidCallback onRenewed;

  const RenewalBottomSheet({
    super.key,
    required this.member,
    required this.onRenewed,
  });

  @override
  State<RenewalBottomSheet> createState() => _RenewalBottomSheetState();
}

class _RenewalBottomSheetState extends State<RenewalBottomSheet> {
  final _amountController = TextEditingController();
  String _selectedPlan = 'monthly';
  String _selectedPaymentMethod = 'cash';
  bool _isLoading = false;

  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);

  @override
  void initState() {
    super.initState();
    // Default to their previous plan type if available
    if (widget.member['plan_type'] != null) {
      _selectedPlan = widget.member['plan_type'];
    }
  }

  Future<void> _renew() async {
    final amount = double.tryParse(_amountController.text.trim()) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await supabaseService.renewMember(
        memberId: widget.member['id'].toString(),
        currentExpiryIso: widget.member['expiry_date'],
        planType: _selectedPlan,
        amount: amount,
        paymentMethod: _selectedPaymentMethod,
      );

      if (!mounted) return;
      widget.onRenewed(); // refresh the list
      Navigator.pop(context); // close sheet
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.member['name']} renewed successfully!'),
          backgroundColor: const Color(0xFFA8E063),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: const Color(0xFFFF3B30),
        ),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final expiryStr =
        widget.member['expiry_date']?.toString().split('T')[0] ?? 'Unknown';
    final name = widget.member['name'] ?? 'Unknown';

    // Check if expired
    final expiryDate = DateTime.tryParse(widget.member['expiry_date'] ?? '');
    final isExpired =
        expiryDate != null &&
        DateTime.now().isAfter(expiryDate.add(const Duration(days: 1)));

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 12,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Drag handle
          Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFF3A3A3C),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Renew Membership',
                style: GoogleFonts.bebasNeue(
                  color: Colors.white,
                  fontSize: 26,
                  letterSpacing: 1.0,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: bgColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, color: mutedColor, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Member Info Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isExpired
                    ? const Color(0x33FF3B30)
                    : const Color(0x33A8E063),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: isExpired
                        ? const Color(0x1AFF3B30)
                        : const Color(0x1AA8E063),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.person,
                    color: isExpired
                        ? const Color(0xFFFF3B30)
                        : const Color(0xFFA8E063),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.event_busy,
                            size: 14,
                            color: isExpired
                                ? const Color(0xFFFF3B30)
                                : mutedColor,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Expiry: $expiryStr',
                            style: GoogleFonts.inter(
                              color: isExpired
                                  ? const Color(0xFFFF3B30)
                                  : mutedColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isExpired)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0x1AFF3B30),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'EXPIRED',
                      style: GoogleFonts.barlowCondensed(
                        color: Color(0xFFFF3B30),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // Form Fields
          _buildDropdown('Select New Plan', _selectedPlan, [
            'monthly',
            'quarterly',
            'half_yearly',
            'yearly',
          ], (val) => setState(() => _selectedPlan = val!)),
          const SizedBox(height: 16),

          _buildTextField(
            _amountController,
            'Payment Amount',
            Icons.attach_money,
            TextInputType.number,
          ),
          const SizedBox(height: 16),

          _buildDropdown('Payment Method', _selectedPaymentMethod, [
            'cash',
            'easypaisa',
            'jazzcash',
          ], (val) => setState(() => _selectedPaymentMethod = val!)),
          const SizedBox(height: 32),

          // Submit Button
          SizedBox(
            height: 56,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: orangeColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: orangeColor.withValues(alpha: 0.4),
              ),
              onPressed: _isLoading ? null : _renew,
              icon: _isLoading
                  ? const SizedBox.shrink()
                  : const Icon(Icons.autorenew, size: 22),
              label: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : Text(
                      'Confirm Renewal',
                      style: GoogleFonts.barlowCondensed(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon,
    TextInputType type,
  ) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: mutedColor),
        prefixIcon: Icon(icon, color: mutedColor, size: 20),
        filled: true,
        fillColor: bgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: orangeColor, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    String value,
    List<String> items,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: cardColor,
      style: GoogleFonts.inter(color: Colors.white, fontSize: 15),
      icon: const Icon(Icons.keyboard_arrow_down, color: mutedColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: mutedColor),
        filled: true,
        fillColor: bgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item,
              child: Text(
                item[0].toUpperCase() + item.substring(1).replaceAll('_', ' '),
              ),
            ),
          )
          .toList(),
      onChanged: onChanged,
    );
  }
}
