import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../widgets/skeleton.dart';

import '../../services/supabase_service.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;

  bool _isLoading = true;
  Map<String, dynamic> _stats = {};

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final stats = await supabaseService.getDashboardStats().timeout(
        const Duration(seconds: 10),
      );
      if (mounted) {
        setState(() {
          _stats = stats;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        debugPrint('Analytics Load Error: ');
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: DashboardSkeleton(),
      );
    }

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
          'Advanced Analytics',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 28,
            letterSpacing: 1.0,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAnimatedCard(delay: 0, child: _buildRevenueCard()),
            const SizedBox(height: 24),
            _buildAnimatedCard(
              delay: 200,
              child: _buildPlanDistributionChart(),
            ),
            const SizedBox(height: 24),
            _buildAnimatedCard(delay: 400, child: _buildDemographicsPie()),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedCard({required int delay, required Widget child}) {
    return FutureBuilder(
      future: Future.delayed(Duration(milliseconds: delay)),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(height: 250);
        }
        return FadeTransition(
          opacity: _animController,
          child: SlideTransition(
            position:
                Tween<Offset>(
                  begin: const Offset(0, 0.1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: _animController,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildChartReveal({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1500),
          curve: Curves.easeOutCubic,
          builder: (context, animValue, childWidget) {
            return ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: animValue,
                child: SizedBox(width: constraints.maxWidth, child: child),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRevenueCard() {
    final revenue = _stats['revenue'] ?? 0;
    final List<double> weeklyRev =
        (_stats['weekly_revenue'] as List<dynamic>?)
            ?.map((e) => (e as num).toDouble())
            .toList() ??
        [0.0, 0.0, 0.0, 0.0];

    double maxVal = 0;
    for (var val in weeklyRev) {
      if (val > maxVal) maxVal = val;
    }
    final maxY = maxVal == 0 ? 10.0 : maxVal + (maxVal * 0.2);

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Monthly Revenue',
                style: GoogleFonts.bebasNeue(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFA8E063).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '+14%',
                  style: GoogleFonts.barlowCondensed(
                    color: Color(0xFFA8E063),
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Rs ${revenue.toInt()}',
            style: GoogleFonts.inter(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: _buildChartReveal(
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: maxY,
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        getTitlesWidget: (value, meta) {
                          final style = GoogleFonts.inter(
                            color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          );
                          if (value < 0 || value > 3) return const SizedBox();
                          String text = ['W1', 'W2', 'W3', 'W4'][value.toInt()];
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(text, style: style),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        FlSpot(0, weeklyRev[0]),
                        FlSpot(1, weeklyRev[1]),
                        FlSpot(2, weeklyRev[2]),
                        FlSpot(3, weeklyRev[3]),
                      ],
                      isCurved: true,
                      preventCurveOverShooting: true,
                      color: const Color(0xFFA8E063),
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) =>
                            FlDotCirclePainter(
                              radius: 4,
                              color: Color(0xFFA8E063),
                              strokeWidth: 2,
                              strokeColor: Theme.of(context).cardColor,
                            ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFA8E063).withValues(alpha: 0.3),
                            const Color(0xFFA8E063).withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanDistributionChart() {
    final Map<String, dynamic> planDist = _stats['plan_distribution'] ?? {};
    final int monthly = (planDist['monthly'] ?? 0) as int;
    final int quarterly = (planDist['quarterly'] ?? 0) as int;
    final int halfYearly = (planDist['half_yearly'] ?? 0) as int;
    final int yearly = (planDist['yearly'] ?? 0) as int;

    // Find max value to set maxY dynamically
    final maxVal = [
      monthly,
      quarterly,
      halfYearly,
      yearly,
    ].reduce((a, b) => a > b ? a : b).toDouble();
    final maxY = maxVal == 0 ? 10.0 : maxVal + (maxVal * 0.2);

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Plan Distribution',
            style: GoogleFonts.bebasNeue(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: _buildChartReveal(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final style = GoogleFonts.inter(
                            color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                          );
                          String text = '';
                          switch (value.toInt()) {
                            case 0:
                              text = '1 Month';
                              break;
                            case 1:
                              text = '3 Months';
                              break;
                            case 2:
                              text = '6 Months';
                              break;
                            case 3:
                              text = '1 Year';
                              break;
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(text, style: style),
                          );
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _buildBarData(
                      0,
                      monthly.toDouble(),
                      const Color(0xFFFF5722),
                      maxY,
                    ),
                    _buildBarData(
                      1,
                      quarterly.toDouble(),
                      const Color(0xFFA8E063),
                      maxY,
                    ),
                    _buildBarData(
                      2,
                      halfYearly.toDouble(),
                      const Color(0xFFFFD54F),
                      maxY,
                    ),
                    _buildBarData(
                      3,
                      yearly.toDouble(),
                      const Color(0xFF4A90E2),
                      maxY,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  BarChartGroupData _buildBarData(int x, double y, Color color, double maxY) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 16,
          borderRadius: BorderRadius.circular(4),
          backDrawRodData: BackgroundBarChartRodData(
            show: true,
            toY: maxY,
            color: const Color(0xFF2C2C2E),
          ),
        ),
      ],
    );
  }

  Widget _buildDemographicsPie() {
    final int active = _stats['total_active'] ?? 0;
    final int expired = _stats['total_expired'] ?? 0;
    final int total = _stats['total_members'] ?? 0;
    final int pending = total - (active + expired);

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Member Status Breakdown',
            style: GoogleFonts.bebasNeue(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 200,
            child: Stack(
              children: [
                Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 1500),
                    curve: Curves.easeOutCubic,
                    builder: (context, animValue, child) {
                      return PieChart(
                        PieChartData(
                          sectionsSpace: 4,
                          centerSpaceRadius: 60,
                          startDegreeOffset: -90,
                          sections: [
                            PieChartSectionData(
                              color: const Color(0xFFA8E063),
                              value: active.toDouble() * animValue,
                              title: active > 0 ? '$active' : '',
                              radius: 20,
                              titleStyle: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            PieChartSectionData(
                              color: Colors.redAccent,
                              value: expired.toDouble() * animValue,
                              title: expired > 0 ? '$expired' : '',
                              radius: 20,
                              titleStyle: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            PieChartSectionData(
                              color: const Color(0xFF4FC3F7),
                              value: pending.toDouble() * animValue,
                              title: pending > 0 ? '$pending' : '',
                              radius: 20,
                              titleStyle: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total',
                        style: GoogleFonts.inter(
                          color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '$total',
                        style: GoogleFonts.inter(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(const Color(0xFFA8E063), 'Active'),
              const SizedBox(width: 16),
              _buildLegendItem(Colors.redAccent, 'Expired'),
              if (pending > 0) ...[
                const SizedBox(width: 16),
                _buildLegendItem(const Color(0xFF4FC3F7), 'Pending'),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.inter(color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey, fontSize: 12),
        ),
      ],
    );
  }
}
