import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/auth/staff_login_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    final oldText = '''Text(
                  'New staff? Ask your Super Admin for your 6-digit registration code to setup your account.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.38),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),''';
                
    final newWidget = '''Column(
                  children: [
                    Text(
                      'Got your 6-digit registration code?',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => context.push('/setup'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        backgroundColor: const Color(0xFFFF5722).withValues(alpha: 0.1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFFF5722), width: 1.5),
                        ),
                      ),
                      child: Text(
                        'SETUP ACCOUNT',
                        style: GoogleFonts.bebasNeue(
                          color: const Color(0xFFFF5722),
                          fontSize: 18,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ],
                ),''';
                
    content = content.replaceFirst(oldText, newWidget);
    file.writeAsStringSync(content);
  }
}
