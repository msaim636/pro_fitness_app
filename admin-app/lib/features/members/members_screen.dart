import '../staff/staff_list_screen.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';

import '../../widgets/skeleton.dart';
import '../../theme/app_fonts.dart';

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
  // UI Tokens
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);
  static const Color greenColor = Color(0xFFA8E063);

  bool _isLoading = true;
  bool _isEditing = false;
  String? _loadError;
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
          (_selectedFilter == 'active' &&
              m['status'] == 'active' &&
              m['is_expired'] != true) ||
          (_selectedFilter == 'expired' && m['is_expired'] == true);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  int get _expiredMemberCount =>
      _members.where((member) => member['is_expired'] == true).length;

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
    if (mounted) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }
    try {
      final data = await supabaseService.getMembers();
      if (!mounted) return;
      setState(() {
        _members = data;
        _isLoading = false;
      });
    } catch (error) {
      if (mounted) {
        setState(() {
          _loadError = error.toString();
          _isLoading = false;
        });
      }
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
    final compact = MediaQuery.sizeOf(context).width < 360;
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
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    compact ? 12 : 20,
                    16,
                    compact ? 12 : 20,
                    12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Members',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppFonts.heading(
                            color: Colors.white,
                            fontSize: compact ? 27 : 32,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        children: [
                          if (widget.isOwner)
                            ElevatedButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const StaffListScreen(),
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: orangeColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(
                                  horizontal: compact ? 9 : 12,
                                  vertical: 8,
                                ),
                                minimumSize: const Size(0, 38),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              child: Text(
                                compact ? 'Staff' : 'Staff List',
                                style: GoogleFonts.barlowCondensed(
                                  color: Colors.white,
                                  fontSize: compact ? 14 : 16,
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

                if (_expiredMemberCount > 0) _buildExpiryNotice(),

                // Search Bar
                Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: compact ? 12 : 16,
                    vertical: 8,
                  ),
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
                      : _loadError != null
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Could not load members.\n$_loadError',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.inter(
                                    color: mutedColor,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextButton(
                                  onPressed: _fetchMembers,
                                  child: const Text(
                                    'RETRY',
                                    style: TextStyle(color: orangeColor),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      : _filteredMembers.isEmpty
                      ? Center(
                          child: Text(
                            'No members found',
                            style: GoogleFonts.inter(color: mutedColor),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 12 : 16,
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

                            final isExpired = m['is_expired'] == true;
                            Color itemColor = orangeColor;
                            if (isExpired) {
                              itemColor = const Color(0xFFFF3B30);
                            } else if (m['status'] == 'active') {
                              itemColor = greenColor;
                            }

                            return GestureDetector(
                              onTap: () => _showRenewalBottomSheet(context, m),
                              child: Opacity(
                                opacity: isExpired ? 0.82 : 1,
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isExpired
                                        ? const Color(0xFF24191A)
                                        : cardColor,
                                    borderRadius: BorderRadius.circular(16),
                                    border: isExpired
                                        ? Border.all(
                                            color: const Color(0xFFFF3B30)
                                                .withValues(alpha: 0.45),
                                          )
                                        : null,
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          color: itemColor.withValues(
                                            alpha: 0.15,
                                          ),
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: itemColor.withValues(
                                              alpha: 0.3,
                                            ),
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
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.inter(
                                                color: Colors.white,
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    plan,
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: GoogleFonts.inter(
                                                      color: mutedColor,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                                if (isExpired) ...[
                                                  const SizedBox(width: 6),
                                                  const Text(
                                                    'EXPIRED',
                                                    style: TextStyle(
                                                      color: Color(0xFFFF3B30),
                                                      fontSize: 10,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ],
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
                                            final confirm =
                                                await showDialog<bool>(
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
                                                            Navigator.pop(
                                                              ctx,
                                                              false,
                                                            ),
                                                        child: const Text(
                                                          'Cancel',
                                                          style: TextStyle(
                                                            color:
                                                                Colors.white54,
                                                          ),
                                                        ),
                                                      ),
                                                      TextButton(
                                                        onPressed: () =>
                                                            Navigator.pop(
                                                              ctx,
                                                              true,
                                                            ),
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
                                                await supabaseService
                                                    .deleteMember(m['id']);
                                                _fetchMembers();
                                              } catch (e) {
                                                if (!context.mounted) return;
                                                setState(
                                                  () => _isLoading = false,
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      'Failed to delete: member might have active check-ins, payments, or music requests. Error: $e',
                                                    ),
                                                    backgroundColor: Colors.red,
                                                    duration: const Duration(
                                                      seconds: 4,
                                                    ),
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
                                                    'memberCode':
                                                        m['member_code'],
                                                    'amount': 'N/A',
                                                  },
                                                );
                                              },
                                            ),
                                            if (isExpired &&
                                                m['phone'] != null &&
                                                m['phone']
                                                    .toString()
                                                    .isNotEmpty &&
                                                !m['phone']
                                                    .toString()
                                                    .startsWith('NONE_'))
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
                                                    if (await canLaunchUrl(
                                                      webUrl,
                                                    )) {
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
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExpiryNotice() {
    final count = _expiredMemberCount;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF35191B),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFFF3B30).withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.notifications_active, color: Color(0xFFFF5A52)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                '$count ${count == 1 ? 'membership has' : 'memberships have'} expired. Check the red-highlighted member list.',
                style: GoogleFonts.inter(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
