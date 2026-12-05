import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/supabase_service.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  static const Color redColor = Color(0xFFFF3B30);
  static const Color cyanColor = Color(0xFF00E5FF);
  static const Color yellowColor = Color(0xFFFFD54F);
  static const Color greenColor = Color(0xFFA8E063);

  bool _isLoading = true;
  List<Map<String, dynamic>> _announcements = [];
  String _selectedFilter = 'all'; // 'all', 'active', 'inactive'

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
  }

  Future<void> _fetchAnnouncements() async {
    setState(() => _isLoading = true);
    try {
      final data = await supabaseService.getAnnouncements();
      if (mounted) {
        setState(() {
          _announcements = data;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<Map<String, dynamic>> get _filteredAnnouncements {
    if (_selectedFilter == 'active') {
      return _announcements.where((a) => a['is_active'] == true).toList();
    } else if (_selectedFilter == 'inactive') {
      return _announcements.where((a) => a['is_active'] == false).toList();
    }
    return _announcements;
  }

  Color _categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'urgent':
        return redColor;
      case 'holiday':
        return yellowColor;
      case 'facility':
        return cyanColor;
      case 'event':
        return const Color(0xFFBD00FF);
      default:
        return const Color(0xFFFF5722);
    }
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'urgent':
        return Icons.warning_amber_rounded;
      case 'holiday':
        return Icons.celebration_rounded;
      case 'facility':
        return Icons.build_circle_outlined;
      case 'event':
        return Icons.event_available_rounded;
      default:
        return Icons.campaign_rounded;
    }
  }

  void _showAddAnnouncementDialog() {
    final titleController = TextEditingController();
    final messageController = TextEditingController();
    String category = 'General';
    String priority = 'normal';
    bool isSubmitting = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Container(
                constraints: BoxConstraints(maxWidth: 420),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.all(24),
                child: SingleChildScrollView(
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
                                  color: const Color(0xFFFF5722).withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.campaign_rounded,
                                  color: Color(0xFFFF5722),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                'NEW NOTICE',
                                style: GoogleFonts.bebasNeue(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontSize: 24,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(dialogContext),
                            child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.close, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 18),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // Title
                      Text(
                        'NOTICE TITLE',
                        style: GoogleFonts.inter(
                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: titleController,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'e.g., Gym Closed This Sunday',
                          hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.6)),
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

                      // Category Chips
                      Text(
                        'CATEGORY',
                        style: GoogleFonts.inter(
                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          'General',
                          'Urgent',
                          'Holiday',
                          'Facility',
                          'Event',
                        ].map((cat) {
                          final isSelected = category == cat;
                          final color = _categoryColor(cat);
                          return GestureDetector(
                            onTap: () => setDialogState(() {
                              category = cat;
                              if (cat == 'Urgent') priority = 'urgent';
                            }),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? color.withValues(alpha: 0.2)
                                    : Theme.of(context).scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected
                                      ? color
                                      : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                                  width: 1.2,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _categoryIcon(cat),
                                    size: 14,
                                    color: isSelected ? color : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    cat,
                                    style: GoogleFonts.inter(
                                      color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                      fontSize: 12,
                                      fontWeight: isSelected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      // Message
                      Text(
                        'MESSAGE',
                        style: GoogleFonts.inter(
                          color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: messageController,
                        maxLines: 4,
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Write the announcement details for all members...',
                          hintStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.6)),
                          filled: true,
                          fillColor: Theme.of(context).scaffoldBackgroundColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.all(14),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Action Button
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
                                  final title = titleController.text.trim();
                                  final message = messageController.text.trim();
                                  if (title.isEmpty || message.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Please fill in title and message.'),
                                      ),
                                    );
                                    return;
                                  }

                                  setDialogState(() => isSubmitting = true);
                                  try {
                                    await supabaseService.createAnnouncement(
                                      title: title,
                                      message: message,
                                      category: category,
                                      priority: priority,
                                    );
                                    if (dialogContext.mounted) {
                                      Navigator.pop(dialogContext);
                                    }
                                    if (!mounted) return;
                                    _fetchAnnouncements();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Announcement posted successfully!'),
                                        backgroundColor: greenColor,
                                      ),
                                    );
                                  } catch (e) {
                                    setDialogState(() => isSubmitting = false);
                                    if (!mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Error: $e'),
                                        backgroundColor: redColor,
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
                                  'Post Announcement',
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
              ),
            );
          },
        );
      },
    );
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
          'GYM NOTICE BOARD',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 26,
            letterSpacing: 1.2,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70)),
            onPressed: _fetchAnnouncements,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFFFF5722),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(
          'NEW NOTICE',
          style: GoogleFonts.bebasNeue(fontSize: 16, letterSpacing: 0.8),
        ),
        onPressed: _showAddAnnouncementDialog,
      ),
      body: Column(
        children: [
          // Filter Tabs
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Row(
              children: [
                _filterChip('all', 'All Notices (${_announcements.length})'),
                const SizedBox(width: 8),
                _filterChip(
                  'active',
                  'Active (${_announcements.where((a) => a['is_active'] == true).length})',
                ),
                const SizedBox(width: 8),
                _filterChip(
                  'inactive',
                  'Archived (${_announcements.where((a) => a['is_active'] == false).length})',
                ),
              ],
            ),
          ),

          // Notices List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFFFF5722)),
                  )
                : _filteredAnnouncements.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.campaign_outlined,
                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.4),
                              size: 64,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No announcements yet',
                              style: GoogleFonts.inter(
                                color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Post gym notices to notify all members',
                              style: GoogleFonts.inter(
                                color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey).withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _fetchAnnouncements,
                        color: const Color(0xFFFF5722),
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                          itemCount: _filteredAnnouncements.length,
                          itemBuilder: (context, index) {
                            final notice = _filteredAnnouncements[index];
                            return _buildAnnouncementCard(notice);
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
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFFF5722)
                  : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.06),
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.inter(
              color: isSelected ? Colors.white : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ),
    );
  }

  Widget _buildAnnouncementCard(Map<String, dynamic> notice) {
    final String id = notice['id'].toString();
    final String title = notice['title'] ?? 'Notice';
    final String message = notice['message'] ?? '';
    final String category = notice['category'] ?? 'General';
    final bool isActive = notice['is_active'] ?? true;
    final String author = notice['created_by_name'] ?? 'Super Admin';
    final String dateStr = notice['created_at'] != null
        ? notice['created_at'].toString().split('T')[0]
        : '';
    final color = _categoryColor(category);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isActive
              ? color.withValues(alpha: 0.35)
              : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.05),
          width: 1.2,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Row: Category tag + Active Toggle + Delete
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: color.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_categoryIcon(category), size: 12, color: color),
                      const SizedBox(width: 5),
                      Text(
                        category.toUpperCase(),
                        style: GoogleFonts.inter(
                          color: color,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                Text(
                  isActive ? 'ACTIVE' : 'INACTIVE',
                  style: GoogleFonts.inter(
                    color: isActive ? greenColor : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Transform.scale(
                  scale: 0.75,
                  child: Switch(
                    value: isActive,
                    activeTrackColor: greenColor.withValues(alpha: 0.4),
                    activeThumbColor: greenColor,
                    inactiveThumbColor: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                    inactiveTrackColor: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.1),
                    onChanged: (val) async {
                      try {
                        await supabaseService.toggleAnnouncement(
                          id,
                          val,
                          title: title,
                        );
                        if (!mounted) return;
                        _fetchAnnouncements();
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error updating: $e')),
                        );
                      }
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: Theme.of(context).cardColor,
                        title: Text(
                          'Delete Notice?',
                          style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface),
                        ),
                        content: Text(
                          'Are you sure you want to delete "$title"?',
                          style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.70)),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text('Cancel', style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.54))),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete', style: TextStyle(color: Colors.red)),
                          ),
                        ],
                      ),
                    );

                    if (confirm == true) {
                      await supabaseService.deleteAnnouncement(id, title: title);
                      _fetchAnnouncements();
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Title
            Text(
              title,
              style: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),

            // Message body
            Text(
              message,
              style: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.8),
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 12),

            // Footer info
            Row(
              children: [
                Icon(Icons.person_outline, size: 13, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                const SizedBox(width: 4),
                Text(
                  author,
                  style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), fontSize: 11),
                ),
                const Spacer(),
                Icon(Icons.calendar_today, size: 12, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                const SizedBox(width: 4),
                Text(
                  dateStr,
                  style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}