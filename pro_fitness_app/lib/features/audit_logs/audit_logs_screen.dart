import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/supabase_service.dart';

class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  static const Color redColor = Color(0xFFFF3B30);
  static const Color greenColor = Color(0xFFA8E063);
  static const Color cyanColor = Color(0xFF00E5FF);
  static const Color yellowColor = Color(0xFFFFD54F);

  bool _isLoading = true;
  List<Map<String, dynamic>> _logs = [];
  String _searchQuery = '';
  String _selectedFilter = 'all'; // 'all', 'dues', 'members', 'deletions'
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchLogs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchLogs() async {
    setState(() => _isLoading = true);
    try {
      final data = await supabaseService.getAuditLogs(limit: 150);
      if (mounted) {
        setState(() {
          _logs = data;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filteredLogs {
    return _logs.where((log) {
      final action = (log['action'] ?? '').toString();
      final targetName = (log['target_name'] ?? '').toString();
      final actorName = (log['actor_name'] ?? '').toString();

      // Search filter
      final matchesSearch = _searchQuery.isEmpty ||
          action.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          targetName.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          actorName.toLowerCase().contains(_searchQuery.toLowerCase());

      if (!matchesSearch) return false;

      // Category filter
      if (_selectedFilter == 'dues') {
        return action == 'DUE_COLLECTED';
      } else if (_selectedFilter == 'members') {
        return action.startsWith('MEMBER_');
      } else if (_selectedFilter == 'deletions') {
        return action.contains('DELETED');
      }

      return true;
    }).toList();
  }

  Color _actionColor(String action) {
    if (action.contains('DELETED')) return redColor;
    if (action == 'DUE_COLLECTED' || action == 'MEMBER_REGISTERED') return greenColor;
    if (action == 'MEMBER_RENEWED') return cyanColor;
    if (action.contains('ANNOUNCEMENT')) return yellowColor;
    return const Color(0xFFFF5722);
  }

  IconData _actionIcon(String action) {
    if (action.contains('DELETED')) return Icons.delete_forever_rounded;
    if (action == 'DUE_COLLECTED') return Icons.payments_rounded;
    if (action == 'MEMBER_REGISTERED') return Icons.person_add_alt_1_rounded;
    if (action == 'MEMBER_RENEWED') return Icons.autorenew_rounded;
    if (action.contains('STAFF')) return Icons.badge_rounded;
    if (action.contains('ANNOUNCEMENT')) return Icons.campaign_rounded;
    return Icons.history_rounded;
  }

  String _formatActionName(String action) {
    return action.replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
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
                size: 18,
              ),
            ),
          ),
        ),
        title: Text(
          'ACTIVITY & AUDIT LOG',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 26,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70)),
            onPressed: _fetchLogs,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search & Filter Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                ),
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                onChanged: (val) => setState(() => _searchQuery = val.trim()),
                decoration: InputDecoration(
                  hintText: 'Search by action, member, staff...',
                  hintStyle: TextStyle(
                    color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.7),
                    fontSize: 13,
                  ),
                  prefixIcon: Icon(Icons.search, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 20),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),

          // Filter Chips Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Row(
              children: [
                _filterChip('all', 'All (${_logs.length})'),
                const SizedBox(width: 8),
                _filterChip('dues', 'Dues Collected'),
                const SizedBox(width: 8),
                _filterChip('members', 'Members'),
                const SizedBox(width: 8),
                _filterChip('deletions', 'Deletions'),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Audit Log List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFFF5722)),
                  )
                : _filteredLogs.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.security_outlined,
                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.3),
                              size: 64,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No audit records found',
                              style: GoogleFonts.inter(
                                color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Actions taken by staff/admin will automatically appear here',
                              style: GoogleFonts.inter(
                                color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.6),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchLogs,
                        color: const Color(0xFFFF5722),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: _filteredLogs.length,
                          itemBuilder: (context, index) {
                            final log = _filteredLogs[index];
                            return _buildLogCard(log);
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _filterChip(String filterKey, String label) {
    final isSelected = _selectedFilter == filterKey;
    return GestureDetector(
        onTap: () => setState(() => _selectedFilter = filterKey),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFFF5722) : Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFF5722)
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
    );
  }

  Widget _buildLogCard(Map<String, dynamic> log) {
    final String action = log['action'] ?? 'UNKNOWN_ACTION';
    final String targetName = log['target_name'] ?? log['target_type'] ?? '';
    final String actorName = log['actor_name'] ?? 'Super Admin';
    final String actorRole = (log['actor_role'] ?? 'owner').toString().toUpperCase();
    final dynamic rawDetails = log['details'];
    final String timeStr = log['created_at'] != null
        ? log['created_at'].toString().replaceFirst('T', ' ').split('.')[0]
        : '';

    final color = _actionColor(action);
    final icon = _actionIcon(action);

    String detailSnippet = '';
    if (rawDetails is Map) {
      final parts = <String>[];
      rawDetails.forEach((k, v) {
        if (v != null) parts.add('$k: $v');
      });
      detailSnippet = parts.join(' | ');
    }

    return Container(
      margin: EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Badge
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
                border: Border.all(color: color.withValues(alpha: 0.35), width: 1.5),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _formatActionName(action),
                          style: GoogleFonts.barlowCondensed(
                            color: color,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        timeStr,
                        style: GoogleFonts.inter(
                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Target Name
                  if (targetName.isNotEmpty)
                    Text(
                      targetName,
                      style: GoogleFonts.inter(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),

                  // Detail snippet
                  if (detailSnippet.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      detailSnippet,
                      style: GoogleFonts.inter(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),

                  // Actor info
                  Row(
                    children: [
                      Icon(Icons.shield_outlined, size: 12, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                      const SizedBox(width: 4),
                      Text(
                        'By: $actorName ($actorRole)',
                        style: GoogleFonts.inter(
                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}