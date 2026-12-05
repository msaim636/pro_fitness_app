import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../services/supabase_service.dart';

class MusicRequestsScreen extends StatefulWidget {
  final String gymId;
  const MusicRequestsScreen({super.key, required this.gymId});

  @override
  State<MusicRequestsScreen> createState() => _MusicRequestsScreenState();
}

class _MusicRequestsScreenState extends State<MusicRequestsScreen> {
  static const Color greenColor = Color(0xFFA8E063);

  bool _isLoading = true;
  List<Map<String, dynamic>> _requests = [];

  final _titleController = TextEditingController();
  final _artistController = TextEditingController();
  bool _isSuggesting = false;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    try {
      final requests = await SupabaseService().getTodaysSuggestions(
        widget.gymId,
      );
      if (mounted) {
        setState(() {
          _requests = requests;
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

  Future<void> _suggestSong() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    setState(() => _isSuggesting = true);
    try {
      await SupabaseService().suggestSong(
        title,
        _artistController.text.trim(),
        widget.gymId,
      );
      _titleController.clear();
      _artistController.clear();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Song suggested!'),
            backgroundColor: greenColor,
          ),
        );
        Navigator.pop(context);
        _loadRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSuggesting = false);
    }
  }

  Future<void> _toggleVote(Map<String, dynamic> request) async {
    final hasVoted = request['has_voted'] == true;
    final id = request['id'];

    // Optimistic UI update
    setState(() {
      request['has_voted'] = !hasVoted;
      request['vote_count'] =
          (request['vote_count'] as int) + (hasVoted ? -1 : 1);
      _requests.sort((a, b) => (b['vote_count'] as int).compareTo(a['vote_count'] as int));
    });

    try {
      if (hasVoted) {
        await SupabaseService().unvoteSong(id);
      } else {
        await SupabaseService().voteSong(id);
      }
    } catch (e) {
      // Revert on failure
      setState(() {
        request['has_voted'] = hasVoted;
        request['vote_count'] =
            (request['vote_count'] as int) + (hasVoted ? 1 : -1);
        _requests.sort((a, b) => (b['vote_count'] as int).compareTo(a['vote_count'] as int));
      });
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Failed to vote: $e')));
      }
    }
  }

  void _showSuggestSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          top: 24,
          left: 24,
          right: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'SUGGEST A SONG',
              style: GoogleFonts.bebasNeue(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 28,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You can suggest up to 2 songs per day.',
              style: GoogleFonts.inter(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey), fontSize: 14),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _titleController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Song Title *',
                labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFFF5722)),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _artistController,
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
              decoration: InputDecoration(
                labelText: 'Artist (Optional)',
                labelStyle: TextStyle(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey)),
                  borderRadius: BorderRadius.circular(12),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: const BorderSide(color: Color(0xFFFF5722)),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5722),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isSuggesting ? null : _suggestSong,
              child: _isSuggesting
                  ? SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.onSurface,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'SUBMIT',
                      style: GoogleFonts.bebasNeue(
                        color: Theme.of(context).colorScheme.onSurface,
                        fontSize: 20,
                        letterSpacing: 1.0,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).cardColor,
        title: Text(
          'GYM MUSIC',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 24,
            letterSpacing: 1.2,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).colorScheme.onSurface),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFFF5722)))
          : _requests.isEmpty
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
              itemCount: _requests.length,
              separatorBuilder: (context, index) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final req = _requests[index];
                final isPlayed = req['status'] == 'played';
                final isApproved = req['status'] == 'approved';

                return Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: isPlayed
                        ? Border.all(color: greenColor.withValues(alpha: 0.5))
                        : null,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              req['song_title'],
                              style: GoogleFonts.inter(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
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
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (isPlayed)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: greenColor.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'PLAYED',
                                      style: GoogleFonts.bebasNeue(
                                        color: greenColor,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                else if (isApproved)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.blue.withValues(alpha: 0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'UP NEXT',
                                      style: GoogleFonts.bebasNeue(
                                        color: Colors.blue,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                else
                                  Text(
                                    'Pending',
                                    style: GoogleFonts.inter(
                                      color: (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                                      fontSize: 12,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        children: [
                          IconButton(
                            icon: Icon(
                              req['has_voted'] == true
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: req['has_voted'] == true
                                  ? const Color(0xFFFF5722)
                                  : (Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey),
                            ),
                            onPressed: isPlayed ? null : () => _toggleVote(req),
                          ),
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
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showSuggestSheet,
        backgroundColor: const Color(0xFFFF5722),
        icon: Icon(Icons.add, color: Theme.of(context).colorScheme.onSurface),
        label: Text(
          'SUGGEST',
          style: GoogleFonts.bebasNeue(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 20,
            letterSpacing: 1.0,
          ),
        ),
      ),
    );
  }
}