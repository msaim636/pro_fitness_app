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
  // UI Tokens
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
          (_selectedFilter == 'expired' && m['status'] == 'expired') ||
          (_selectedFilter == 'dues' &&
              m['due_amount'] != null &&
              (m['due_amount'] as num) > 0);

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

  void _showCollectDueDialog(
    BuildContext context,
    Map<String, dynamic> member,
  ) {
    final double remainingDue =
        ((member['due_amount'] ?? 0) as num).toDouble();
    final amountController =
        TextEditingController(text: remainingDue.toInt().toString());
    String paymentMethod = 'cash';
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogCtx, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: BoxConstraints(maxWidth: 400),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD54F)
                                    .withValues(alpha: 0.15),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.payments_rounded,
                                color: Color(0xFFFFD54F),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              'COLLECT DUE',
                              style: GoogleFonts.bebasNeue(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 24,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogCtx),
                          child: Container(
                            padding: EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                              size: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).scaffoldBackgroundColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  member['name'] ?? 'Member',
                                  style: GoogleFonts.inter(
                                    color: Theme.of(context).colorScheme.onSurface,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  'Current Due: Rs. ${remainingDue.toInt()}',
                                  style: GoogleFonts.inter(
                                    color: const Color(0xFFFFD54F),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'AMOUNT RECEIVED (RS.)',
                      style: GoogleFonts.inter(
                        color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: amountController,
                      keyboardType: TextInputType.number,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'PAYMENT METHOD',
                      style: GoogleFonts.inter(
                        color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: paymentMethod,
                      dropdownColor: Theme.of(context).cardColor,
                      style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: Theme.of(context).scaffoldBackgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                      items: ['cash', 'easypaisa', 'jazzcash']
                          .map(
                            (m) => DropdownMenuItem(
                              value: m,
                              child: Text(m.toUpperCase()),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) paymentMethod = val;
                      },
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFF5722),
                          foregroundColor: Theme.of(context).colorScheme.onSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                final collected = double.tryParse(
                                        amountController.text.trim()) ??
                                    0.0;
                                if (collected <= 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content:
                                          Text('Please enter a valid amount.'),
                                    ),
                                  );
                                  return;
                                }
                                setDialogState(() => isSubmitting = true);
                                try {
                                  await supabaseService.collectDue(
                                    memberId: member['id'].toString(),
                                    memberName:
                                        member['name']?.toString() ?? 'Member',
                                    amount: collected,
                                    paymentMethod: paymentMethod,
                                  );
                                  if (!context.mounted) return;
                                  Navigator.pop(dialogCtx);
                                  _fetchMembers();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Rs. ${collected.toInt()} collected from ${member['name']}!',
                                      ),
                                      backgroundColor:
                                          const Color(0xFFA8E063),
                                    ),
                                  );
                                } catch (e) {
                                  setDialogState(() => isSubmitting = false);
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Error: $e'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              },
                        child: isSubmitting
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : Text(
                                'Confirm Collection',
                                style: GoogleFonts.inter(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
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

  Widget _buildEditButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _isEditing = !_isEditing;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: _isEditing ? const Color(0xFFFF5722) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _isEditing
                  ? const Color(0xFFFF5722)
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: _isEditing
                ? [
                    BoxShadow(
                      color: const Color(0xFFFF5722).withValues(alpha: 0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _isEditing ? Icons.close : Icons.edit,
                color: _isEditing ? const Color(0xFFFF5722) : Theme.of(context).colorScheme.onSurface,
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                _isEditing ? 'Cancel' : 'Edit',
                style: GoogleFonts.outfit(
                  color: _isEditing ? const Color(0xFFFF5722) : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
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
          heroTag: 'members_fab',
          backgroundColor: const Color(0xFFFF5722),
          onPressed: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RegistrationScreen(),
              ),
            );
            _fetchMembers();
          },
          child: Icon(Icons.person_add, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Members',
                    style: GoogleFonts.bebasNeue(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 34,
                      letterSpacing: 1.5,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildEditButton(),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFF5722).withValues(alpha: 0.3),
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
                                    text: '${_filteredMembers.length} ',
                                    style: GoogleFonts.inter(
                                      color: Theme.of(context).colorScheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  TextSpan(
                                    text: _filteredMembers.length == 1
                                        ? 'Member'
                                        : 'Members',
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
                          hintText: 'Search members...',
                          hintStyle: GoogleFonts.inter(
                            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            fontSize: 14,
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
                  const SizedBox(width: 10),
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      setState(() {
                        _selectedFilter = value;
                      });
                    },
                    color: Theme.of(context).cardColor,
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
                                ? const Color(0xFFFF5722)
                                : Theme.of(context).colorScheme.onSurface,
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
                                : Theme.of(context).colorScheme.onSurface,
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
                                ? const Color(0xFFFF5722)
                                : Theme.of(context).colorScheme.onSurface,
                            fontWeight: _selectedFilter == 'expired'
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                      PopupMenuItem(
                        value: 'dues',
                        child: Text(
                          'Pending Dues',
                          style: GoogleFonts.inter(
                            color: _selectedFilter == 'dues'
                                ? Color(0xFFFFD54F)
                                : Theme.of(context).colorScheme.onSurface,
                            fontWeight: _selectedFilter == 'dues'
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
                        color: const Color(0xFFFF5722),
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

            if (_isEditing)
              Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.red.withValues(alpha: 0.28),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_sweep_outlined,
                      color: Colors.redAccent,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Edit mode active: Tap the trash icon to remove members.',
                        style: GoogleFonts.inter(
                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.9),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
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
                        style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: _filteredMembers.length,
                      itemBuilder: (_, index) {
                        final m = _filteredMembers[index];
                        final name = m['name'] ?? 'Unknown';
                        final plan = (m['plan_type'] ?? '')
                            .toString()
                            .toUpperCase();
                        final initials = name.toString().isNotEmpty
                            ? name.toString().substring(0, 1).toUpperCase()
                            : '?';

                        Color itemColor = const Color(0xFFFF5722);
                        if (m['status'] == 'active') {
                          itemColor = greenColor;
                        } else if (m['status'] == 'expired') {
                          itemColor = const Color(0xFFFF5722);
                        }

                        return GestureDetector(
                          onTap: () => _showRenewalBottomSheet(context, m),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardColor,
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
                                          color: Theme.of(context).colorScheme.onSurface,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Text(
                                            plan,
                                            style: GoogleFonts.inter(
                                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                              fontSize: 12,
                                            ),
                                          ),
                                          if (((m['due_amount'] ?? 0) as num) > 0) ...[
                                            const SizedBox(width: 8),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 1.5,
                                              ),
                                              decoration: BoxDecoration(
                                                color: const Color(0xFFFFD54F)
                                                    .withValues(alpha: 0.15),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: const Color(0xFFFFD54F)
                                                      .withValues(alpha: 0.35),
                                                  width: 0.8,
                                                ),
                                              ),
                                              child: Text(
                                                '⚠️ Due: Rs. ${((m['due_amount'] ?? 0) as num).toInt()}',
                                                style: GoogleFonts.inter(
                                                  color: const Color(0xFFFFD54F),
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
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
                                      final confirm = await showDialog<bool>(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          backgroundColor: Theme.of(context).cardColor,
                                          title: Text(
                                            'Delete Member?',
                                            style: GoogleFonts.inter(
                                              color: Theme.of(context).colorScheme.onSurface,
                                            ),
                                          ),
                                          content: Text(
                                            'Are you sure you want to delete $name?',
                                            style: GoogleFonts.inter(
                                              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () =>
                                                  Navigator.pop(ctx, false),
                                              child: Text(
                                                'Cancel',
                                                style: TextStyle(
                                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54),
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
                                            memberName: name,
                                          );
                                          _fetchMembers();
                                        } catch (e) {
                                          setState(() => _isLoading = false);
                                          if (!context.mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text(
                                                'Failed to delete member: $e',
                                              ),
                                              backgroundColor: Colors.red,
                                              duration:
                                                  const Duration(seconds: 4),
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
                                      if (((m['due_amount'] ?? 0) as num) > 0)
                                        IconButton(
                                          icon: const Icon(
                                            Icons.payments_rounded,
                                            color: Color(0xFFFFD54F),
                                            size: 20,
                                          ),
                                          tooltip: 'Collect Due',
                                          onPressed: () =>
                                              _showCollectDueDialog(
                                            context,
                                            m,
                                          ),
                                        ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.qr_code_2,
                                          color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70),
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
                                      if (m['phone'] != null &&
                                          m['phone'].toString().isNotEmpty &&
                                          !m['phone'].toString().startsWith(
                                            'NONE_',
                                          ) &&
                                          (m['status'] == 'expired' ||
                                              ((m['due_amount'] ?? 0) as num) >
                                                  0))
                                        IconButton(
                                          icon: const Icon(
                                            Icons.message,
                                            color: Color(0xFF25D366),
                                          ),
                                          tooltip: 'Send WhatsApp Reminder',
                                          onPressed: () async {
                                            final phone = m['phone']
                                                .toString()
                                                .replaceAll(
                                                  RegExp(r'[^0-9]'),
                                                  '',
                                                );
                                            final double due =
                                                ((m['due_amount'] ?? 0) as num)
                                                    .toDouble();
                                            final msg = due > 0
                                                ? 'Hello $name, this is a reminder from Pro Fitness Studio regarding your pending membership balance of Rs. ${due.toInt()}. Please clear your dues at your earliest convenience. Thank you!'
                                                : 'Hello $name, your gym membership at Pro Fitness Studio has expired. Please renew it to continue your fitness journey!';
                                            final text =
                                                Uri.encodeComponent(msg);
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
                                        Icon(
                                          Icons.chevron_right,
                                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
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