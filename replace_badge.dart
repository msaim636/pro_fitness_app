import 'dart:io';

void main() {
  final apps = ['pro_fitness_app', 'admin_app', 'member_app', 'staff_app'];

  final String targetBlock = '''
                                              // 2. Role / Category Badge
                                              Builder(
                                                builder: (context) {
                                                  final bg = isTrainer
                                                      ? const Color(0xFF0284C7).withValues(alpha: 0.15)
                                                      : const Color(0xFF7C3AED).withValues(alpha: 0.15);
                                                  final border = isTrainer
                                                      ? const Color(0xFF38BDF8).withValues(alpha: 0.4)
                                                      : const Color(0xFFA78BFA).withValues(alpha: 0.4);
                                                  final textColor = isTrainer
                                                      ? const Color(0xFF38BDF8)
                                                      : const Color(0xFFA78BFA);
                                                  final icon = isTrainer
                                                      ? Icons.fitness_center_rounded
                                                      : Icons.manage_accounts_rounded;
                                                  final roleText = isTrainer
                                                      ? 'Trainer'
                                                      : 'Management Staff';

                                                  return Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3.5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: bg,
                                                      borderRadius: BorderRadius.circular(6),
                                                      border: Border.all(color: border),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          icon,
                                                          size: 11,
                                                          color: textColor,
                                                        ),
                                                        const SizedBox(width: 4),
                                                        Text(
                                                          roleText,
                                                          style: GoogleFonts.inter(
                                                            color: textColor,
                                                            fontSize: 11,
                                                            fontWeight: FontWeight.w700,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
''';

  final String replacementBlock = '''
                                              // 2. Role / Category Badge (Pyara sa design)
                                              Builder(
                                                builder: (context) {
                                                  final isTrainer = category == 'Trainer';
                                                  final colors = isTrainer
                                                      ? [const Color(0xFF38BDF8), const Color(0xFF0284C7)]
                                                      : [const Color(0xFFA78BFA), const Color(0xFF7C3AED)];
                                                  final icon = isTrainer
                                                      ? Icons.fitness_center_rounded
                                                      : Icons.manage_accounts_rounded;
                                                  final roleText = isTrainer
                                                      ? 'Trainer'
                                                      : 'Management Staff';

                                                  return Container(
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                      vertical: 4.5,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      gradient: LinearGradient(
                                                        colors: colors,
                                                        begin: Alignment.topLeft,
                                                        end: Alignment.bottomRight,
                                                      ),
                                                      borderRadius: BorderRadius.circular(20),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color: colors[1].withValues(alpha: 0.3),
                                                          blurRadius: 4,
                                                          offset: const Offset(0, 2),
                                                        ),
                                                      ],
                                                    ),
                                                    child: Row(
                                                      mainAxisSize: MainAxisSize.min,
                                                      children: [
                                                        Icon(
                                                          icon,
                                                          size: 12,
                                                          color: Colors.white,
                                                        ),
                                                        const SizedBox(width: 5),
                                                        Text(
                                                          roleText,
                                                          style: GoogleFonts.inter(
                                                            color: Colors.white,
                                                            fontSize: 11,
                                                            fontWeight: FontWeight.w700,
                                                            letterSpacing: 0.3,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                },
                                              ),
''';

  for (final app in apps) {
    final file = File('$app/lib/features/staff/staff_list_screen.dart');
    if (file.existsSync()) {
      String content = file.readAsStringSync();
      // Use replaceAll to be safe, but targetBlock has whitespace which can be tricky.
      // Let's strip whitespace and do a smart replace.
      
      // We know the exact string because we literally cat'd it earlier, but to avoid exact whitespace issues, let's use regex or just simple replacement.
      if (content.contains('// 2. Role / Category Badge')) {
         final startIdx = content.indexOf('// 2. Role / Category Badge');
         final endIdx = content.indexOf('},', startIdx) + 4; // '},\n'
         final actualEndIdx = content.indexOf('),', endIdx) + 2; 
         
         final toReplace = content.substring(startIdx, actualEndIdx);
         content = content.replaceFirst(toReplace, replacementBlock.trim());
         file.writeAsStringSync(content);
         print('Replaced badge in $app');
      }
    }
  }
}
