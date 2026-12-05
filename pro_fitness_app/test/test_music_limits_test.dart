import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Music Request Logic', () {
    test('User can suggest max 2 songs per day', () {
      // Setup mock data
      final todaySuggestions = ['Song 1', 'Song 2'];
      
      bool canSuggest(List<String> suggestions) {
        return suggestions.length < 2;
      }
      
      expect(canSuggest([]), isTrue);
      expect(canSuggest(['Song 1']), isTrue);
      expect(canSuggest(todaySuggestions), isFalse);
    });
    
    test('Duplicate song title uses existing request instead of creating new', () {
      final existingRequests = [
        {'id': 'req1', 'song_title': 'Never Gonna Give You Up'},
        {'id': 'req2', 'song_title': 'Shape of You'}
      ];
      
      String? findDuplicate(String newTitle) {
        for (var req in existingRequests) {
          if (req['song_title']!.toLowerCase() == newTitle.toLowerCase()) {
            return req['id'];
          }
        }
        return null;
      }
      
      expect(findDuplicate('never gonna give you up'), equals('req1'));
      expect(findDuplicate('ShApE Of YoU'), equals('req2'));
      expect(findDuplicate('New Song'), isNull);
    });

    test('Content filter blocks inappropriate words', () {
      bool isBlocked(String text) {
        final blockedWords = ['badword', 'swear'];
        final lower = text.toLowerCase();
        for (var word in blockedWords) {
          if (lower.contains(word)) return true;
        }
        return false;
      }

      expect(isBlocked('This is a good song'), isFalse);
      expect(isBlocked('This has a badword in it'), isTrue);
      expect(isBlocked('SWEAR word'), isTrue);
    });
  });
}
