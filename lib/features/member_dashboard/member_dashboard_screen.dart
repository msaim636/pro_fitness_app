import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

class MemberDashboardScreen extends StatefulWidget {
  const MemberDashboardScreen({super.key});

  @override
  State<MemberDashboardScreen> createState() => _MemberDashboardScreenState();
}

class _MemberDashboardScreenState extends State<MemberDashboardScreen> {
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);
  static const Color greenColor = Color(0xFFA8E063);

  Map<String, dynamic>? _profile;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await SupabaseService().getMemberProfile();
      
      final expiryStr = profile['expiry_date'];
      if (expiryStr != null) {
        final expiry = DateTime.tryParse(expiryStr.toString());
        if (expiry != null) {
          final now = DateTime.now();
          final today = DateTime(now.year, now.month, now.day);
          final expiryDate = DateTime(expiry.year, expiry.month, expiry.day);
          
          if (expiryDate.isBefore(today)) {
             if (mounted) {
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please renew your membership and then login.'), backgroundColor: Colors.red));
             }
             await _logout();
             return;
          }
        }
      }

      if (mounted) {
        setState(() {
          _profile = profile;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        // If profile not found, maybe they were deleted
        if (e.toString().contains('PGRST116')) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Your account has been removed. Please contact the gym owner.')));
          _logout();
        } else {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading profile: $e')));
        }
      }
    }
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) context.go('/login');
  }

  void _showMyQRCode(String memberCode) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: orangeColor.withValues(alpha: 0.3), width: 2),
            boxShadow: [
              BoxShadow(color: orangeColor.withValues(alpha: 0.2), blurRadius: 30, spreadRadius: -5),
            ]
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('MY ACCESS PASS', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 32, letterSpacing: 1.5)),
              const SizedBox(height: 8),
              Text('Scan this at the reception', style: GoogleFonts.inter(color: mutedColor, fontSize: 14)),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: QrImageView(
                  data: memberCode,
                  version: QrVersions.auto,
                  size: 220.0,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 32),
              Text(memberCode, style: GoogleFonts.inter(color: orangeColor, fontSize: 18, fontWeight: FontWeight.bold, letterSpacing: 2.0)),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('CLOSE', style: GoogleFonts.inter(color: mutedColor, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(backgroundColor: bgColor, body: Center(child: CircularProgressIndicator(color: orangeColor)));
    }

    if (_profile == null) {
      return Scaffold(
        backgroundColor: bgColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: orangeColor, size: 64),
              const SizedBox(height: 16),
              Text('Could not load profile', style: GoogleFonts.inter(color: Colors.white, fontSize: 18)),
              const SizedBox(height: 24),
              TextButton.icon(
                icon: const Icon(Icons.logout, color: orangeColor),
                onPressed: _logout, 
                label: Text('Logout', style: GoogleFonts.inter(color: orangeColor, fontWeight: FontWeight.bold))
              ),
            ],
          ),
        ),
      );
    }

    final name = _profile!['name'] ?? 'Member';
    final plan = _profile!['plan_type'] ?? 'Monthly';
    final memberCode = _profile!['member_code'] ?? '';
    final expiryStr = _profile!['expiry_date'];
    final expiry = expiryStr != null ? DateTime.tryParse(expiryStr.toString()) : null;
    final daysLeft = expiry != null ? expiry.difference(DateTime.now()).inDays : 0;
    
    final bool isExpired = daysLeft <= 0;
    
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        elevation: 0,
        title: Text('PRO FITNESS', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 28, letterSpacing: 1.5)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white54),
            onPressed: _logout,
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // User Greeting Profile Row
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: cardColor,
                    child: Text(
                      name.toString().substring(0, 1).toUpperCase(),
                      style: GoogleFonts.bebasNeue(color: orangeColor, fontSize: 32),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Welcome back,', style: GoogleFonts.inter(color: mutedColor, fontSize: 14)),
                        Text(name.toString().toUpperCase(), style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 32, letterSpacing: 1.0)),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _showMyQRCode(memberCode),
                    icon: const Icon(Icons.qr_code_scanner, color: orangeColor, size: 32),
                    tooltip: 'My QR Code',
                  ),
                ],
              ),
              const SizedBox(height: 32),
              
              // Big Neon Membership Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isExpired 
                      ? [const Color(0xFF3A0000), cardColor]
                      : [const Color(0xFF2A1100), cardColor],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: isExpired ? Colors.red.withValues(alpha: 0.3) : orangeColor.withValues(alpha: 0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: isExpired ? Colors.red.withValues(alpha: 0.1) : orangeColor.withValues(alpha: 0.1),
                      blurRadius: 20,
                      spreadRadius: -5,
                    )
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isExpired ? Colors.red.withValues(alpha: 0.2) : orangeColor.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            isExpired ? 'EXPIRED' : 'ACTIVE',
                            style: GoogleFonts.inter(
                              color: isExpired ? Colors.redAccent : orangeColor, 
                              fontSize: 12, 
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.0
                            ),
                          ),
                        ),
                        Icon(Icons.fitness_center, color: Colors.white.withValues(alpha: 0.2), size: 28),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Text('MEMBERSHIP PLAN', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12, letterSpacing: 1.5)),
                    Text(plan.toString().toUpperCase(), style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 36, letterSpacing: 1.0)),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('EXPIRES ON', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12, letterSpacing: 1.0)),
                            const SizedBox(height: 4),
                            Text(
                              expiry != null ? DateFormat('MMM dd, yyyy').format(expiry) : 'N/A', 
                              style: GoogleFonts.inter(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('DAYS LEFT', style: GoogleFonts.inter(color: Colors.white54, fontSize: 12, letterSpacing: 1.0)),
                            const SizedBox(height: 4),
                            Text(
                              daysLeft > 0 ? daysLeft.toString() : '0', 
                              style: GoogleFonts.bebasNeue(
                                color: isExpired ? Colors.redAccent : greenColor, 
                                fontSize: 28, 
                                letterSpacing: 1.0
                              )
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              
              Text('QUICK ACTIONS', style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 24, letterSpacing: 1.2)),
              const SizedBox(height: 16),
              
              // Action Grid
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  _buildActionCard(
                    context: context,
                    icon: Icons.calendar_month,
                    title: 'Book Slots',
                    subtitle: 'Reserve your time',
                    color: const Color(0xFF4A90E2),
                    onTap: () => context.push('/slots'),
                  ),
                  _buildActionCard(
                    context: context,
                    icon: Icons.qr_code,
                    title: 'My Access',
                    subtitle: 'Show QR Code',
                    color: orangeColor,
                    onTap: () => _showMyQRCode(memberCode),
                  ),
                  _buildActionCard(
                    context: context,
                    icon: Icons.monitor_weight_outlined,
                    title: 'Diet Plan',
                    subtitle: 'Coming soon',
                    color: greenColor,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feature coming soon!')));
                    },
                  ),
                  _buildActionCard(
                    context: context,
                    icon: Icons.trending_up,
                    title: 'Progress',
                    subtitle: 'Coming soon',
                    color: const Color(0xFF9B51E0),
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feature coming soon!')));
                    },
                  ),
                ],
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildActionCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const Spacer(),
            Text(title, style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 20, letterSpacing: 1.0)),
            const SizedBox(height: 4),
            Text(subtitle, style: GoogleFonts.inter(color: mutedColor, fontSize: 12)),
          ],
        ),
      ),
    );
  }
}
