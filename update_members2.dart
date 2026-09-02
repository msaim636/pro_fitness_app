import 'dart:io';

void main() async {
  final file = File('lib/features/members/members_screen.dart');
  var content = await file.readAsString();
  
  if (!content.contains('final bool isOwner;')) {
    content = content.replaceFirst(
      "class MembersScreen extends StatefulWidget {",
      "class MembersScreen extends StatefulWidget {\n  final bool isOwner;"
    );
    content = content.replaceFirst(
      "const MembersScreen({super.key});",
      "const MembersScreen({super.key, this.isOwner = true});"
    );
  }

  content = content.replaceFirst(
    "                      TextButton(\n                        onPressed: () => Navigator.push(\n                          context,\n                          MaterialPageRoute(\n                            builder: (_) => const StaffListScreen(),\n                          ),\n                        ),\n                        child: Text(\n                          'Staff List',",
    "                      if (widget.isOwner) TextButton(\n                        onPressed: () => Navigator.push(\n                          context,\n                          MaterialPageRoute(\n                            builder: (_) => const StaffListScreen(),\n                          ),\n                        ),\n                        child: Text(\n                          'Staff List',"
  );

  content = content.replaceFirst(
    "                      TextButton(\n                        onPressed: _showAddStaffDialog,\n                        child: Text(\n                          '+ Staff',",
    "                      if (widget.isOwner) TextButton(\n                        onPressed: _showAddStaffDialog,\n                        child: Text(\n                          '+ Staff',"
  );

  await file.writeAsString(content);
}
