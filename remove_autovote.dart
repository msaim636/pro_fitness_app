import 'dart:io';

void main() async {
  final supabaseFile = File('lib/services/supabase_service.dart');
  var supabaseContent = await supabaseFile.readAsString();

  var oldInsert = '''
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

  var newInsert = '''
    // Insert new request
    await _client.from('music_requests').insert({
      'user_id': gymId,
      'member_id': memberId,
      'song_title': title,
      'artist': artist?.trim(),
      'status': 'pending',
      'vote_count': 0,
    });
  }
''';

  supabaseContent = supabaseContent.replaceFirst(oldInsert, newInsert);
  await supabaseFile.writeAsString(supabaseContent);
}
