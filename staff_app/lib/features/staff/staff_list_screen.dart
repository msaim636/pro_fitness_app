import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../services/supabase_service.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  // UI Tokens
  static const Color greenColor = Color(0xFFA8E063);

  bool _isLoading = true;
  List<Map<String, dynamic>> _staffList = [];
  String _searchQuery = '';
  String _selectedCategoryFilter = 'All'; // 'All', 'Trainer', 'Management Staff'
  final TextEditingController _searchController = TextEditingController();
  final _supabase = Supabase.instance.client;
  StreamSubscription<List<Map<String, dynamic>>>? _staffSubscription;

  String _getStaffCategory(Map<String, dynamic> staff) {
    final cat = staff['category']?.toString();
    if (cat != null && cat.trim().isNotEmpty) {
      return cat;
    }
    final role = staff['role']?.toString().toLowerCase().trim() ?? '';
    if (role == 'coach' || role.contains('trainer')) {
      return 'Trainer';
    }
    if (role == 'staff' || role.contains('management') || role.contains('admin')) {
      return 'Management Staff';
    }
    return 'Trainer';
  }

  List<Map<String, dynamic>> get _filteredStaff {
    final list = _staffList.where((s) {
      if (_selectedCategoryFilter == 'All') return true;
      return _getStaffCategory(s) == _selectedCategoryFilter;
    }).toList();

    if (_searchQuery.isEmpty) return list;
    final q = _searchQuery.toLowerCase();
    return list.where((s) {
      final name = (s['name'] ?? '').toString().toLowerCase();
      final phone = (s['phone'] ?? '').toString().toLowerCase();
      final code = (s['staff_code'] ?? '').toString().toLowerCase();
      final category = _getStaffCategory(s).toLowerCase();
      return name.contains(q) || phone.contains(q) || code.contains(q) || category.contains(q);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _fetchStaff();
    _setupRealtimeStaff();
  }

  @override
  void dispose() {
    _staffSubscription?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _setupRealtimeStaff() {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    try {
      _staffSubscription = _supabase
          .from('staff')
          .stream(primaryKey: ['id'])
          .eq('user_id', user.id)
          .listen(
            (data) {
              if (mounted) {
                setState(() {
                  _staffList = List<Map<String, dynamic>>.from(data);
                  _isLoading = false;
                });
              }
            },
            onError: (_) {
              _fetchStaff();
            },
          );
    } catch (_) {
      _fetchStaff();
    }
  }

  Future<void> _fetchStaff() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final response = await _supabase
          .from('staff')
          .select()
          .eq('user_id', user.id);

      if (mounted) {
        setState(() {
          _staffList = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        debugPrint('Staff fetch error (likely blocked by AdBlocker): $e');
      }
    }
  }

  Future<void> _deleteStaff(String id, String staffName) async {
    try {
      await supabaseService.deleteStaff(id, staffName: staffName);
      _fetchStaff();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error deleting staff: $e')));
      }
    }
  }

  void _showAddStaffDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    String selectedCategory = 'Trainer';
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 390),
                decoration: BoxDecoration(
                  color: const Color(0xFF18181A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header Row
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2C2C2E),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                                  width: 1,
                                ),
                              ),
                              child: const Icon(
                                Icons.badge_rounded,
                                color: Color(0xFFFF5722),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'ADD STAFF',
                                    style: GoogleFonts.bebasNeue(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      fontSize: 26,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  Text(
                                    'Register staff & assign category',
                                    style: GoogleFonts.inter(
                                      color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            InkWell(
                              onTap: () => Navigator.pop(context),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.close_rounded,
                                  color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                  size: 18,
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // Staff Name Field
                        Text(
                          'STAFF NAME',
                          style: GoogleFonts.inter(
                            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF242426),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                            ),
                          ),
                          child: TextField(
                            controller: nameController,
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter full name',
                              hintStyle: GoogleFonts.inter(
                                color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.6),
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.person_outline_rounded,
                                color: Color(0xFFFF5722),
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Phone Number Field
                        Text(
                          'PHONE NUMBER',
                          style: GoogleFonts.inter(
                            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF242426),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                            ),
                          ),
                          child: TextField(
                            controller: phoneController,
                            keyboardType: TextInputType.phone,
                            style: GoogleFonts.inter(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Enter phone number',
                              hintStyle: GoogleFonts.inter(
                                color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.6),
                                fontSize: 14,
                              ),
                              prefixIcon: const Icon(
                                Icons.phone_outlined,
                                color: Color(0xFFFF5722),
                                size: 20,
                              ),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Category Selector
                        Text(
                          'SELECT CATEGORY',
                          style: GoogleFonts.inter(
                            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            // Trainer Option
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    selectedCategory = 'Trainer';
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selectedCategory == 'Trainer'
                                        ? const Color(0xFFFF5722).withValues(alpha: 0.15)
                                        : const Color(0xFF242426),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selectedCategory == 'Trainer'
                                          ? const Color(0xFFFF5722)
                                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                                      width: selectedCategory == 'Trainer' ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.fitness_center_rounded,
                                        color: selectedCategory == 'Trainer'
                                            ? const Color(0xFFFF5722)
                                            : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                        size: 22,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Trainer',
                                        style: GoogleFonts.inter(
                                          color: selectedCategory == 'Trainer'
                                              ? Theme.of(context).colorScheme.onSurface
                                              : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                          fontSize: 13,
                                          fontWeight: selectedCategory == 'Trainer'
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            // Management Staff Option
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    selectedCategory = 'Management Staff';
                                  });
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                    horizontal: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selectedCategory == 'Management Staff'
                                        ? const Color(0xFFFF5722).withValues(alpha: 0.15)
                                        : const Color(0xFF242426),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: selectedCategory == 'Management Staff'
                                          ? const Color(0xFFFF5722)
                                          : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                                      width: selectedCategory == 'Management Staff' ? 1.5 : 1,
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.manage_accounts_rounded,
                                        color: selectedCategory == 'Management Staff'
                                            ? const Color(0xFFFF5722)
                                            : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                        size: 22,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Management Staff',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.inter(
                                          color: selectedCategory == 'Management Staff'
                                              ? Theme.of(context).colorScheme.onSurface
                                              : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                          fontSize: 12,
                                          fontWeight: selectedCategory == 'Management Staff'
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 26),

                        // Buttons Row
                        isSubmitting
                            ? const Center(
                                child:
                                    CircularProgressIndicator(color: Color(0xFFFF5722)),
                              )
                            : Row(
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        side: BorderSide(
                                          color:
                                              Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.12),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: () => Navigator.pop(context),
                                      child: Text(
                                        'Cancel',
                                        style: GoogleFonts.inter(
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    flex: 2,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFFFF5722),
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 14),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                        onPressed: () async {
                                          if (nameController.text
                                                  .trim()
                                                  .isEmpty ||
                                              phoneController.text
                                                  .trim()
                                                  .isEmpty) {
                                            return;
                                          }
                                          setDialogState(
                                              () => isSubmitting = true);
                                          try {
                                            final staffCode =
                                                await SupabaseService()
                                                    .registerStaff(
                                              name: nameController.text.trim(),
                                              phone:
                                                  phoneController.text.trim(),
                                              category: selectedCategory,
                                            );
                                            if (!context.mounted) return;
                                            Navigator.pop(context);
                                            _fetchStaff();
                                            _showStaffAddedSuccessDialog(
                                              staffCode: staffCode,
                                              staffName:
                                                  nameController.text.trim(),
                                              staffCategory: selectedCategory,
                                            );
                                          } catch (e) {
                                            setDialogState(
                                              () => isSubmitting = false);
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                  content: Text('Error: $e')),
                                            );
                                          }
                                        },
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.check_rounded,
                                              color: Theme.of(context).colorScheme.onSurface,
                                              size: 18,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              'Add Staff',
                                              style: GoogleFonts.inter(
                                                color: Theme.of(context).colorScheme.onSurface,
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showStaffAddedSuccessDialog({
    required String staffCode,
    required String staffName,
    required String staffCategory,
  }) {
    final isTrainer = staffCategory == 'Trainer';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding:
            const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 360),
          decoration: BoxDecoration(
            color: const Color(0xFF18181A),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: greenColor.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: greenColor.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: greenColor,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'STAFF REGISTERED!',
                style: GoogleFonts.bebasNeue(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 26,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                staffName,
                style: GoogleFonts.inter(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isTrainer
                      ? Colors.blueAccent.withValues(alpha: 0.15)
                      : Colors.purpleAccent.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isTrainer
                        ? Colors.blueAccent.withValues(alpha: 0.4)
                        : Colors.purpleAccent.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isTrainer
                          ? Icons.fitness_center_rounded
                          : Icons.manage_accounts_rounded,
                      size: 13,
                      color: isTrainer
                          ? Colors.lightBlueAccent
                          : const Color(0xFFCE93D8),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      staffCategory,
                      style: GoogleFonts.inter(
                        color: isTrainer
                            ? Colors.lightBlueAccent
                            : const Color(0xFFCE93D8),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF242426),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFFFF5722).withValues(alpha: 0.35),
                    width: 1.2,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'REGISTRATION NUMBER',
                      style: GoogleFonts.inter(
                        color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      staffCode,
                      style: GoogleFonts.bebasNeue(
                        color: const Color(0xFFFF5722),
                        fontSize: 28,
                        letterSpacing: 2.0,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFFF5722),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Done',
                    style: GoogleFonts.inter(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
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

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);

    // Accurate real-time count calculation based on resolved category
    final trainerCount = _staffList.where((s) => _getStaffCategory(s) == 'Trainer').length;
    final managementCount = _staffList.where((s) => _getStaffCategory(s) == 'Management Staff').length;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      
      floatingActionButton: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        tween: Tween(begin: 0.0, end: 1.0),
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: FloatingActionButton(
          heroTag: 'staff_fab',
          backgroundColor: const Color(0xFFFF5722),
          onPressed: _showAddStaffDialog,
          child: Icon(Icons.person_add, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header (when shown as main tab, exact match to MembersScreen)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                                    Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (canPop)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                color: Theme.of(context).colorScheme.onSurface,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        'STAFF',
                        style: GoogleFonts.bebasNeue(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 34,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: const Color(0xFFFF5722).withValues(alpha: 0.35),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF5722).withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: greenColor,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: greenColor,
                                blurRadius: 4,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: '${_filteredStaff.length} ',
                                style: GoogleFonts.inter(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              TextSpan(
                                text: _filteredStaff.length == 1
                                    ? 'Staff Member'
                                    : 'Staff Members',
                                style: GoogleFonts.inter(
                                  color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    setState(() {
                      _searchQuery = val;
                    });
                  },
                  style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface),
                  decoration: InputDecoration(
                    hintText: 'Search by name, phone, category...',
                    hintStyle: GoogleFonts.inter(
                      color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                      fontSize: 13,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                      size: 20,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                  ),
                ),
              ),
            ),

            // Category Filter Chips with accurate counts
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: Row(
                children: [
                  _buildFilterChip('All', 'All (${_staffList.length})'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Trainer', 'Trainers ($trainerCount)'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Management Staff', 'Management ($managementCount)'),
                ],
              ),
            ),

            const SizedBox(height: 6),

            // List
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(color: Color(0xFFFF5722)),
                    )
                  : _filteredStaff.isEmpty
                      ? Center(
                          child: Text(
                            'No staff members found.',
                            style: GoogleFonts.inter(
                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                              fontSize: 16,
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          color: const Color(0xFFFF5722),
                          backgroundColor: Theme.of(context).cardColor,
                          onRefresh: _fetchStaff,
                          child: ListView.builder(
                            padding: const EdgeInsets.all(16),
                            itemCount: _filteredStaff.length,
                            itemBuilder: (context, index) {
                              final staff = _filteredStaff[index];
                              final category = _getStaffCategory(staff);
                              final isTrainer = category == 'Trainer';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).cardColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 44,
                                      height: 44,
                                      decoration: BoxDecoration(
                                        color: isTrainer
                                            ? const Color(0xFF0284C7).withValues(alpha: 0.15)
                                            : const Color(0xFF7C3AED).withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: isTrainer
                                              ? const Color(0xFF38BDF8).withValues(alpha: 0.4)
                                              : const Color(0xFFA78BFA).withValues(alpha: 0.4),
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          staff['name']
                                              .toString()
                                              .substring(0, 1)
                                              .toUpperCase(),
                                          style: GoogleFonts.bebasNeue(
                                            color: isTrainer
                                                ? const Color(0xFF38BDF8)
                                                : const Color(0xFFA78BFA),
                                            fontSize: 22,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Top row: Staff name + Delete button aligned at the end
                                          Row(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  staff['name'],
                                                  style: GoogleFonts.inter(
                                                    color: Theme.of(context).colorScheme.onSurface,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              InkWell(
                                                borderRadius: BorderRadius.circular(8),
                                                onTap: () {
                                                  showDialog(
                                                    context: context,
                                                    builder: (context) => AlertDialog(
                                                      backgroundColor: Theme.of(context).cardColor,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius: BorderRadius.circular(16),
                                                      ),
                                                      title: Text(
                                                        'Delete Staff',
                                                        style: TextStyle(
                                                          color: Theme.of(context).colorScheme.onSurface,
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      ),
                                                      content: Text(
                                                        'Are you sure you want to remove this staff member?',
                                                        style: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                                                      ),
                                                      actions: [
                                                        TextButton(
                                                          onPressed: () => Navigator.pop(context),
                                                          child: Text(
                                                            'Cancel',
                                                            style: TextStyle(
                                                              color: Theme.of(context).colorScheme.onSurface,
                                                            ),
                                                          ),
                                                        ),
                                                        TextButton(
                                                          onPressed: () {
                                                            Navigator.pop(context);
                                                            _deleteStaff(staff['id'], staff['name'] ?? 'Unknown');
                                                          },
                                                          child: const Text(
                                                            'Delete',
                                                            style: TextStyle(
                                                              color: Colors.redAccent,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                                child: const Padding(
                                                  padding: EdgeInsets.all(4),
                                                  child: Icon(
                                                    Icons.delete_outline_rounded,
                                                    color: Color(0xFFEF4444),
                                                    size: 20,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            staff['phone'],
                                            style: GoogleFonts.inter(
                                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          Wrap(
                                            spacing: 8,
                                            runSpacing: 6,
                                            children: [
                                              // 1. Staff Reg Code Badge
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                  vertical: 3.5,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(0xFFFF5722).withValues(alpha: 0.15),
                                                  borderRadius: BorderRadius.circular(6),
                                                  border: Border.all(
                                                    color: const Color(0xFFFF5722).withValues(alpha: 0.35),
                                                  ),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    const Icon(
                                                      Icons.tag_rounded,
                                                      size: 11,
                                                      color: Color(0xFFFF5722),
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      'Reg No: ${staff["staff_code"]}',
                                                      style: GoogleFonts.inter(
                                                        color: const Color(0xFFFF5722),
                                                        fontSize: 11,
                                                        fontWeight: FontWeight.w700,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // 2. Role / Category Badge (Pyara sa design)
                                              Builder(
                                                builder: (context) {
                                                  final isTrainer = category == 'Trainer';
                                                  final colors = isTrainer
                                                      ? [const Color(0xFF38BDF8), const Color(0xFF0284C7)]
                                                      : [const Color(0xFFA78BFA), const Color(0xFF7C3AED)];
                                                  final icon = isTrainer
                                                      ? Icons.fitness_center_rounded
                                                      : Icons.manage_accounts_rounded;
                                                  final roleText = isTrainer
                                                      ? 'Trainer'
                                                      : 'Management Staff';

                                                  return Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4.5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors: colors,
                                                        begin: Alignment.topLeft,
                                                        end: Alignment.bottomRight,
                                                      ),
                                                      borderRadius: BorderRadius.circular(10),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: colors[1].withValues(alpha: 0.3),
                                                          blurRadius: 4,
                                                          offset: const Offset(0, 2),
                                                        ),
                                                      ],
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          icon,
                                                          size: 12,
                                                          color: Colors.white,
                                                        ),
                                                        const SizedBox(width: 5),
                                                        Text(
                                                          roleText,
                                                          style: GoogleFonts.inter(
                                                            color: Colors.white,
                                                            fontSize: 11,
                                                            fontWeight: FontWeight.w700,
                                                            letterSpacing: 0.3,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String value, String label) {
    final isSelected = _selectedCategoryFilter == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedCategoryFilter = value;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFFF5722) : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFF5722)
                : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
            width: 1,
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.inter(
            color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}