import 'dart:io';

void main() {
  final apps = ['admin_app', 'pro_fitness_app', 'member_app', 'staff_app'];
  for (final app in apps) {
    final file = File('$app/lib/features/staff/staff_list_screen.dart');
    if (!file.existsSync()) continue;

    String content = file.readAsStringSync();

    // 1. Remove the appBar
    final appBarRegex = RegExp(r'appBar:\s*canPop\s*\?\s*AppBar\([\s\S]*?\)[\s\S]*?:\s*null,');
    content = content.replaceAll(appBarRegex, '');

    // 2. Replace the row in the body header
    final headerRegex = RegExp(r"if\s*\(!canPop\)\s*Text\(\s*'Staff'[\s\S]*?else\s*const\s*SizedBox\.shrink\(\),");
    final replacement = '''
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (canPop)
                        Padding(
                          padding: const EdgeInsets.only(right: 12.0),
                          child: InkWell(
                            onTap: () => Navigator.pop(context),
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_back_ios_new,
                                color: Theme.of(context).colorScheme.onSurface,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      Text(
                        'STAFF',
                        style: GoogleFonts.bebasNeue(
                          color: Theme.of(context).colorScheme.onSurface,
                          fontSize: 34,
                          letterSpacing: 1.5,
                        ),
                      ),
                    ],
                  ),
''';
    content = content.replaceAll(headerRegex, replacement);

    file.writeAsStringSync(content);
  }
}
