import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _supabaseUrl = String.fromEnvironment(
  'SUPABASE_URL',
  defaultValue: 'https://wrehxmpfieccblhpsjxr.supabase.co',
);
const _supabaseAnonKey = String.fromEnvironment(
  'SUPABASE_ANON_KEY',
  defaultValue: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6IndyZWh4bXBmaWVjY2JsaHBzanhyIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODc3NTIxNzUsImV4cCI6MjEwMzMyODE3NX0.Ib1TfJAA8ets7hSS_2-Ikz0AcVgxFY74RPFa4sQyfes',
);

const _background = Color(0xFF0A0A0A);
const _surface = Color(0xFF1C1C1E);
const _accent = Color(0xFFFF5722);
const _muted = Color(0xFF8E8E93);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: _supabaseUrl,
    publishableKey: _supabaseAnonKey,
  );
  runApp(const ProFitnessSuperAdminApp());
}

class ProFitnessSuperAdminApp extends StatelessWidget {
  const ProFitnessSuperAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pro Fitness Super Admin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: _background,
        colorScheme: const ColorScheme.dark(
          primary: _accent,
          surface: _surface,
          onSurface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _background,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: _surface,
          hintStyle: const TextStyle(color: _muted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const _SessionGate(),
    );
  }
}

class _SessionGate extends StatelessWidget {
  const _SessionGate();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: Supabase.instance.client.auth.onAuthStateChange,
      builder: (context, snapshot) {
        return Supabase.instance.client.auth.currentSession == null
            ? const SuperAdminLoginScreen()
            : const AdminManagementScreen();
      },
    );
  }
}

class SuperAdminLoginScreen extends StatefulWidget {
  const SuperAdminLoginScreen({super.key});

  @override
  State<SuperAdminLoginScreen> createState() => _SuperAdminLoginScreenState();
}

