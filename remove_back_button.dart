import 'dart:io';

void main() async {
  final file = File('lib/features/music_queue/music_queue_screen.dart');
  var content = await file.readAsString();
  
  var orig = '''
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'MUSIC QUEUE',
          style: GoogleFonts.bebasNeue(
            color: Colors.white,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => context.pop(),
        ),
      ),
''';

  var replacement = '''
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'MUSIC QUEUE',
          style: GoogleFonts.bebasNeue(
            color: Colors.white,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
      ),
''';

  content = content.replaceFirst(orig, replacement);
  
  await file.writeAsString(content);
}
