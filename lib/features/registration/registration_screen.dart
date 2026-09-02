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
  final _amountController = TextEditingController();

  String _selectedGender = 'male';
  String _selectedPlan = 'monthly';
  String _selectedPaymentMethod = 'cash';
  bool _isLoading = false;

  // Colors based on Staff Design tokens
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);
  static const Color borderColor = Color(0xFF2C2C2E);

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final memberCode = await supabaseService.registerMember(
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        gender: _selectedGender,
        planType: _selectedPlan,
        amount: double.parse(_amountController.text.trim()),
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
        'amount': _amountController.text.trim(),
      };

      _nameController.clear();
      _phoneController.clear();
      _amountController.clear();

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
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          'ADD NEW MEMBER',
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(20),
              ),
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'PERSONAL DETAILS',
                      style: TextStyle(
                        color: mutedColor,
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

                    const Text(
                      'MEMBERSHIP PLAN',
                      style: TextStyle(
                        color: mutedColor,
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
                    ], (val) => setState(() => _selectedPlan = val!)),
                    const SizedBox(height: 16),
                    _buildTextField(
                      _amountController,
                      'Payment Amount',
                      Icons.attach_money,
                      keyboardType: TextInputType.number,
                    ),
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
                          backgroundColor: orangeColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 4,
                          shadowColor: orangeColor.withValues(alpha: 0.5),
                        ),
                        onPressed: _isLoading ? null : _submitForm,
                        child: _isLoading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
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
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: mutedColor),
        prefixIcon: Icon(icon, color: mutedColor, size: 20),
        filled: true,
        fillColor: bgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: orangeColor, width: 1.5),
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
      dropdownColor: cardColor,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      icon: const Icon(Icons.keyboard_arrow_down, color: mutedColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: mutedColor),
        filled: true,
        fillColor: bgColor,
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
