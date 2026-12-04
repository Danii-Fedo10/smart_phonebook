import 'package:flutter_contacts/flutter_contacts.dart';

class ContactMatch {
  final Contact contact;
  final double score;
  ContactMatch(this.contact, this.score);
}

class ContactsService {
  List<Contact> _all = [];

  Future<void> load() async {
    _all = await FlutterContacts.getContacts(withProperties: true);
  }

  List<Contact> get all => _all;

  List<ContactMatch> search(String query, {double minScore = 0.6}) {
    final q = _normalize(query);
    if (q.isEmpty) return [];

    final matches = <ContactMatch>[];
    for (final c in _all) {
      final name = _normalize(c.displayName ?? '');
      if (name.isEmpty) continue;

      double score;
      if (name == q) {
        score = 1.0;
      } else if (name.contains(q) || q.contains(name)) {
        score = 0.9;
      } else {
        score = name
            .split(' ')
            .map((part) => _similarity(part, q))
            .reduce((a, b) => a > b ? a : b);
      }
      if (score >= minScore) matches.add(ContactMatch(c, score));
    }
    matches.sort((a, b) => b.score.compareTo(a.score));
    return matches;
  }

  String _normalize(String s) => s.toLowerCase().trim();

  double _similarity(String a, String b) {
    if (a.isEmpty || b.isEmpty) return 0;
    final dist = _levenshtein(a, b);
    final maxLen = a.length > b.length ? a.length : b.length;
    return 1 - dist / maxLen;
  }

  int _levenshtein(String a, String b) {
    final dp = List.generate(
        a.length + 1, (i) => List<int>.filled(b.length + 1, 0));
    for (var i = 0; i <= a.length; i++) {
      dp[i][0] = i;
    }
    for (var j = 0; j <= b.length; j++) {
      dp[0][j] = j;
    }
    for (var i = 1; i <= a.length; i++) {
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        dp[i][j] = [
          dp[i - 1][j] + 1,
          dp[i][j - 1] + 1,
          dp[i - 1][j - 1] + cost,
        ].reduce((x, y) => x < y ? x : y);
      }
    }
    return dp[a.length][b.length];
  }
}