import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/cupertino.dart';

import '../../services/supabase_service.dart';

import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../member_slot_booking/member_slot_booking_screen.dart';

class MemberDashboardScreen extends StatefulWidget {
  const MemberDashboardScreen({super.key});

  @override
  State<MemberDashboardScreen> createState() => _MemberDashboardScreenState();
}

class _MemberDashboardScreenState extends State<MemberDashboardScreen> {
  static const Color greenColor = Color(0xFFA8E063);

  Map<String, dynamic>? _profile;
  Map<String, dynamic>? _nowPlaying;
  List<Map<String, dynamic>> _announcements = [];
  bool _isLoading = true;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await SupabaseService().getMemberProfile();
      final gymId = profile['user_id'];
      if (gymId != null) {
        _nowPlaying = await SupabaseService().getNowPlaying(gymId);
      }

      try {
        _announcements =
            await SupabaseService().getAnnouncements(activeOnly: true);
      } catch (_) {}

      final expiryStr = profile['expiry_date'];
      if (expiryStr != null) {
        final expiry = DateTime.tryParse(expiryStr.toString());
        if (expiry != null) {
          final now = DateTime.now();
          final daysLeft = expiry.difference(now).inDays;
          if (daysLeft < 0) {
            await Supabase.instance.client.auth.signOut();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Membership Expired! Please contact gym owner.',
                  ),
                  backgroundColor: Colors.red,
                ),
              );
              context.go('/login');
              return;
            }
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _logout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) context.go('/login');
  }

  void _showMyQRCode(String memberCode) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFFFF5722).withValues(alpha: 0.3),
              width: 2,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFFFF5722).withValues(alpha: 0.2),
                blurRadius: 30,
                spreadRadius: -5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MY ACCESS PASS',
                style: GoogleFonts.bebasNeue(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 32,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Scan this at the reception',
                style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), fontSize: 14),
              ),
              const SizedBox(height: 32),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: QrImageView(
                  data: memberCode,
                  version: QrVersions.auto,
                  size: 200.0,
                  backgroundColor: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                memberCode,
                style: GoogleFonts.bebasNeue(
                  color: const Color(0xFFFF5722),
                  fontSize: 28,
                  letterSpacing: 2.0,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).cardColor,
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                    side: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text('CLOSE'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakCard(int streak) {
    final badge = badgeForStreak(streak);
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0x26000000),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.local_fire_department,
              color: Color(0xFFFF5722),
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  streak > 0 ? '\${streak}-DAY STREAK' : 'START YOUR STREAK',
                  style: GoogleFonts.bebasNeue(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 24,
                    letterSpacing: 1.0,
                  ),
                ),
                if (streak == 0)
                  Text(
                    'Check in today to start your streak',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
                  )
                else if (badge != null)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF5722).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      badge,
                      style: const TextStyle(
                        color: Color(0xFFFF5722),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                else
                  Text(
                    'Keep it up!',
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54), fontSize: 13),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeTab(
    String name,
    String plan,
    String memberCode,
    DateTime? expiry,
    int daysLeft,
    bool isExpired,
  ) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Image.asset(
                  'assets/logo.png',
                  height: 40,
                  errorBuilder: (context, error, stackTrace) => const Icon(
                    Icons.fitness_center,
                    color: Color(0xFFFF5722),
                    size: 40,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Now Playing Card
            if (_nowPlaying != null) ...[
              GestureDetector(
                onTap: () => context.push(
                  '/music_requests',
                  extra: _profile?['user_id'],
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFFF5722).withValues(alpha: 0.8),
                        const Color(0xFFFF5722).withValues(alpha: 0.4),
                      ],
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.music_note,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'NOW PLAYING 🎶',
                              style: GoogleFonts.bebasNeue(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                                letterSpacing: 1.0,
                              ),
                            ),
                            Text(
                              _nowPlaying!['song_title'] ?? '',
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (_nowPlaying!['artist'] != null)
                              Text(
                                _nowPlaying!['artist'],
                                style: GoogleFonts.inter(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70),
                                  fontSize: 14,
                                ),
                              ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              GestureDetector(
                onTap: () => context.push(
                  '/music_requests',
                  extra: _profile?['user_id'],
                ),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: const Color(0xFFFF5722).withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.queue_music, color: Color(0xFFFF5722)),
                          const SizedBox(width: 12),
                          Text(
                            'Gym Music Requests',
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.arrow_forward_ios,
                        color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Gym Notice Board Banner
            if (_announcements.isNotEmpty)
              _buildNoticeBanner(_announcements.first),

            // Pending Member Due Alert (if any)
            if (((_profile?['due_amount'] ?? 0) as num) > 0)
              _buildMemberDueAlert(
                ((_profile!['due_amount']) as num).toDouble(),
              ),

            // User Greeting Profile Row
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).cardColor,
                  child: Text(
                    name.toString().substring(0, 1).toUpperCase(),
                    style: GoogleFonts.bebasNeue(
                      color: const Color(0xFFFF5722),
                      fontSize: 32,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back,',
                        style: GoogleFonts.inter(
                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        name.toString().toUpperCase(),
                        style: GoogleFonts.bebasNeue(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 32,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            _buildStreakCard(_profile!['current_streak'] ?? 0),

            // Membership Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isExpired
                      ? [Color(0xFF3A0000), Theme.of(context).cardColor]
                      : [Color(0xFF2A1100), Theme.of(context).cardColor],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isExpired
                      ? Colors.red.withValues(alpha: 0.3)
                      : const Color(0xFFFF5722).withValues(alpha: 0.3),
                ),
                boxShadow: [
                  BoxShadow(
                    color: isExpired
                        ? Colors.red.withValues(alpha: 0.1)
                        : const Color(0xFFFF5722).withValues(alpha: 0.1),
                    blurRadius: 20,
                    spreadRadius: -5,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isExpired
                              ? Colors.red.withValues(alpha: 0.2)
                              : const Color(0xFFFF5722).withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          isExpired ? 'EXPIRED' : 'ACTIVE',
                          style: GoogleFonts.inter(
                            color: isExpired ? Colors.redAccent : const Color(0xFFFF5722),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.fitness_center,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2),
                        size: 28,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'MEMBERSHIP PLAN',
                    style: GoogleFonts.inter(
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                      fontSize: 12,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    plan.toString().toUpperCase(),
                    style: GoogleFonts.bebasNeue(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 36,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'EXPIRES ON',
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                              fontSize: 12,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            expiry != null
                                ? DateFormat('MMM dd, yyyy').format(expiry)
                                : 'N/A',
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'DAYS LEFT',
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
                              fontSize: 12,
                              letterSpacing: 1.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            daysLeft > 0 ? daysLeft.toString() : '0',
                            style: GoogleFonts.bebasNeue(
                              color: isExpired ? Colors.redAccent : greenColor,
                              fontSize: 28,
                              letterSpacing: 1.0,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildTrainerTab() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sports,
            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.2),
            size: 80,
          ),
          const SizedBox(height: 16),
          Text(
            'TRAINER',
            style: GoogleFonts.bebasNeue(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 32,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Trainer features coming soon.',
            style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav() {
    final isFemale =
        _profile?['gender'] == 'female' || _profile?['gender'] == 'Female';

    return Container(
      padding: EdgeInsets.only(bottom: 24, top: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _navItem(
            0,
            CupertinoIcons.house_fill,
            CupertinoIcons.house,
            'Home',
            'home',
          ),
          _navItem(1, Icons.people, Icons.people_outline, 'Trainer', 'members'),
          _scanButton(),
          if (isFemale)
            _navItem(
              2,
              Icons.calendar_month,
              Icons.calendar_today_outlined,
              'Slots',
              'slots',
            ),
        ],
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
        ? Color(0xFFFF5722)
        : Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;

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
              color: isSelected ? Color(0xFFFF5722) : Theme.of(context).colorScheme.onSurface,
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
        if (_profile != null && _profile!['member_code'] != null) {
          _showMyQRCode(_profile!['member_code']);
        }
      },
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFFFF5722),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFFF5722).withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(Icons.qr_code_scanner, color: Theme.of(context).colorScheme.onSurface, size: 28),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(child: CircularProgressIndicator(color: const Color(0xFFFF5722))),
      );
    }

    if (_profile == null) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFFF5722), size: 64),
              const SizedBox(height: 16),
              Text(
                'Could not load profile',
                style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface, fontSize: 18),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5722),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _logout,
                icon: Icon(Icons.logout, color: Theme.of(context).colorScheme.onSurface, size: 24),
                label: Text(
                  'LOGOUT',
                  style: GoogleFonts.bebasNeue(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 24,
                    letterSpacing: 1.0,
                  ),
                ),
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
    final expiry = expiryStr != null
        ? DateTime.tryParse(expiryStr.toString())
        : null;
    final daysLeft = expiry != null
        ? expiry.difference(DateTime.now()).inDays
        : 0;

    final bool isExpired = daysLeft <= 0;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildHomeTab(name, plan, memberCode, expiry, daysLeft, isExpired),
            _buildTrainerTab(),
            const MemberSlotBookingScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildNoticeBanner(Map<String, dynamic> notice) {
    final title = notice['title'] ?? 'Notice';
    final message = notice['message'] ?? '';
    final category = (notice['category'] ?? 'General').toString();

    Color catColor = const Color(0xFFFF5722);
    if (category.toLowerCase() == 'urgent') catColor = const Color(0xFFFF3B30);
    if (category.toLowerCase() == 'holiday') catColor = const Color(0xFFFFD54F);
    if (category.toLowerCase() == 'facility') catColor = const Color(0xFF00E5FF);
    if (category.toLowerCase() == 'event') catColor = const Color(0xFFBD00FF);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: catColor.withValues(alpha: 0.4),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: catColor.withValues(alpha: 0.15),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: catColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.campaign, size: 14, color: catColor),
                    const SizedBox(width: 4),
                    Text(
                      category.toUpperCase(),
                      style: GoogleFonts.inter(
                        color: catColor,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'GYM NOTICE',
                style: GoogleFonts.barlowCondensed(
                  color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: GoogleFonts.inter(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: GoogleFonts.inter(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
              fontSize: 13,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberDueAlert(double due) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 24),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFD54F).withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: Color(0xFFFFD54F),
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PENDING DUES: Rs. ${due.toInt()}',
                  style: GoogleFonts.barlowCondensed(
                    color: const Color(0xFFFFD54F),
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  'Please clear your remaining balance at the gym reception.',
                  style: GoogleFonts.inter(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}