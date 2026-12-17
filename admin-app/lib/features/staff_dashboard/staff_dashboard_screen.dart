import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/cupertino.dart';

import '../check_in/check_in_screen.dart';
import '../members/members_screen.dart';
import '../music_queue/music_queue_screen.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  int _currentIndex = 0;

  void _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) context.go('/login');
  }

  Widget _buildBottomNav() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _navItem(
              0,
              Icons.people,
              Icons.people_outline,
              'Members',
              'members',
            ),
            _scanButton(),
            _navItem(
              2,
              Icons.queue_music,
              Icons.queue_music_outlined,
              'Music',
              'music',
            ),
            _navItem(
              3,
              CupertinoIcons.gear_alt_fill,
              CupertinoIcons.gear_alt,
              'Settings',
              'settings',
            ),
          ],
        ),
      ),
    );
  }

  Widget _navItem(
    int index,
    IconData selectedIcon,
    IconData unselectedIcon,
    String label,
    String assetName,
  ) {
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? const Color(0xFFFF5722)
        : const Color(0xFF8E8E93);

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            isSelected
                ? 'assets/icons/\${assetName}_active.png'
                : 'assets/icons/\${assetName}_inactive.png',
            width: 24,
            height: 24,
            errorBuilder: (context, error, stackTrace) => Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: color,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected ? const Color(0xFFFF5722) : Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scanButton() {
    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = 1);
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFFF5722),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF5722).withValues(alpha: 0.4),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 28),
      ),
    );
  }

  Widget _buildSettings() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            CupertinoIcons.person_circle,
            size: 80,
            color: Color(0xFF8E8E93),
          ),
          const SizedBox(height: 24),
          Text(
            'STAFF ACCOUNT',
            style: GoogleFonts.bebasNeue(
              color: Colors.white,
              fontSize: 32,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 40),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF5722),
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            onPressed: _logout,
            icon: const Icon(Icons.logout, color: Colors.white),
            label: Text(
              'LOGOUT',
              style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            const MembersScreen(isOwner: false),
            const CheckInScreen(),
            const MusicQueueScreen(),
            _buildSettings(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
}
