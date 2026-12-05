import 'dart:io';

void main() async {
  final file = File('lib/features/members/members_screen.dart');
  var content = await file.readAsString();
  
  content = content.replaceFirst(
    "class MembersScreen extends StatefulWidget {\n  const MembersScreen({super.key});",
    "class MembersScreen extends StatefulWidget {\n  final bool isOwner;\n  const MembersScreen({super.key, this.isOwner = true});"
  );
  
  var origButtons = '''
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StaffListScreen(),
                              ),
                            ),
                            child: Text(
                              'Staff List',
                              style: GoogleFonts.barlowCondensed(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: _showAddStaffDialog,
                            child: Text(
                              '+ Staff',
                              style: GoogleFonts.barlowCondensed(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          TextButton(
''';

  var newButtons = '''
                      Row(
                        children: [
                          if (widget.isOwner)
                            TextButton(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const StaffListScreen(),
                                ),
                              ),
                              child: Text(
                                'Staff List',
                                style: GoogleFonts.barlowCondensed(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          if (widget.isOwner)
                            TextButton(
                              onPressed: _showAddStaffDialog,
                              child: Text(
                                '+ Staff',
                                style: GoogleFonts.barlowCondensed(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          TextButton(
''';

  content = content.replaceFirst(origButtons, newButtons);
  
  await file.writeAsString(content);
}
