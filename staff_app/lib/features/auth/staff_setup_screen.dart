import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../services/supabase_service.dart';

class StaffSetupScreen extends StatefulWidget {
  const StaffSetupScreen({super.key});

  @override
  State<StaffSetupScreen> createState() => _StaffSetupScreenState();
}

class _StaffSetupScreenState extends State<StaffSetupScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _setupAccount() async {
    final staffCode = _phoneController.text.trim();
    final password = _passwordController.text;
    final confirm = _confirmPasswordController.text;

    if (staffCode.isEmpty || password.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (password != confirm) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      await SupabaseService().claimMemberAccount(staffCode, password);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account setup successful! Logging in...'),
          ),
        );
        // Navigate to member dashboard
        final role = await SupabaseService().getUserRole();
        if (!mounted) return;
        if (role == 'staff') {
          context.go('/staff_dashboard');
        } else {
          context.go('/member_dashboard');
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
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
              onTap: () => context.pop(),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Theme.of(context).appBarTheme.foregroundColor,
                  size: 20,
                ),
              ),
            ),
          ),
          title: Text(
            'SET UP ACCOUNT',
            style: GoogleFonts.bebasNeue(
              color: Theme.of(context).appBarTheme.foregroundColor,
              fontSize: 28,
              letterSpacing: 1.0,
            ),
          ),
          centerTitle: false,
        ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              
              Text(
                'Enter your 6-digit Registration Code to claim your account and set a password.',
                style: GoogleFonts.inter(
                  color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 48),

              TextField(
                controller: _phoneController,
                style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface),
                keyboardType: TextInputType.text,
                decoration: InputDecoration(
                  hintText: '6-Digit Staff Code (e.g. 123456)',
                  hintStyle: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13.0),
                    child: Image.asset(
                      'assets/icons/user_icon.png',
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface),
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'New Password',
                  hintStyle: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13.0),
                    child: Image.asset(
                      'assets/icons/lock_icon.png',
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                  suffixIcon: IconButton(
                    icon: Image.asset(
                      _obscurePassword
                          ? 'assets/icons/eye_off.png'
                          : 'assets/icons/eye_on.png',
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _confirmPasswordController,
                style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface),
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Confirm Password',
                  hintStyle: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                  prefixIcon: Padding(
                    padding: const EdgeInsets.all(13.0),
                    child: Image.asset(
                      'assets/icons/lock_icon.png',
                      width: 20,
                      height: 20,
                      fit: BoxFit.contain,
                    ),
                  ),
                  filled: true,
                  fillColor: Theme.of(context).cardColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 48),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _setupAccount,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5722),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? CircularProgressIndicator(color: Theme.of(context).colorScheme.onSurface)
                      : Text(
                          'Setup & Login',
                          style: GoogleFonts.bebasNeue(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontSize: 24,
                            letterSpacing: 1.2,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
