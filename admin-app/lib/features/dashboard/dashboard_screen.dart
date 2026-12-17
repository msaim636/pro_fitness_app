import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../widgets/skeleton.dart';
import '../../services/supabase_service.dart';
import '../members/members_screen.dart';
import '../check_in/check_in_screen.dart';
import '../slots/slots_screen.dart';
import '../analytics/analytics_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  final GlobalKey<HomeViewState> _homeKey = GlobalKey();

  void goToHome() {
    setState(() {
      _currentIndex = 0;
      _homeKey.currentState?.loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: SafeArea(
        child: IndexedStack(
          index: _currentIndex,
          children: [
            HomeView(
              key: _homeKey,
              onNavigateToMembers: () => setState(() => _currentIndex = 1),
            ),
            const MembersScreen(),
            const CheckInScreen(),
            const SlotsScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFF1C1C1E),
          border: Border(
            top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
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
            ),
            _navItem(1, Icons.people, Icons.people_outline, 'Members'),
            _scanButton(),
            _navItem(
              3,
              Icons.calendar_month,
              Icons.calendar_today_outlined,
              'Slots',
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
  ) {
    final compact = MediaQuery.sizeOf(context).width < 360;
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? const Color(0xFFFF5722)
        : const Color(0xFF8E8E93);

    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
          if (index == 0) _homeKey.currentState?.loadData();
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (index == 0)
            Image.asset(
              isSelected
                  ? 'assets/icons/home_active.png'
                  : 'assets/icons/home_inactive.png',
              width: compact ? 21 : 24,
              height: compact ? 21 : 24,
            )
          else if (index == 1)
            Image.asset(
              isSelected
                  ? 'assets/icons/members_active.png'
                  : 'assets/icons/members_inactive.png',
              width: compact ? 21 : 24,
              height: compact ? 21 : 24,
            )
          else if (index == 3)
            Image.asset(
              isSelected
                  ? 'assets/icons/slots_active.png'
                  : 'assets/icons/slots_inactive.png',
              width: compact ? 21 : 24,
              height: compact ? 21 : 24,
            )
          else
            Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: color,
              size: compact ? 21 : 24,
            ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected ? const Color(0xFFFF5722) : Colors.white,
              fontSize: compact ? 9 : 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _scanButton() {
    final size = MediaQuery.sizeOf(context).width < 360 ? 48.0 : 56.0;
    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = 2);
      },
      child: Container(
        width: size,
        height: size,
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
        child: Icon(
          Icons.qr_code_scanner,
          color: Colors.white,
          size: size < 56 ? 24 : 28,
        ),
      ),
    );
  }
}

class HomeView extends StatefulWidget {
  final VoidCallback onNavigateToMembers;
  const HomeView({super.key, required this.onNavigateToMembers});
  @override
  State<HomeView> createState() => HomeViewState();
}

class HomeViewState extends State<HomeView> {
  bool _isLoading = true;
  Map<String, dynamic> _stats = {
    'total_active': 0,
    'total_expired': 0,
    'check_ins_today': 0,
    'total_members': 0,
    'revenue': 0,
    'renewals_percent': 85.0,
  };
  List<int> _weeklyData = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    try {
      final stats = await supabaseService.getDashboardStats().timeout(
        const Duration(seconds: 10),
      );
      final weekly = await supabaseService.getWeeklyCheckins().timeout(
        const Duration(seconds: 10),
      );
      if (mounted) {
        setState(() {
          _stats = stats;
          _weeklyData = weekly;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        debugPrint('Dashboard Load Error: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not load dashboard data: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const DashboardSkeleton();
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 900),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeSlideIn(index: 0, child: _buildHeader()),
              if ((_stats['total_expired'] ?? 0) > 0) ...[
                const SizedBox(height: 16),
                FadeSlideIn(index: 1, child: _buildExpiryNotice()),
              ],
              const SizedBox(height: 20),
              FadeSlideIn(index: 2, child: _buildOverviewCard()),
              const SizedBox(height: 16),
              SizedBox(
                height: 220,
                child: FadeSlideIn(index: 3, child: _buildChartCard()),
              ),
              const SizedBox(height: 16),
              FadeSlideIn(index: 4, child: _buildTotalActiveCard()),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpiryNotice() {
    final expiredCount = _stats['total_expired'] as int? ?? 0;
    return Material(
      color: const Color(0xFF35191B),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: widget.onNavigateToMembers,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFFF3B30).withValues(alpha: 0.5),
            ),
          ),
          child: Row(
            children: [
              const Icon(Icons.notifications_active, color: Color(0xFFFF5A52)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$expiredCount ${expiredCount == 1 ? 'membership has' : 'memberships have'} expired. Tap to review.',
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: Color(0xFFFF5A52)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final fullName =
        Supabase.instance.client.auth.currentUser?.userMetadata?['full_name']
            as String?;
    final firstName = fullName != null && fullName.isNotEmpty
        ? fullName.split(' ').first
        : 'Admin';
    final firstLetter = firstName.isNotEmpty ? firstName[0].toUpperCase() : 'A';

    return Row(
      children: [
        GestureDetector(
          onTap: () => context.push('/profile'),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFFF5722), width: 2),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFFF5722).withValues(alpha: 0.2),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Text(
                firstLetter,
                style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 28),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'WELCOME BACK,',
              style: GoogleFonts.inter(
                color: const Color(0xFFFF5722),
                fontSize: 12,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.0,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              firstName.toUpperCase(),
              style: GoogleFonts.bebasNeue(
                color: Colors.white,
                fontSize: 26,
                letterSpacing: 1.0,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOverviewCard() {
    final int checkIns = _stats['check_ins_today'] ?? 0;
    // Capacity should be total active members, fallback to 1 to avoid division by zero
    final int maxCapacity =
        (_stats['total_active'] != null && _stats['total_active'] > 0)
        ? _stats['total_active']
        : 1;
    final double checkInPercent = (checkIns / maxCapacity).clamp(0.0, 1.0);

    // Revenue percent against target
    final double revenue = (_stats['revenue'] ?? 0).toDouble();
    final double targetRevenue = (_stats['target_revenue'] ?? 500000)
        .toDouble();
    final double revenuePercent = (revenue / targetRevenue).clamp(0.0, 1.0);

    // Renewals percent
    final double renewalsPercent = (_stats['renewals_percent'] ?? 0.0) / 100.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TODAY\'S OVERVIEW',
                style: GoogleFonts.bebasNeue(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AnalyticsScreen(),
                  ),
                ),
                child: Text(
                  'View',
                  style: GoogleFonts.barlowCondensed(
                    color: Color(0xFFFF5722),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final ringSize = (constraints.maxWidth / 3)
                  .clamp(48.0, 85.0)
                  .toDouble();
              return Row(
                children: [
                  Expanded(
                    child: _buildOverviewRing(
                      checkInPercent,
                      const Color(0xFFFF5722),
                      '$checkIns',
                      '/ $maxCapacity',
                      'Check-Ins',
                      ringSize,
                    ),
                  ),
                  Expanded(
                    child: _buildOverviewRing(
                      revenuePercent,
                      const Color(0xFFA8E063),
                      '${(revenuePercent * 100).toInt()}%',
                      '',
                      'Revenue',
                      ringSize,
                    ),
                  ),
                  Expanded(
                    child: _buildOverviewRing(
                      renewalsPercent,
                      const Color(0xFFFFD54F),
                      '${(renewalsPercent * 100).toInt()}%',
                      '',
                      'Renewals',
                      ringSize,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewRing(
    double percent,
    Color color,
    String bigText,
    String smallText,
    String label,
    double ringSize,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: percent),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Column(
          children: [
            SizedBox(
              height: ringSize,
              width: ringSize,
              child: CustomPaint(
                painter: GlowingRingPainter(progress: animValue, color: color),
                child: Center(
                  child: SizedBox(
                    height: 36,
                    child: Column(
                      children: [
                        SizedBox(
                          height: 20,
                          child: Center(
                            child: Text(
                              bigText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 16,
                          child: Center(
                            child: smallText.isEmpty
                                ? const SizedBox.shrink()
                                : Text(
                                    smallText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.inter(
                                      color: const Color(0xFF8E8E93),
                                      fontSize: 10,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                color: Color(0xFF8E8E93),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChartCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Weekly Check-ins',
                style: GoogleFonts.bebasNeue(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'This Week',
                style: GoogleFonts.inter(
                  color: Color(0xFFFF5722),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 1500),
                  curve: Curves.easeOutCubic,
                  builder: (context, animValue, child) {
                    return ClipRect(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        widthFactor: animValue,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: _buildFlChart(),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlChart() {
    List<FlSpot> spots = [];
    double maxVal = 0;
    for (int i = 0; i < _weeklyData.length; i++) {
      if (_weeklyData[i] > maxVal) maxVal = _weeklyData[i].toDouble();
      spots.add(FlSpot(i.toDouble(), _weeklyData[i].toDouble()));
    }
    if (spots.isEmpty) spots = [const FlSpot(0, 0)];
    if (maxVal == 0) maxVal = 10; // Default headroom if all data is 0

    return Padding(
      padding: const EdgeInsets.only(left: 12, right: 12, top: 10),
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxVal + (maxVal * 0.2),
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            show: true,
            rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                reservedSize: 22,
                getTitlesWidget: (value, meta) {
                  if (value.toInt() >= 0 &&
                      value.toInt() < _weeklyData.length) {
                    final date = DateTime.now().subtract(
                      Duration(days: 6 - value.toInt()),
                    );
                    final days = [
                      'Mon',
                      'Tue',
                      'Wed',
                      'Thu',
                      'Fri',
                      'Sat',
                      'Sun',
                    ];
                    final dayStr = days[date.weekday - 1];
                    return Padding(
                      padding: const EdgeInsets.only(top: 8.0),
                      child: Text(
                        dayStr,
                        style: GoogleFonts.inter(
                          color: Color(0xFF8E8E93),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }
                  return const SizedBox();
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              preventCurveOverShooting: true,
              color: const Color(0xFFFF5722),
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) =>
                    FlDotCirclePainter(
                      radius: 4,
                      color: const Color(0xFFFF5722),
                      strokeWidth: 2,
                      strokeColor: const Color(0xFF1C1C1E),
                    ),
              ),
              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFFF5722).withValues(alpha: 0.3),
                    const Color(0xFFFF5722).withValues(alpha: 0.0),
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ],
        ),
        duration: Duration.zero,
      ),
    );
  }

  Widget _buildTotalActiveCard() {
    final int totalActive = _stats['total_active'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TOTAL ACTIVE',
            style: GoogleFonts.bebasNeue(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$totalActive',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'members',
                    style: GoogleFonts.inter(
                      color: Color(0xFF8E8E93),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF5722),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                onPressed: widget.onNavigateToMembers,
                child: Text(
                  'View Details',
                  style: GoogleFonts.barlowCondensed(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class GlowingRingPainter extends CustomPainter {
  final double progress;
  final Color color;

  GlowingRingPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, bgPaint);

    final activePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.solid, 4);

    const startAngle = -1.5708; // -90 degrees
    final sweepAngle = 6.2832 * progress;

    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        activePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GlowingRingPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;

  const FadeSlideIn({super.key, required this.child, required this.index});

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fade = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    Future.delayed(Duration(milliseconds: widget.index * 150), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
