import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/staff_dashboard/staff_dashboard_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Add imports
    if (!content.contains("import '../slots/slots_screen.dart';")) {
      content = content.replaceFirst(
        "import '../members/members_screen.dart';",
        "import '../members/members_screen.dart';\nimport '../slots/slots_screen.dart';"
      );
    }
    
    // Add state variables and initState
    final statePattern = RegExp(r"class _StaffDashboardScreenState extends State<StaffDashboardScreen> \{[\s\S]*?int _currentIndex = 0;");
    content = content.replaceFirst(statePattern, '''class _StaffDashboardScreenState extends State<StaffDashboardScreen> {
  int _currentIndex = 0;
  String? _staffRole;
  bool _isLoadingRole = true;

  @override
  void initState() {
    super.initState();
    _fetchStaffRole();
  }

  Future<void> _fetchStaffRole() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null && user.email != null) {
      try {
        final staffCodeExtracted = user.email!.split('@')[0];
        final data = await Supabase.instance.client
            .from('staff')
            .select('role')
            .eq('staff_code', staffCodeExtracted)
            .maybeSingle();
            
        if (mounted) {
          setState(() {
            _staffRole = data?['role']?.toString().toLowerCase() ?? 'staff';
            _isLoadingRole = false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _staffRole = 'staff';
            _isLoadingRole = false;
          });
        }
      }
    } else {
      if (mounted) {
        setState(() {
          _staffRole = 'staff';
          _isLoadingRole = false;
        });
      }
    }
  }''');

    // Update bottom nav builder
    final navPattern = RegExp(r"Widget _buildBottomNav\(\) \{([\s\S]*?)return Container\([\s\S]*?children: \[([\s\S]*?)\],[\s\S]*?\);[\s\S]*?\}");
    content = content.replaceFirst(navPattern, '''Widget _buildBottomNav() {
    final isTrainer = _staffRole == 'coach';

    return Container(
      padding: EdgeInsets.only(bottom: 24, top: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        border: Border(
          top: BorderSide(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (isTrainer)
            _navItem(0, Icons.calendar_month, Icons.calendar_month_outlined, 'Schedule', 'schedule') // We don't have schedule_active.png, so it falls back to icon
          else
            _navItem(0, Icons.people, Icons.people_outline, 'Members', 'members'),
            
          _scanButton(),
          
          _navItem(
            2,
            Icons.queue_music,
            Icons.queue_music_outlined,
            'Music',
            'music',
          ),
          _navItem(
            3,
            CupertinoIcons.gear_alt_fill,
            CupertinoIcons.gear_alt,
            'Settings',
            'settings',
          ),
        ],
      ),
    );
  }''');
  
    // Update build method IndexedStack
    final buildPattern = RegExp(r"IndexedStack\([\s\S]*?index: _currentIndex,[\s\S]*?children: \[([\s\S]*?)\],[\s\S]*?\),");
    content = content.replaceFirst(buildPattern, '''IndexedStack(
          index: _currentIndex,
          children: [
            _staffRole == 'coach' 
                ? const SlotsScreen() 
                : const MembersScreen(isOwner: false),
            const CheckInScreen(),
            const MusicQueueScreen(),
            const ProfileScreen(showBackButton: false),
          ],
        ),''');

    // Add loading indicator
    final scaffoldPattern = RegExp(r"return Scaffold\([\s\S]*?backgroundColor: Theme\.of\(context\)\.scaffoldBackgroundColor,[\s\S]*?body: SafeArea\(");
    content = content.replaceFirst(scaffoldPattern, '''return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: _isLoadingRole 
          ? Center(child: CircularProgressIndicator(color: Theme.of(context).colorScheme.primary))
          : SafeArea(''');

    file.writeAsStringSync(content);
  }
}
