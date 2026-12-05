import 'dart:io';

void main() {
  final file = File('staff_app/lib/features/auth/staff_setup_screen.dart');
  if (file.existsSync()) {
    String content = file.readAsStringSync();
    
    // Replace the plain AppBar with the Profile-style AppBar
    final oldAppBar = '''        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Theme.of(context).colorScheme.onSurface),
            onPressed: () => context.pop(),
          ),
        ),''';
        
    final newAppBar = '''        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: Padding(
            padding: const EdgeInsets.only(left: 16.0, top: 8.0, bottom: 8.0),
            child: InkWell(
              onTap: () => context.pop(),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: Theme.of(context).appBarTheme.foregroundColor,
                  size: 20,
                ),
              ),
            ),
          ),
          title: Text(
            'SET UP ACCOUNT',
            style: GoogleFonts.bebasNeue(
              color: Theme.of(context).appBarTheme.foregroundColor,
              fontSize: 28,
              letterSpacing: 1.0,
            ),
          ),
          centerTitle: false,
        ),''';
        
    content = content.replaceFirst(oldAppBar, newAppBar);
    
    // Remove the large "SET UP ACCOUNT" from the body
    final titlePattern = RegExp(r"Text\(\s*'SET UP ACCOUNT',\s*style:\s*GoogleFonts\.bebasNeue\([\s\S]*?letterSpacing:\s*1\.5,\s*\),\s*\),\s*const SizedBox\(height: 8\),");
    content = content.replaceFirst(titlePattern, '');
    
    file.writeAsStringSync(content);
  }
}
