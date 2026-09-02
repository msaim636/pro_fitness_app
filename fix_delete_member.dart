import 'dart:io';

void main() async {
  final file = File('lib/features/members/members_screen.dart');
  var content = await file.readAsString();
  
  var orig = '''
                                      if (confirm == true) {
                                        setState(() => _isLoading = true);
                                        await supabaseService.deleteMember(
                                          m['id'],
                                        );
                                        _fetchMembers();
                                      }
''';

  var replacement = '''
                                      if (confirm == true) {
                                        setState(() => _isLoading = true);
                                        try {
                                          await supabaseService.deleteMember(
                                            m['id'],
                                          );
                                          _fetchMembers();
                                        } catch (e) {
                                          setState(() => _isLoading = false);
                                          if (!mounted) return;
                                          ScaffoldMessenger.of(context).showSnackBar(
                                            SnackBar(
                                              content: Text('Failed to delete: member might have active check-ins, payments, or music requests. Error: \$e'),
                                              backgroundColor: Colors.red,
                                              duration: const Duration(seconds: 4),
                                            ),
                                          );
                                        }
                                      }
''';

  content = content.replaceFirst(orig, replacement);
  
  await file.writeAsString(content);
}
