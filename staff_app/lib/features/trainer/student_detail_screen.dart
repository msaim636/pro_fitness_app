import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class StudentDetailScreen extends StatefulWidget {
  final Map<String, dynamic> student;

  const StudentDetailScreen({super.key, required this.student});

  @override
  State<StudentDetailScreen> createState() => _StudentDetailScreenState();
}

class _StudentDetailScreenState extends State<StudentDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.student['name'] ?? 'Unknown';
    final status = widget.student['status'] ?? 'active';
    final isExpired = status.toString().toLowerCase() == 'expired';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: Theme.of(context).colorScheme.onSurface, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          name.toUpperCase(),
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 28,
            letterSpacing: 1.0,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFFF5722),
          labelColor: const Color(0xFFFF5722),
          unselectedLabelColor: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
          labelStyle: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: 'OVERVIEW'),
            Tab(text: 'WORKOUT'),
            Tab(text: 'DIET'),
            Tab(text: 'PROGRESS'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(isExpired),
          _buildWorkoutTab(),
          _buildDietTab(),
          _buildProgressTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(bool isExpired) {
    final phone = widget.student['phone'] ?? 'No phone';
    final startDateStr = widget.student['start_date'];
    final startDate = startDateStr != null ? DateTime.tryParse(startDateStr) : null;
    final joinDate = startDate != null ? DateFormat('MMM dd, yyyy').format(startDate) : 'Unknown';
    final lastCheckIn = widget.student['last_check_in_date'] ?? 'Never';
    final streak = widget.student['current_streak'] ?? 0;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildInfoCard(
          title: 'Membership Status',
          value: isExpired ? 'EXPIRED' : 'ACTIVE',
          valueColor: isExpired ? Colors.redAccent : Colors.green,
          icon: Icons.card_membership,
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          title: 'Contact',
          value: phone,
          icon: Icons.phone,
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          title: 'Joined Date',
          value: joinDate,
          icon: Icons.calendar_today,
        ),
        const SizedBox(height: 16),
        _buildInfoCard(
          title: 'Attendance',
          value: 'Current Streak: $streak Days\nLast Check-in: $lastCheckIn',
          icon: Icons.local_fire_department,
        ),
      ],
    );
  }

  Widget _buildWorkoutTab() {
    // Placeholder for workout plan
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'CURRENT SPLIT: PUSH / PULL / LEGS',
              style: GoogleFonts.barlowCondensed(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              onPressed: () {}, // Future Edit feature
              icon: const Icon(Icons.edit, color: Color(0xFFFF5722), size: 20),
            )
          ],
        ),
        const SizedBox(height: 16),
        _buildRoutineDay('Monday', 'Push (Chest, Shoulders, Triceps)'),
        _buildRoutineDay('Tuesday', 'Pull (Back, Biceps, Rear Delts)'),
        _buildRoutineDay('Wednesday', 'Legs & Core'),
        _buildRoutineDay('Thursday', 'Rest or Light Cardio'),
        _buildRoutineDay('Friday', 'Upper Body Power'),
        _buildRoutineDay('Saturday', 'Lower Body Power'),
      ],
    );
  }

  Widget _buildRoutineDay(String day, String focus) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            child: Text(
              day,
              style: GoogleFonts.inter(
                color: const Color(0xFFFF5722),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              focus,
              style: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDietTab() {
    // Placeholder for diet plan
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'DAILY GOAL: 2200 KCAL',
              style: GoogleFonts.barlowCondensed(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              onPressed: () {}, // Future Edit feature
              icon: const Icon(Icons.edit, color: Color(0xFFFF5722), size: 20),
            )
          ],
        ),
        const SizedBox(height: 16),
        _buildMealCard('Breakfast', '4 Scrambled Eggs, 2 Slices Whole Wheat Toast, 1 Apple\n(Approx 450 kcal)'),
        _buildMealCard('Lunch', '150g Grilled Chicken Breast, 1 Cup Brown Rice, Steamed Veggies\n(Approx 550 kcal)'),
        _buildMealCard('Pre-Workout', '1 Banana, 1 Scoop Whey Protein in Water\n(Approx 200 kcal)'),
        _buildMealCard('Dinner', '150g Lean Beef/Fish, Sweet Potato, Mixed Salad\n(Approx 600 kcal)'),
      ],
    );
  }

  Widget _buildMealCard(String meal, String description) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            meal.toUpperCase(),
            style: GoogleFonts.bebasNeue(
              color: const Color(0xFFFF5722),
              fontSize: 20,
              letterSpacing: 1.0,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: GoogleFonts.inter(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressTab() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'BODY METRICS',
              style: GoogleFonts.barlowCondensed(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, size: 16),
              label: const Text('UPDATE'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5722),
                foregroundColor: Colors.white,
              ),
            )
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(child: _buildMetricBox('Weight', '78.5 kg')),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricBox('Target', '75.0 kg')),
            const SizedBox(width: 12),
            Expanded(child: _buildMetricBox('BMI', '24.2')),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'MEASUREMENTS',
          style: GoogleFonts.barlowCondensed(
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildMetricRow('Chest', '40 in'),
        _buildMetricRow('Waist', '32 in'),
        _buildMetricRow('Arms', '15 in'),
        _buildMetricRow('Thighs', '23 in'),
      ],
    );
  }

  Widget _buildMetricBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.bebasNeue(
              color: const Color(0xFFFF5722),
              fontSize: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              color: const Color(0xFFFF5722),
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({required String title, required String value, required IconData icon, Color? valueColor}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFF5722).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color(0xFFFF5722)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: GoogleFonts.inter(
                    color: valueColor ?? Theme.of(context).colorScheme.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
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
