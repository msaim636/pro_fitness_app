import '../staff/staff_list_screen.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

import '../../widgets/skeleton.dart';

import 'package:url_launcher/url_launcher.dart';
import 'package:go_router/go_router.dart';

import '../../services/supabase_service.dart';
import 'renewal_bottom_sheet.dart';
import '../registration/registration_screen.dart';

class MembersScreen extends StatefulWidget {
  final bool isOwner;
  const MembersScreen({super.key, this.isOwner = true});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  void _showAddStaffDialog() {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Add Staff',
                      style: GoogleFonts.bebasNeue(
                        color: Colors.white,
                        fontSize: 24,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Staff Name',
                        labelStyle: const TextStyle(color: mutedColor),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: mutedColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: orangeColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        labelStyle: const TextStyle(color: mutedColor),
                        enabledBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: mutedColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: const BorderSide(color: orangeColor),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    isSubmitting
                        ? const CircularProgressIndicator(color: orangeColor)
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text(
                                  'Cancel',
                                  style: TextStyle(color: mutedColor),
                                ),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: orangeColor,
                                ),
                                onPressed: () async {
                                  if (nameController.text.trim().isEmpty ||
                                      phoneController.text.trim().isEmpty) {
                                    return;
                                  }
                                  setDialogState(() => isSubmitting = true);
                                  try {
                                    final staffCode = await SupabaseService()
                                        .registerStaff(
                                          name: nameController.text.trim(),
                                          phone: phoneController.text.trim(),
                                        );
                                    if (!context.mounted) return;
                                    Navigator.pop(context);
                                    showDialog(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        backgroundColor: cardColor,
                                        title: Text(
                                          'Staff Added',
                                          style: GoogleFonts.bebasNeue(
                                            color: Colors.white,
                                            fontSize: 24,
                                          ),
                                        ),
                                        content: Text(
                                          'Registration Number: $staffCode',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.pop(context),
                                            child: const Text(
                                              'OK',
                                              style: TextStyle(
                                                color: orangeColor,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  } catch (e) {
                                    setDialogState(() => isSubmitting = false);
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                  }
                                },
                                child: const Text(
                                  'Add',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // UI Tokens
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);
  static const Color greenColor = Color(0xFFA8E063);

  bool _isLoading = true;
  bool _isEditing = false;
  List<Map<String, dynamic>> _members = [];
  String _searchQuery = '';
  String _selectedFilter = 'all'; // 'all', 'active', 'expired'
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> get _filteredMembers {
    return _members.where((m) {
      final matchesSearch =
          _searchQuery.isEmpty ||
          (m['name']?.toString().toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ??
              false) ||
          (m['phone']?.toString().toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ??
              false) ||
          (m['member_code']?.toString().toLowerCase().contains(
                _searchQuery.toLowerCase(),
              ) ??
              false);

      final matchesFilter =
          _selectedFilter == 'all' ||
          (_selectedFilter == 'active' && m['status'] == 'active') ||
          (_selectedFilter == 'expired' && m['status'] == 'expired');

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchMembers() async {
    try {
      final data = await supabaseService.getMembers();
      setState(() {
        _members = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showRenewalBottomSheet(
    BuildContext context,
    Map<String, dynamic> member,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // important so keyboard pushes it up
      backgroundColor: Colors.transparent,
      builder: (ctx) => RenewalBottomSheet(
        member: member,
        onRenewed: () {
          // Re-fetch members to update the list
          setState(() => _isLoading = true);
          _fetchMembers();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      floatingActionButton: TweenAnimationBuilder<double>(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        tween: Tween(begin: 0.0, end: 1.0),
        builder: (context, value, child) {
          return Transform.scale(scale: value, child: child);
        },
        child: FloatingActionButton(
          heroTag: 'members_fab',
          backgroundColor: orangeColor,
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RegistrationScreen(),
              ),
            );
            _fetchMembers();
          },
          child: const Icon(Icons.person_add, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Members',
                    style: GoogleFonts.bebasNeue(
                      color: Colors.white,
                      fontSize: 28,
                      letterSpacing: 1.0,
                    ),
                  ),
                  Row(
                    children: [
                      if (widget.isOwner) TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const StaffListScreen(),
                          ),
                        ),
                        child: Text(
                          'Staff List',
                          style: GoogleFonts.barlowCondensed(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (widget.isOwner) TextButton(
                        onPressed: _showAddStaffDialog,
                        child: Text(
                          '+ Staff',
                          style: GoogleFonts.barlowCondensed(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isEditing = !_isEditing;
                          });
                        },
                        child: Text(
                          _isEditing ? 'Done' : 'Edit',
                          style: GoogleFonts.barlowCondensed(
                            color: orangeColor,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          setState(() {
                            _searchQuery = val;
                          });
                        },
                        style: GoogleFonts.inter(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search members...',
                          hintStyle: GoogleFonts.inter(
                            color: mutedColor,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search,
                            color: mutedColor,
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
                  const SizedBox(width: 10),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      setState(() {
                        _selectedFilter = value;
                      });
                    },
                    color: cardColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    offset: const Offset(0, 50),
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'all',
                        child: Text(
                          'All Members',
                          style: GoogleFonts.inter(
                            color: _selectedFilter == 'all'
                                ? orangeColor
                                : Colors.white,
                            fontWeight: _selectedFilter == 'all'
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'active',
                        child: Text(
                          'Active Only',
                          style: GoogleFonts.inter(
                            color: _selectedFilter == 'active'
                                ? greenColor
                                : Colors.white,
                            fontWeight: _selectedFilter == 'active'
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'expired',
                        child: Text(
                          'Expired Only',
                          style: GoogleFonts.inter(
                            color: _selectedFilter == 'expired'
                                ? orangeColor
                                : Colors.white,
                            fontWeight: _selectedFilter == 'expired'
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: orangeColor,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x45FF5722),
                            blurRadius: 16,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        _selectedFilter == 'all'
                            ? Icons.tune
                            : Icons.filter_list,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // List
            Expanded(
              child: _isLoading
                  ? const SkeletonWidget()
                  : _filteredMembers.isEmpty
                  ? Center(
                      child: Text(
                        'No members found',
                        style: GoogleFonts.inter(color: mutedColor),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _filteredMembers.length,
                      itemBuilder: (context, index) {
                        final m = _filteredMembers[index];
                        final name = m['name'] ?? 'Unknown';
                        final plan = (m['plan_type'] ?? '')
                            .toString()
                            .toUpperCase();
                        final initials = name.toString().isNotEmpty
                            ? name.toString().substring(0, 1).toUpperCase()
                            : '?';

                        Color itemColor = orangeColor;
                        if (m['status'] == 'active') {
                          itemColor = greenColor;
                        } else if (m['status'] == 'expired') {
                          itemColor = orangeColor;
                        }

                        return GestureDetector(
                          onTap: () => _showRenewalBottomSheet(context, m),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: itemColor.withValues(alpha: 0.15),
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: itemColor.withValues(alpha: 0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: Center(
                                    child: Text(
                                      initials,
                                      style: GoogleFonts.barlowCondensed(
                                        color: itemColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 18,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        plan,
                                        style: GoogleFonts.inter(
                                          color: mutedColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (_isEditing)
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          backgroundColor: cardColor,
                                          title: Text(
                                            'Delete Member?',
                                            style: GoogleFonts.inter(
                                              color: Colors.white,
                                            ),
                                          ),
                                          content: Text(
                                            'Are you sure you want to delete ',
                                            style: GoogleFonts.inter(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, false),
                                              child: const Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  color: Colors.white54,
                                                ),
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, true),
                                              child: const Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                      if (confirm == true) {
                                        setState(() => _isLoading = true);
                                        try {
                                          await supabaseService.deleteMember(
                                            m['id'],
                                          );
                                          _fetchMembers();
                                        } catch (e) {
                                          setState(() => _isLoading = false);
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Failed to delete: member might have active check-ins, payments, or music requests. Error: $e'),
                                              backgroundColor: Colors.red,
                                              duration: const Duration(seconds: 4),
                                            ),
                                          );
                                        }
                                      }
                                    },
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        icon: const Icon(
                                          Icons.qr_code_2,
                                          color: Colors.white70,
                                        ),
                                        tooltip: 'View QR Code',
                                        onPressed: () {
                                          context.push(
                                            '/qr_success',
                                            extra: {
                                              'name': m['name'],
                                              'phone': m['phone'],
                                              'plan': m['plan_type'],
                                              'memberCode': m['member_code'],
                                              'amount': 'N/A',
                                            },
                                          );
                                        },
                                      ),
                                      if (m['status'] == 'expired' &&
                                          m['phone'] != null &&
                                          m['phone'].toString().isNotEmpty &&
                                          !m['phone'].toString().startsWith(
                                            'NONE_',
                                          ))
                                        IconButton(
                                          icon: const Icon(
                                            Icons.message,
                                            color: Color(0xFF25D366),
                                          ),
                                          tooltip: 'Send Reminder',
                                          onPressed: () async {
                                            final phone = m['phone']
                                                .toString()
                                                .replaceAll(
                                                  RegExp(r'[^0-9]'),
                                                  '',
                                                );
                                            final text = Uri.encodeComponent(
                                              'Hello $name, your gym membership at Pro Fitness Studio has expired. Please renew it to continue your fitness journey!',
                                            );
                                            final url = Uri.parse(
                                              'whatsapp://send?phone=$phone&text=$text',
                                            );
                                            if (await canLaunchUrl(url)) {
                                              await launchUrl(url);
                                            } else {
                                              final webUrl = Uri.parse(
                                                'https://wa.me/$phone?text=$text',
                                              );
                                              if (await canLaunchUrl(webUrl)) {
                                                await launchUrl(webUrl);
                                              }
                                            }
                                          },
                                        )
                                      else
                                        const Icon(
                                          Icons.chevron_right,
                                          color: mutedColor,
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
