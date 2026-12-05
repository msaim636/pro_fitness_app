import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/cupertino.dart';

import '../check_in/check_in_screen.dart';
import '../members/members_screen.dart';
import '../slots/slots_screen.dart';
import '../trainer/trainer_students_screen.dart';
import '../music_queue/music_queue_screen.dart';
import '../profile/profile_screen.dart';

class StaffDashboardScreen extends StatefulWidget {
  const StaffDashboardScreen({super.key});

  @override
  State<StaffDashboardScreen> createState() => _StaffDashboardScreenState();
}

class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  int _currentIndex = 0;
  String? _staffRole;
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
    _fetchStaffRole();
  }

  Future<void> _fetchStaffRole() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null && user.email != null) {
      try {
        final staffCodeExtracted = user.email!.split('@')[0];
        final data = await Supabase.instance.client
            .from('staff')
            .select('role')
            .eq('staff_code', staffCodeExtracted)
            .maybeSingle();
            
        if (mounted) {
          setState(() {
            _staffRole = data?['role']?.toString().toLowerCase() ?? 'staff';
            _isLoadingRole = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _staffRole = 'staff';
            _isLoadingRole = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _staffRole = 'staff';
          _isLoadingRole = false;
        });
      }
    }
  }

  void _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) context.go('/login');
  }

  Widget _buildBottomNav() {
    final isTrainer = _staffRole == 'coach';

    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      padding: const EdgeInsets.only(bottom: 16, left: 16, right: 16, top: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? Theme.of(context).cardColor
              : Colors.white,
          borderRadius: BorderRadius.circular(50),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 20,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (isTrainer)
              _navItem(0, Icons.people, Icons.people_outline, 'STUDENTS', 'members')
            else
              _navItem(0, Icons.people, Icons.people_outline, 'MEMBERS', 'members'),
              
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isSelected
        ? Color(0xFFFF5722)
        : Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;

    // Pick the right icon based on theme + selected state
    final String iconPath;
    if (isDark) {
      iconPath = isSelected
          ? 'assets/icons/${assetName}_active.png'
          : 'assets/icons/${assetName}_inactive.png';
    } else {
      iconPath = isSelected
          ? 'assets/icons/${assetName}_light_active.png'
          : 'assets/icons/${assetName}_light_inactive.png';
    }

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
            iconPath,
            width: 26,
            height: 26,
            errorBuilder: (context, error, stackTrace) => Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: color,
              size: 26,
            ),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 20 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scanButton() {
    final isSelected = _currentIndex == 1;
    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = 1);
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5722).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(Icons.qr_code_scanner, color: Colors.white, size: 22),
          ),
          const SizedBox(height: 6),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSelected ? 20 : 0,
            height: 3,
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _isLoadingRole 
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary))
          : SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _staffRole == 'coach' 
                ? const TrainerStudentsScreen() 
                : const MembersScreen(isOwner: false),
            const CheckInScreen(),
            const MusicQueueScreen(),
            const ProfileScreen(showBackButton: false),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }
}
