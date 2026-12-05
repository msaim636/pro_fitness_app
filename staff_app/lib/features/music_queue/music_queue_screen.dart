import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../services/supabase_service.dart';

class MusicQueueScreen extends StatefulWidget {
  const MusicQueueScreen({super.key});

  @override
  State<MusicQueueScreen> createState() => _MusicQueueScreenState();
}

class _MusicQueueScreenState extends State<MusicQueueScreen> {
  static const Color greenColor = Color(0xFFA8E063);

  bool _isLoading = true;
  List<Map<String, dynamic>> _queue = [];

  @override
  void initState() {
    super.initState();
    _loadQueue();
  }

  Future<void> _loadQueue() async {
    try {
      final queue = await SupabaseService().getMusicQueueForStaff();
      if (mounted) {
        setState(() {
          _queue = queue;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    try {
      await SupabaseService().updateRequestStatus(id, status);
      _loadQueue();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Row(
                children: [
                  Text(
                    'MUSIC QUEUE',
                    style: GoogleFonts.bebasNeue(
                      color: Theme.of(context).colorScheme.onSurface,
                      fontSize: 34,
                      letterSpacing: 1.5,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5722)))
                  : _queue.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.music_off, color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), size: 64),
                          const SizedBox(height: 16),
                          Text(
                            'No requests yet today.',
                            style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), fontSize: 16),
                          ),
                        ],
                      ),
                    )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _queue.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final req = _queue[index];
                final memberName = req['members']?['name'] ?? 'Unknown Member';
                final status = req['status'] as String;

                return Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: status == 'played'
                        ? Border.all(color: greenColor.withValues(alpha: 0.5))
                        : null,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              req['song_title'],
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: status == 'pending'
                                  ? const Color(0xFFFF5722).withValues(alpha: 0.2)
                                  : status == 'approved'
                                  ? Colors.blue.withValues(alpha: 0.2)
                                  : status == 'played'
                                  ? greenColor.withValues(alpha: 0.2)
                                  : Colors.red.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              status.toUpperCase(),
                              style: GoogleFonts.bebasNeue(
                                color: status == 'pending'
                                    ? const Color(0xFFFF5722)
                                    : status == 'approved'
                                    ? Colors.blue
                                    : status == 'played'
                                    ? greenColor
                                    : Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (req['artist'] != null &&
                          req['artist'].toString().isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          req['artist'],
                          style: GoogleFonts.inter(
                            color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            fontSize: 14,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Requested by: $memberName',
                            style: GoogleFonts.inter(
                              color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                              fontSize: 12,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(
                                Icons.favorite,
                                color: Color(0xFFFF5722),
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${req['vote_count']} Votes',
                                style: GoogleFonts.inter(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (status == 'pending' || status == 'approved') ...[
                        const SizedBox(height: 16),
                        Divider(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), height: 1),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (status == 'pending') ...[
                              TextButton(
                                onPressed: () =>
                                    _updateStatus(req['id'], 'rejected'),
                                child: Text(
                                  'Reject',
                                  style: GoogleFonts.inter(color: Colors.red),
                                ),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                ),
                                onPressed: () =>
                                    _updateStatus(req['id'], 'approved'),
                                child: Text(
                                  'Approve',
                                  style: GoogleFonts.inter(color: Theme.of(context).colorScheme.onSurface),
                                ),
                              ),
                            ],
                            if (status == 'approved') ...[
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: greenColor,
                                ),
                                onPressed: () =>
                                    _updateStatus(req['id'], 'played'),
                                child: Text(
                                  'Mark as Played',
                                  style: GoogleFonts.inter(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ],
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
