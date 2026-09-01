class ContentFilter {
  static const List<String> _blockedWords = [
    'fuck',
    'shit',
    'bitch',
    'asshole',
    'cunt',
    'dick',
    'pussy',
    'whore',
    'slut',
    'nigga',
    'nigger',
    'faggot',
    'retard',
  ];

  static bool containsBlockedWord(String text) {
    if (text.isEmpty) return false;
    final lower = text.toLowerCase();
    for (final word in _blockedWords) {
      // Basic check for blocked words.
      // A more robust implementation might use regex to check for word boundaries.
      if (lower.contains(word)) {
        return true;
      }
    }
    return false;
  }
}
