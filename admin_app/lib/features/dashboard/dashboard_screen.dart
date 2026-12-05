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
import '../staff/staff_list_screen.dart';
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
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
            const StaffListScreen(),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildBottomNav() {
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
            _navItem(0, CupertinoIcons.house_fill, CupertinoIcons.house, 'Home'),
            _navItem(1, Icons.people, Icons.people_outline, 'Members'),
            _scanButton(),
            _navItem(
              3,
              Icons.badge,
              Icons.badge_outlined,
              'Staff',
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
    final isSelected = _currentIndex == index;
    final color = isSelected
        ? Color(0xFFFF5722)
        : Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey;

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
          Builder(
            builder: (context) {
              String? assetPath;
              
              // Light Mode Override
              if (Theme.of(context).brightness == Brightness.light) {
                if (index == 0) { assetPath = 'assets/icons/home_light.png'; }
                else if (index == 1) { assetPath = 'assets/icons/members_light.png'; }
                else if (index == 3) { assetPath = 'assets/icons/staff_light.png'; }
                
                if (assetPath != null) {
                  return Image.asset(
                    assetPath,
                    width: 26,
                    height: 26,
                    color: color, // Tint dynamically based on selection state
                    errorBuilder: (context, error, stackTrace) => Icon(
                      isSelected ? selectedIcon : unselectedIcon,
                      color: color,
                      size: 26,
                    ),
                  );
                }
              }

              // Dark Mode Default (or fallback)
              if (index == 0) {
                assetPath = isSelected
                    ? 'assets/icons/home_active.png'
                    : 'assets/icons/home_inactive.png';
              } else if (index == 1) {
                assetPath = isSelected
                    ? 'assets/icons/members_active.png'
                    : 'assets/icons/members_inactive.png';
              } else if (index == 3) {
                assetPath = isSelected
                    ? 'assets/icons/staff_active.png'
                    : 'assets/icons/staff_inactive.png';
              }

              if (assetPath != null) {
                return Image.asset(
                  assetPath,
                  width: 26,
                  height: 26,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    isSelected ? selectedIcon : unselectedIcon,
                    color: color,
                    size: 26,
                  ),
                );
              }

              return Icon(
                isSelected ? selectedIcon : unselectedIcon,
                color: color,
                size: 26,
              );
            },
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
    final isSelected = _currentIndex == 2;
    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = 2);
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
        debugPrint('Dashboard Load Error: ');
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const DashboardSkeleton();
    }

    return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        physics: const BouncingScrollPhysics(),
        children: [

          FadeSlideIn(index: 0, child: _buildHeader()),
          const SizedBox(height: 24),
          FadeSlideIn(index: 1, child: _buildOverviewCard()),
          const SizedBox(height: 16),
          SizedBox(height: 280, child: FadeSlideIn(index: 2, child: _buildChartCard())),

          const SizedBox(height: 16),
          FadeSlideIn(index: 3, child: _buildTotalActiveCard()),
          const SizedBox(height: 20),
                ],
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
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => context.push('/profile'),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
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
                    style: GoogleFonts.bebasNeue(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 28,
                    ),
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
                    color: Theme.of(context).colorScheme.onSurface,
                    fontSize: 26,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
          ],
        ),
        Row(
          children: [
            GestureDetector(
              onTap: () => context.push('/announcements'),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(
                  Icons.campaign_outlined,
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => context.push('/audit_logs'),
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                child: Icon(
                  Icons.shield_outlined,
                  color: Theme.of(context).colorScheme.onSurface,
                  size: 20,
                ),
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
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(
                'TODAY\'S OVERVIEW', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.bebasNeue(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildOverviewRing(
                checkInPercent,
                const Color(0xFFFF5722),
                '$checkIns',
                '/ $maxCapacity',
                'Check-Ins',
              ),
              _buildOverviewRing(
                revenuePercent,
                const Color(0xFFA8E063),
                '${(revenuePercent * 100).toInt()}%',
                '',
                'Revenue',
              ),
              _buildOverviewRing(
                renewalsPercent,
                const Color(0xFFFFD54F),
                '${(renewalsPercent * 100).toInt()}%',
                '',
                'Renewals',
              ),
            ],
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
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: percent),
      duration: const Duration(milliseconds: 1500),
      curve: Curves.easeOutCubic,
      builder: (context, animValue, child) {
        return Column(
          children: [
            SizedBox(
              height: 85,
              width: 85,
              child: CustomPaint(
                painter: GlowingRingPainter(progress: animValue, color: color, bgColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1)),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        bigText,
                        style: GoogleFonts.inter(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (smallText.isNotEmpty)
                        Text(
                          smallText,
                          style: GoogleFonts.inter(
                            color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: GoogleFonts.inter(
                color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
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
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(
                'Weekly Check-ins', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.bebasNeue(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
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
                          color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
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
                      color: Color(0xFFFF5722),
                      strokeWidth: 2,
                      strokeColor: Theme.of(context).cardColor,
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
    final double pendingDues = (_stats['total_pending_dues'] ?? 0.0).toDouble();

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text(
                'MEMBERSHIP STATUS', maxLines: 1, overflow: TextOverflow.ellipsis,
                style: GoogleFonts.bebasNeue(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
),
              if (pendingDues > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFD54F).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFFD54F).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: Color(0xFFFFD54F),
                        size: 13,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'DUES: Rs. ${pendingDues.toInt()}',
                        style: GoogleFonts.inter(
                          color: const Color(0xFFFFD54F),
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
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
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'active members',
                    style: GoogleFonts.inter(
                      color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFFFF5722),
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
  final Color bgColor;
  final double progress;
  final Color color;

  GlowingRingPainter({required this.progress, required this.color, required this.bgColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final bgPaint = Paint()
      ..color = bgColor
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
    return oldDelegate.progress != progress || oldDelegate.color != color || oldDelegate.bgColor != bgColor;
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
