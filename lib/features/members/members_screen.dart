import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/supabase_service.dart'; // We'll add a fetch function later if needed

import 'renewal_bottom_sheet.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  // UI Tokens
  static const Color bgColor = Color(0xFF0A0A0A);
  static const Color cardColor = Color(0xFF1C1C1E);
  static const Color orangeColor = Color(0xFFFF5722);
  static const Color mutedColor = Color(0xFF8E8E93);
  static const Color greenColor = Color(0xFFA8E063);
  static const Color yellowColor = Color(0xFFFFD54F);

  bool _isLoading = true;
  List<Map<String, dynamic>> _members = [];

  @override
  void initState() {
    super.initState();
    _fetchMembers();
  }

  Future<void> _fetchMembers() async {
    try {
      final data = await supabaseService.getMembers();
      setState(() {
        _members = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _showRenewalBottomSheet(BuildContext context, Map<String, dynamic> member) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // important so keyboard pushes it up
      backgroundColor: Colors.transparent,
      builder: (ctx) => RenewalBottomSheet(
        member: member,
        onRenewed: () {
          // Re-fetch members to update the list
          setState(() => _isLoading = true);
          _fetchMembers();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Members', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () {},
                    child: const Text('Edit', style: TextStyle(color: orangeColor, fontSize: 15, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            
            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(14)),
                      child: const TextField(
                        style: TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search members...',
                          hintStyle: TextStyle(color: mutedColor, fontSize: 14),
                          prefixIcon: Icon(Icons.search, color: mutedColor, size: 20),
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: orangeColor,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Color(0x45FF5722), blurRadius: 16, offset: Offset(0, 4))],
                    ),
                    child: const Icon(Icons.tune, color: Colors.white, size: 20),
                  ),
                ],
              ),
            ),

            // List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: orangeColor))
                  : _members.isEmpty
                      ? const Center(child: Text('No members found', style: TextStyle(color: mutedColor)))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          itemCount: _members.length,
                          itemBuilder: (context, index) {
                            final m = _members[index];
                            final name = m['name'] ?? 'Unknown';
                            final plan = (m['plan_type'] ?? '').toString().toUpperCase();
                            final initials = name.toString().isNotEmpty ? name.toString().substring(0, 1).toUpperCase() : '?';
                            
                            Color itemColor = orangeColor;
                            if (m['status'] == 'active') {
                              itemColor = greenColor;
                            } else if (m['status'] == 'expired') {
                              itemColor = orangeColor;
                            }
                            
                            return GestureDetector(
                              onTap: () => _showRenewalBottomSheet(context, m),
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(color: cardColor, borderRadius: BorderRadius.circular(16)),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: itemColor.withValues(alpha: 0.15),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: itemColor.withValues(alpha: 0.3), width: 1.5),
                                      ),
                                      child: Center(child: Text(initials, style: TextStyle(color: itemColor, fontWeight: FontWeight.bold))),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                                          const SizedBox(height: 2),
                                          Text(plan, style: const TextStyle(color: mutedColor, fontSize: 12)),
                                        ],
                                      ),
                                    ),
                                    if (m['status'] == 'expired' && m['phone'] != null && m['phone'].toString().isNotEmpty)
                                      IconButton(
                                        icon: const Icon(Icons.message, color: Color(0xFF25D366)),
                                        onPressed: () async {
                                          final phone = m['phone'].toString().replaceAll(RegExp(r'[^0-9]'), '');
                                          final text = Uri.encodeComponent('Hello $name, your gym membership at Pro Fitness Studio has expired. Please renew it to continue your fitness journey!');
                                          final url = Uri.parse('whatsapp://send?phone=$phone&text=$text');
                                          if (await canLaunchUrl(url)) {
                                            await launchUrl(url);
                                          } else {
                                            final webUrl = Uri.parse('https://wa.me/$phone?text=$text');
                                            if (await canLaunchUrl(webUrl)) {
                                              await launchUrl(webUrl);
                                            }
                                          }
                                        },
                                      )
                                    else
                                      const Icon(Icons.chevron_right, color: mutedColor),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