class _SuperAdminLoginScreenState extends State<SuperAdminLoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _hidePassword = true;

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      _showMessage('Enter your email and password.');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (error) {
      _showMessage(error.message);
    } catch (error) {
      _showMessage('Could not sign in: $error');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: (size.width * 0.07).clamp(20.0, 32.0),
            vertical: size.height < 700 ? 20 : 40,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: size.height < 700 ? 18 : 54),
                  const Icon(Icons.fitness_center, color: _accent, size: 52),
                  const SizedBox(height: 22),
                  Text(
                    'SUPER ADMIN',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.bebasNeue(
                      color: Colors.white,
                      fontSize: (size.width * 0.12).clamp(34.0, 46.0),
                      letterSpacing: 1.5,
                    ),
                  ),
                  Text(
                    'Sign in to manage authorized admins',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(color: _muted, fontSize: 14),
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Email address',
                      prefixIcon: Icon(Icons.email_outlined, color: _muted),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _passwordController,
                    obscureText: _hidePassword,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock_outline, color: _muted),
                      suffixIcon: IconButton(
                        onPressed: () =>
                            setState(() => _hidePassword = !_hidePassword),
                        icon: Icon(
                          _hidePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: _muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox.square(
                              dimension: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'LOGIN',
                              style: GoogleFonts.bebasNeue(fontSize: 22),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminManagementScreen extends StatefulWidget {
  const AdminManagementScreen({super.key});

  @override
  State<AdminManagementScreen> createState() => _AdminManagementScreenState();
}

class _AdminManagementScreenState extends State<AdminManagementScreen> {
  List<Map<String, dynamic>> _admins = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadAdmins();
  }

  Future<Map<String, dynamic>> _callFunction(Map<String, dynamic> body) async {
    late final FunctionResponse response;
    try {
      response = await Supabase.instance.client.functions.invoke(
        'admin-management',
        body: body,
      );
    } catch (error) {
      final errorMessage = error.toString().toLowerCase();
      if (errorMessage.contains('status: 0') &&
          errorMessage.contains('fetch')) {
        throw Exception(
          'Could not reach the Supabase Edge Function. Check your internet '
          'connection and make sure admin-management is deployed to the '
          'configured Supabase project.',
        );
      }
      rethrow;
    }
    final data = response.data;
    if (response.status < 200 || response.status >= 300) {
      final error = data is Map ? data['error'] : null;
      throw Exception(
        error?.toString() ?? 'Request failed (${response.status}).',
      );
    }
    if (data is! Map) throw Exception('Unexpected server response.');
    return Map<String, dynamic>.from(data);
  }

  Future<void> _loadAdmins() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    try {
      final result = await _callFunction({'action': 'list_admins'});
      if (!mounted) return;
      setState(() {
        _admins = List<Map<String, dynamic>>.from(
          (result['admins'] as List<dynamic>? ?? const []).map(
            (item) => Map<String, dynamic>.from(item as Map),
          ),
        );
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<bool> _createAdmin(
    String fullName,
    String email,
    String password,
    String confirmPassword,
  ) async {
    try {
      final result = await _callFunction({
        'action': 'create_admin',
        'full_name': fullName,
        'email': email,
        'password': password,
        'confirm_password': confirmPassword,
      });
      final admin = Map<String, dynamic>.from(result['admin'] as Map);
      if (!mounted) return false;
      setState(() {
        _admins.insert(0, admin);
      });
      _showMessage('Admin created successfully.');
      return true;
    } catch (error) {
      _showMessage(error.toString().replaceFirst('Exception: ', ''));
      return false;
    }
  }

  void _showCreateDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController(
      text: passwordController.text,
    );
    var hidePassword = true;
    var hideConfirmPassword = true;
    var isSubmitting = false;

    showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: _surface,
          title: Text(
            'ADD ADMIN',
            style: GoogleFonts.bebasNeue(color: Colors.white, fontSize: 26),
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    textCapitalization: TextCapitalization.words,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Full name'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: 'Email'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: hidePassword,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Password',
                      helperText: 'Set a password (minimum 12 characters)',
                      suffixIcon: IconButton(
                        tooltip: hidePassword
                            ? 'Show password'
                            : 'Hide password',
                        onPressed: () =>
                            setDialogState(() => hidePassword = !hidePassword),
                        icon: Icon(
                          hidePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: _muted,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: confirmPasswordController,
                    obscureText: hideConfirmPassword,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: 'Confirm password',
                      suffixIcon: IconButton(
                        tooltip: hideConfirmPassword
                            ? 'Show confirmation'
                            : 'Hide confirmation',
                        onPressed: () => setDialogState(
                          () => hideConfirmPassword = !hideConfirmPassword,
                        ),
                        icon: Icon(
                          hideConfirmPassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                          color: _muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSubmitting
                  ? null
                  : () => Navigator.pop(dialogContext),
              child: const Text('CANCEL', style: TextStyle(color: _muted)),
            ),
            ElevatedButton(
              onPressed: isSubmitting
                  ? null
                  : () async {
                      final name = nameController.text.trim();
                      final email = emailController.text.trim();
                      final password = passwordController.text;
                      if (name.isEmpty || email.isEmpty || password.isEmpty) {
                        _showMessage(
                          'Enter the admin name, email, and password.',
                        );
                        return;
                      }
                      if (password.length < 12) {
                        _showMessage(
                          'The password must be at least 12 characters.',
                        );
                        return;
                      }
                      if (password != confirmPasswordController.text) {
                        _showMessage('The passwords do not match.');
                        return;
                      }
                      setDialogState(() => isSubmitting = true);
                      final created = await _createAdmin(
                        name,
                        email,
                        password,
                        confirmPasswordController.text,
                      );
                      if (created && dialogContext.mounted) {
                        Navigator.pop(dialogContext);
                      } else if (dialogContext.mounted) {
                        setDialogState(() => isSubmitting = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: Colors.white,
              ),
              child: isSubmitting
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('CREATE'),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameController.dispose();
      emailController.dispose();
      passwordController.dispose();
      confirmPasswordController.dispose();
    });
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _logout() async {
    await Supabase.instance.client.auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'ADMIN ACCOUNTS',
          style: GoogleFonts.bebasNeue(letterSpacing: 1, fontSize: 25),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadAdmins,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Log out',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add admin'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: _accent))
                : _loadError != null
                ? _ErrorState(message: _loadError!, onRetry: _loadAdmins)
                : _admins.isEmpty
                ? const Center(
                    child: Text(
                      'No admins have been added yet.',
                      style: TextStyle(color: _muted),
                    ),
                  )
                : RefreshIndicator(
                    color: _accent,
                    onRefresh: _loadAdmins,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                      itemCount: _admins.length,
                      itemBuilder: (context, index) {
                        final admin = _admins[index];
                        return _AdminTile(admin: admin);
                      },
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _AdminTile extends StatelessWidget {
  const _AdminTile({required this.admin});

  final Map<String, dynamic> admin;

  @override
  Widget build(BuildContext context) {
    final name = (admin['full_name'] ?? 'Admin').toString();
    final email = (admin['email'] ?? '').toString();
    return Card(
      color: _surface,
      margin: const EdgeInsets.symmetric(vertical: 7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: _accent.withValues(alpha: 0.18),
              child: Text(
                name.isEmpty ? 'A' : name[0].toUpperCase(),
                style: const TextStyle(
                  color: _accent,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    email,
                    style: GoogleFonts.inter(color: _muted, fontSize: 13),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.key, size: 16, color: _accent),
                      const SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Password set by super admin',
                          style: GoogleFonts.inter(color: _muted, fontSize: 13),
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

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: _accent, size: 40),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: onRetry,
              child: const Text('TRY AGAIN', style: TextStyle(color: _accent)),
            ),
          ],
        ),
      ),
    );
  }
}
