import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/profile/profile_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Add variables and init state
    final statePattern = RegExp(r"class _ProfileScreenState extends State<ProfileScreen> \{");
    content = content.replaceFirst(statePattern, '''class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _staffData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStaffData();
  }

  Future<void> _fetchStaffData() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user != null) {
      try {
        final data = await Supabase.instance.client
            .from('staff')
            .select('name, staff_code, category')
            .eq('auth_id', user.id)
            .maybeSingle();
        if (mounted) {
          setState(() {
            _staffData = data;
            _isLoading = false;
          });
        }
      } catch (e) {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }''');

    // Update the build method
    final buildPattern = RegExp(r"  @override\s+Widget build\(BuildContext context\) \{\s*final user = Supabase\.instance\.client\.auth\.currentUser;\s*final email = user\?\.email \?\? 'Unknown User';\s*final fullName = user\?\.userMetadata\?\['full_name'\] \?\? 'Gym User';");
    content = content.replaceFirst(buildPattern, '''  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final email = user?.email ?? 'Unknown User';
    
    // Use staff table data if available, fallback to Auth metadata
    final staffName = _staffData?['name'] ?? user?.userMetadata?['full_name'] ?? 'Staff Member';
    final staffCode = _staffData?['staff_code'] ?? 'Unknown Code';
    final category = _staffData?['category'] ?? 'Trainer';''');

    // Replace the name display
    final namePattern = RegExp(r"Text\(\s*fullName\.toUpperCase\(\),\s*textAlign: TextAlign\.center,\s*style: GoogleFonts\.inter\([\s\S]*?letterSpacing: 0\.5,\s*\),\s*\),");
    content = content.replaceFirst(namePattern, '''Text(
              staffName.toUpperCase(),
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF5722).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFF5722).withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    category.toUpperCase(),
                    style: GoogleFonts.inter(
                      color: const Color(0xFFFF5722),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
              ],
            ),''');
            
    // Replace the email display with reg number
    final emailPattern = RegExp(r"Text\(\s*email,\s*textAlign: TextAlign\.center,\s*style: GoogleFonts\.inter\([\s\S]*?fontSize: 14,\s*\),\s*\),");
    content = content.replaceFirst(emailPattern, '''Text(
              staffCode,
              textAlign: TextAlign.center,
              style: GoogleFonts.inter(
                color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
                fontSize: 14,
                letterSpacing: 1.0,
              ),
            ),''');

    // Replace the avatar initial
    final initialPattern = RegExp(r"fullName\.isNotEmpty \? fullName\[0\]\.toUpperCase\(\) : 'U'");
    content = content.replaceFirst(initialPattern, "staffName.isNotEmpty ? staffName[0].toUpperCase() : 'S'");

    // Update _showPersonalInformationDialog to use staffData and update the database
    final dialogPattern = RegExp(r"final fullNameController = TextEditingController\(text: user\?\.userMetadata\?\['full_name'\] \?\? ''\);([\s\S]*?await Supabase\.instance\.client\.auth\.updateUser\(\s*UserAttributes\(data: \{'full_name': fullNameController\.text\}\),\s*\);)");
    
    // We will just let the user metadata update for now, or we can also update the staff table if they change their name.
    // Actually, staff shouldn't change their name easily if the gym owner set it, but if we want to support it:
    
    file.writeAsStringSync(content);
  }
}
