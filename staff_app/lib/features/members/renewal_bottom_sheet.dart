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
  final _totalFeeController = TextEditingController(text: '3000');
  final _amountController = TextEditingController(text: '3000');
  String _selectedPlan = 'monthly';
  String _selectedPaymentMethod = 'cash';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;

  static const Color yellowColor = Color(0xFFFFD54F);

  @override
  void initState() {
    super.initState();
    // Default to their previous plan type if available
    if (widget.member['plan_type'] != null) {
      _selectedPlan = widget.member['plan_type'];
    }
    _setPlanDefaultFee(_selectedPlan);
    _totalFeeController.addListener(_onFeeChanged);
    _amountController.addListener(_onFeeChanged);
  }

  @override
  void dispose() {
    _totalFeeController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onFeeChanged() {
    setState(() {});
  }

  void _setPlanDefaultFee(String plan) {
    double defaultFee = 3000;
    if (plan == 'quarterly') defaultFee = 8000;
    if (plan == 'half_yearly') defaultFee = 15000;
    if (plan == 'yearly') defaultFee = 28000;
    _totalFeeController.text = defaultFee.toInt().toString();
    _amountController.text = defaultFee.toInt().toString();
  }

  void _onPlanChanged(String newPlan) {
    setState(() {
      _selectedPlan = newPlan;
      _setPlanDefaultFee(newPlan);
    });
  }

  double get _totalFee =>
      double.tryParse(_totalFeeController.text.trim()) ?? 0.0;
  double get _paidAmount =>
      double.tryParse(_amountController.text.trim()) ?? 0.0;
  double get _dueAmount =>
      (_totalFee - _paidAmount).clamp(0.0, double.infinity);

  Future<void> _renew() async {
    final total = _totalFee;
    final paid = _paidAmount;
    final due = _dueAmount;

    if (total <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid package fee.')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await supabaseService.renewMember(
        memberId: widget.member['id'].toString(),
        currentExpiryIso: widget.member['expiry_date'],
        planType: _selectedPlan,
        amount: paid,
        totalFee: total,
        paidAmount: paid,
        dueAmount: due,
        dueDate: due > 0 ? _dueDate : null,
        paymentMethod: _selectedPaymentMethod,
        memberName: widget.member['name']?.toString(),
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
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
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
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 26,
                  letterSpacing: 1.0,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Theme.of(context).scaffoldBackgroundColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Member Info Card
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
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
                          color: Theme.of(context).colorScheme.onSurface,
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
                                : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Expiry: $expiryStr',
                            style: GoogleFonts.inter(
                              color: isExpired
                                  ? const Color(0xFFFF3B30)
                                  : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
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
          ], (val) => _onPlanChanged(val!)),
          const SizedBox(height: 16),

          _buildTextField(
            _totalFeeController,
            'Total Package Fee (Rs.)',
            Icons.receipt_long_outlined,
            TextInputType.number,
          ),
          const SizedBox(height: 16),

          _buildTextField(
            _amountController,
            'Amount Paid Now (Rs.)',
            Icons.payments_outlined,
            TextInputType.number,
          ),
          if (_dueAmount > 0) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: yellowColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: yellowColor.withValues(alpha: 0.4),
                  width: 1.2,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: yellowColor,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'PENDING DUES / BAQAYA',
                        style: GoogleFonts.barlowCondensed(
                          color: yellowColor,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Rs. ${_dueAmount.toInt()}',
                        style: GoogleFonts.inter(
                          color: yellowColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _dueDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                        builder: (context, child) {
                          return Theme(
                            data: ThemeData.dark().copyWith(
                              colorScheme: ColorScheme.dark(
                                primary: const Color(0xFFFF5722),
                                surface: Theme.of(context).cardColor,
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );
                      if (picked != null) {
                        setState(() => _dueDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_month_outlined,
                            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Due Promise Date: ${_dueDate.toLocal().toString().split(' ')[0]}',
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.edit,
                            color: Color(0xFFFF5722),
                            size: 16,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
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
                backgroundColor: const Color(0xFFFF5722),
                foregroundColor: Theme.of(context).colorScheme.onSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: const Color(0xFFFF5722).withValues(alpha: 0.4),
              ),
              onPressed: _isLoading ? null : _renew,
              icon: _isLoading
                  ? const SizedBox.shrink()
                  : const Icon(Icons.autorenew, size: 22),
              label: _isLoading
                  ? SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onSurface,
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
      style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
        prefixIcon: Icon(icon, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 20),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFFFF5722), width: 1.5),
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
      dropdownColor: Theme.of(context).cardColor,
      style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
      icon: Icon(Icons.keyboard_arrow_down, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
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