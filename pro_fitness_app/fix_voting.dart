import 'dart:io';

void main() async {
  final supabaseFile = File('lib/services/supabase_service.dart');
  var supabaseContent = await supabaseFile.readAsString();

  var oldInsert = '''
    // Insert new request
    await _client.from('music_requests').insert({
      'user_id': gymId,
      'member_id': memberId,
      'song_title': title,
      'artist': artist?.trim(),
      'status': 'pending',
      'vote_count': 1,
    });
  }
''';

  var newInsert = '''
    // Insert new request
    final newReq = await _client.from('music_requests').insert({
      'user_id': gymId,
      'member_id': memberId,
      'song_title': title,
      'artist': artist?.trim(),
      'status': 'pending',
      'vote_count': 0, // Starts at 0 so voteSong can correctly insert into music_votes
    }).select().single();

    // Auto-vote for own suggestion
    try {
      await voteSong(newReq['id'], memberId: memberId);
    } catch (e) {
      // Ignore if it fails, though it shouldn't
    }
  }
''';

  supabaseContent = supabaseContent.replaceFirst(oldInsert, newInsert);
  await supabaseFile.writeAsString(supabaseContent);


  final musicReqFile = File('lib/features/music_requests/music_requests_screen.dart');
  var musicReqContent = await musicReqFile.readAsString();

  var oldToggle = '''
    // Optimistic UI update
    setState(() {
      request['has_voted'] = !hasVoted;
      request['vote_count'] =
          (request['vote_count'] as int) + (hasVoted ? -1 : 1);
    });
''';

  var newToggle = '''
    // Optimistic UI update
    setState(() {
      request['has_voted'] = !hasVoted;
      request['vote_count'] =
          (request['vote_count'] as int) + (hasVoted ? -1 : 1);
      _requests.sort((a, b) => (b['vote_count'] as int).compareTo(a['vote_count'] as int));
    });
''';

  musicReqContent = musicReqContent.replaceFirst(oldToggle, newToggle);

  var oldRevert = '''
      // Revert on failure
      setState(() {
        request['has_voted'] = hasVoted;
        request['vote_count'] =
            (request['vote_count'] as int) + (hasVoted ? 1 : -1);
      });
''';

  var newRevert = '''
      // Revert on failure
      setState(() {
        request['has_voted'] = hasVoted;
        request['vote_count'] =
            (request['vote_count'] as int) + (hasVoted ? 1 : -1);
        _requests.sort((a, b) => (b['vote_count'] as int).compareTo(a['vote_count'] as int));
      });
''';

  musicReqContent = musicReqContent.replaceFirst(oldRevert, newRevert);
  
  await musicReqFile.writeAsString(musicReqContent);
}
