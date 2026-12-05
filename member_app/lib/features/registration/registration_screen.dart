import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../services/supabase_service.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _totalFeeController = TextEditingController(text: '3000');
  final _amountController = TextEditingController(text: '3000');

  String _selectedGender = 'male';
  String _selectedPlan = 'monthly';
  String _selectedPaymentMethod = 'cash';
  DateTime _dueDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;

  // Colors based on Staff Design tokens
  static const Color borderColor = Color(0xFF2C2C2E);
  static const Color yellowColor = Color(0xFFFFD54F);

  @override
  void initState() {
    super.initState();
    _totalFeeController.addListener(_onFeeChanged);
    _amountController.addListener(_onFeeChanged);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _totalFeeController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _onFeeChanged() {
    setState(() {});
  }

  void _onPlanChanged(String newPlan) {
    setState(() {
      _selectedPlan = newPlan;
      double defaultFee = 3000;
      if (newPlan == 'quarterly') defaultFee = 8000;
      if (newPlan == 'half_yearly') defaultFee = 15000;
      if (newPlan == 'yearly') defaultFee = 28000;
      _totalFeeController.text = defaultFee.toInt().toString();
      _amountController.text = defaultFee.toInt().toString();
    });
  }

  double get _totalFee =>
      double.tryParse(_totalFeeController.text.trim()) ?? 0.0;
  double get _paidAmount =>
      double.tryParse(_amountController.text.trim()) ?? 0.0;
  double get _dueAmount =>
      (_totalFee - _paidAmount).clamp(0.0, double.infinity);

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final total = _totalFee;
      final paid = _paidAmount;
      final due = _dueAmount;

      final memberCode = await supabaseService.registerMember(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        gender: _selectedGender,
        planType: _selectedPlan,
        amount: paid,
        totalFee: total,
        paidAmount: paid,
        dueAmount: due,
        dueDate: due > 0 ? _dueDate : null,
        paymentMethod: _selectedPaymentMethod,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Member registered successfully!'),
          backgroundColor: Color(0xFFA8E063),
        ),
      );

      final memberData = {
        'memberCode': memberCode,
        'name': _nameController.text.trim(),
        'phone': _phoneController.text.trim(),
        'plan': _selectedPlan,
        'amount': paid.toInt().toString(),
        'due': due.toInt().toString(),
      };

      _nameController.clear();
      _phoneController.clear();
      _totalFeeController.text = '3000';
      _amountController.text = '3000';

      context.push('/qr_success', extra: memberData);
    } catch (e) {
      if (!mounted) return;

      String errorMessage = 'Error: $e';
      if (e.toString().contains('23505') ||
          e.toString().contains('members_phone_key')) {
        errorMessage = 'A member with this phone number is already registered.';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: const Color(0xFFFF3B30),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 8.0, bottom: 8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                color: Theme.of(context).colorScheme.onSurface,
                size: 20,
              ),
            ),
          ),
        ),
        title: Text(
          'ADD NEW MEMBER',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 28,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PERSONAL DETAILS',
                      style: TextStyle(
                        color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                        fontSize: 11,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      _nameController,
                      'Full Name',
                      Icons.person_outline,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      _phoneController,
                      'Phone Number (Optional)',
                      Icons.phone_outlined,
                      keyboardType: TextInputType.phone,
                      isRequired: false,
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown('Gender', _selectedGender, [
                      'male',
                      'female',
                    ], (val) => setState(() => _selectedGender = val!)),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Divider(color: borderColor, height: 1),
                    ),

                    Text(
                      'MEMBERSHIP PLAN',
                      style: TextStyle(
                        color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                        fontSize: 11,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildDropdown('Plan Type', _selectedPlan, [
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
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(
                      _amountController,
                      'Amount Paid Now (Rs.)',
                      Icons.payments_outlined,
                      keyboardType: TextInputType.number,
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
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5722),
                          foregroundColor: Theme.of(context).colorScheme.onSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                          shadowColor: const Color(0xFFFF5722).withValues(alpha: 0.5),
                        ),
                        onPressed: _isLoading ? null : _submitForm,
                        child: _isLoading
                            ? SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                'Complete Registration',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    bool isRequired = true,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
        prefixIcon: Icon(icon, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 20),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF5722), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
      validator: (value) => (isRequired && value!.isEmpty) ? 'Required' : null,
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
      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
      icon: Icon(Icons.keyboard_arrow_down, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
        filled: true,
        fillColor: Theme.of(context).scaffoldBackgroundColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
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