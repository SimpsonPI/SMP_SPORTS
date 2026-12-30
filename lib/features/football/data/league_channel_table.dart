class LeagueChannelTable {
  static const Map<String, List<String>> channelsByLeague = {
    'laliga': ['CazeTV', 'SportyNet'],
    'la liga': ['CazeTV', 'SportyNet'],
    'premierleague': ['CazeTV', 'CazÃ© TV', 'Caze', 'ESPN', 'Disney+'],
    'premier league': ['CazeTV', 'CazÃ© TV', 'Caze', 'ESPN', 'Disney+'],
    'brasileirao': ['Premiere', 'Globo', 'SporTV'],
    'serieaitaliana': ['ESPN', 'Disney+'],
    'seriea': ['ESPN', 'Disney+'],
    'bundesliga': ['CazeTV', 'SporTV', 'SportyNet'],
    'ligue1': ['CazeTV', 'SportyNet'],
    'ligue 1': ['CazeTV', 'SportyNet'],
    'championsleague': ['TNT', 'ESPN', 'SBT'],
    'libertadores': ['ESPN', 'Paramount+'],
    'sulamericana': ['ESPN', 'Paramount+'],
    'copadobrasil': ['Globo', 'SporTV', 'Premiere'],
    'saudiproleague': ['Canal GOAT'],
    'ligaportugalbetclic': ['ESPN', 'Disney+'],
    'liga portugal betclic': ['ESPN', 'Disney+'],
    'ligaportugal': ['ESPN', 'Disney+'],
  };

  static const Map<String, List<String>> channelsByTeam = {
    'barcelona': ['CazeTV'],
    'realmadrid': ['CazeTV'],
    'flamengo': ['Premiere', 'Globo'],
  };

  static List<String> fallbackFor({
    required String league,
    required String homeTeam,
    required String awayTeam,
  }) {
    final candidates = <String, String>{};
    final normalizedLeague = _normalize(league);
    for (final entry in channelsByLeague.entries) {
      final key = _normalize(entry.key);
      if (normalizedLeague == key ||
          (key.length >= 5 && normalizedLeague.contains(key))) {
        _addCandidates(candidates, entry.value);
        break;
      }
    }
    for (final team in [homeTeam, awayTeam]) {
      final normalizedTeam = _normalize(team);
      if (normalizedTeam.isEmpty) continue;
      for (final entry in channelsByTeam.entries) {
        final key = _normalize(entry.key);
        if (normalizedTeam == key ||
            (normalizedTeam.length >= 5 && normalizedTeam.contains(key)) ||
            (normalizedTeam.length >= 5 && key.contains(normalizedTeam))) {
          _addCandidates(candidates, entry.value);
        }
      }
    }
    return candidates.values.toList();
  }

  static void _addCandidates(
      Map<String, String> candidates, List<String> names) {
    for (final name in names) {
      candidates.putIfAbsent(_normalize(name), () => name);
    }
  }

  static String _normalize(String value) {
    var normalized = value.toLowerCase();
    const withDia = 'Ã¡Ã Ã¢Ã£Ã¤Ã©Ã¨ÃªÃ«Ã­Ã¬Ã®Ã¯Ã³Ã²Ã´ÃµÃ¶ÃºÃ¹Ã»Ã¼Ã§Ã±';
    const withoutDia = 'aaaaaeeeeiiiiooooouuuucn';
    for (var i = 0; i < withDia.length && i < withoutDia.length; i++) {
      normalized = normalized.replaceAll(withDia[i], withoutDia[i]);
    }
    return normalized.replaceAll(RegExp(r'[^a-z0-9]'), '');
  }
}




