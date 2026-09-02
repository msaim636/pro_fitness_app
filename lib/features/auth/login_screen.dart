import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailPhoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _isMemberLogin = false; // toggle between owner and member

  Future<void> _login() async {
    final emailPhone = _emailPhoneController.text.trim();
    final password = _passwordController.text;

    if (emailPhone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    setState(() => _isLoading = true);
    try {
      if (_isMemberLogin) {
        await SupabaseService().loginMember(emailPhone, password);
      } else {
        await Supabase.instance.client.auth.signInWithPassword(
          email: emailPhone,
          password: password,
        );
      }

      // Determine role after login
      final role = await SupabaseService().getUserRole();
      if (mounted) {
        if (role == 'member') {
          context.go('/member_dashboard');
        } else {
          context.go('/');
        }
      }
    } on AuthException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    } catch (e) {
      if (mounted) {
        String msg = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(msg)));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailPhoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 48),
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5722).withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.fitness_center,
                    size: 64,
                    color: Color(0xFFFF5722),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Text(
                'WELCOME BACK',
                textAlign: TextAlign.center,
                style: GoogleFonts.bebasNeue(
                  color: Colors.white,
                  fontSize: 42,
                  letterSpacing: 1.5,
                ),
              ),
              Text(
                _isMemberLogin
                    ? 'Login with your 6-digit Code'
                    : 'Login to manage your fitness studio',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: const Color(0xFF8E8E93),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),

              // Role Toggle
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isMemberLogin = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: !_isMemberLogin
                              ? const Color(0xFFFF5722)
                              : const Color(0xFF1C1C1E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Owner',
                          style: TextStyle(
                            color: !_isMemberLogin
                                ? Colors.white
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _isMemberLogin = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _isMemberLogin
                              ? const Color(0xFFFF5722)
                              : const Color(0xFF1C1C1E),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          'Member',
                          style: TextStyle(
                            color: _isMemberLogin
                                ? Colors.white
                                : Colors.white54,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              TextField(
                controller: _emailPhoneController,
                style: GoogleFonts.inter(color: Colors.white),
                keyboardType: _isMemberLogin
                    ? TextInputType.text
                    : TextInputType.emailAddress,
                decoration: InputDecoration(
                  hintText: _isMemberLogin
                      ? '6-digit Registration Code'
                      : 'Email Address',
                  hintStyle: GoogleFonts.inter(color: const Color(0xFF8E8E93)),
                  prefixIcon: Icon(
                    _isMemberLogin ? Icons.badge : Icons.email_outlined,
                    color: const Color(0xFF8E8E93),
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1C1C1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                style: GoogleFonts.inter(color: Colors.white),
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  hintText: 'Password',
                  hintStyle: GoogleFonts.inter(color: const Color(0xFF8E8E93)),
                  prefixIcon: const Icon(
                    Icons.lock_outline,
                    color: Color(0xFF8E8E93),
                  ),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                      color: const Color(0xFF8E8E93),
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                  filled: true,
                  fillColor: const Color(0xFF1C1C1E),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                height: 56,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5722),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          'Login',
                          style: GoogleFonts.bebasNeue(
                            color: Colors.white,
                            fontSize: 24,
                            letterSpacing: 1.2,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 24),
              if (_isMemberLogin)
                TextButton(
                  onPressed: () => context.push('/member_setup'),
                  child: const Text(
                    'First time? Set up your password',
                    style: TextStyle(color: Color(0xFFFF5722)),
                  ),
                )
              else
                TextButton(
                  onPressed: () => context.push('/register'),
                  child: Text(
                    'Don\'t have an account? Register',
                    style: GoogleFonts.inter(color: const Color(0xFF8E8E93)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
