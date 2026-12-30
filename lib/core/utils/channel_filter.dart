import 'adult_filter.dart';

class ChannelFilter {
  static const List<String> radioKeywords = [
    'radio',
    'rÃ¡dio',
    'radios',
    'web radio',
    'webradio',
    ' fm',
    'fm ',
    ' am',
    'am ',
  ];

  static const List<String> blockedCategoryKeywords = [
    'adulto',
    'adultos',
    'adult',
    'xxx',
    'erotic',
    'erÃ³tico',
    'rÃ¡dio',
    'radio',
    'radios',
    'mÃºsica',
    'musica',
    'music',
  ];

  static const Map<String, List<String>> categoryKeywords = {
    'Esporte': [
      'esporte',
      'sport',
      'sports',
      'espn',
      'fox sports',
      'premiere',
      'combate',
      'band sports',
      'dazn',
      'futebol',
    ],
    'NotÃ­cias': [
      'noticia',
      'notÃ­cia',
      'noticias',
      'notÃ­cias',
      'news',
      'cnn',
      'globo news',
      'band news',
      'record news',
      'jovem pan news',
      'bbc',
    ],
    'Filmes': [
      'filme',
      'filmes',
      'movie',
      'movies',
      'cinema',
      'telecine',
      'megapix',
      'hbo',
      'star',
      'tnt',
      'space',
      'syfy',
      'paramount',
      'amc',
    ],
  };

  /// Canais de filmes para o carrossel "Filmes em exibiÃ§Ã£o agora".
  /// Telecine e HBO primeiro; depois os demais.
  static const List<String> movieChannelKeywords = [
    'telecine',
    'hbo',
    'cinemax',
    'megapix',
    'sony',
    'tnt',
    'space',
    'warner',
    'universal',
    'paramount',
    'star',
    'a&e',
    'amc',
    'film&arts',
    'film & arts',
    'studio universal',
  ];

  static bool isRadio(String name) {
    final lower = name.toLowerCase();
    return radioKeywords.any((k) => lower.contains(k));
  }

  static bool isBlockedCategory(String? categoryName) {
    if (categoryName == null || categoryName.isEmpty) return false;
    final lower = categoryName.toLowerCase();
    return blockedCategoryKeywords.any((k) => lower.contains(k));
  }

  static bool isBlocked(String name, {String? categoryName}) {
    return AdultFilter.isAdult(name) ||
        isRadio(name) ||
        isBlockedCategory(categoryName);
  }

  static String? categoryOf(String name, {String? categoryName}) {
    final lowerName = name.toLowerCase();
    final lowerCat = (categoryName ?? '').toLowerCase();
    for (final entry in categoryKeywords.entries) {
      for (final kw in entry.value) {
        if (lowerCat.contains(kw) || lowerName.contains(kw)) {
          return entry.key;
        }
      }
    }
    return null;
  }

  static String dedupKey(String name) {
    var s = name.toLowerCase();
    s = s.replaceAll(RegExp(r'\b(fhd|uhd|4k|hd|sd|hq)\b'), '');
    s = s.replaceAll(RegExp(r'[^a-z0-9]+'), ' ');
    s = s.replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }

  static List<Map<String, dynamic>> uniqueChannels(
    List<Map<String, dynamic>> channels,
  ) {
    final seen = <String>{};
    final result = <Map<String, dynamic>>[];
    for (final ch in channels) {
      final name = (ch['name'] ?? '').toString();
      final key = dedupKey(name);
      if (key.isEmpty || seen.contains(key)) continue;
      seen.add(key);
      result.add(ch);
    }
    return result;
  }

  /// Retorna true se o nome Ã© de um canal de filmes.
  static bool isMovieChannel(String name) {
    final lower = name.toLowerCase();
    return movieChannelKeywords.any((k) => lower.contains(k));
  }

  /// Prioridade: 0 = Telecine, 1 = HBO, 2 = outros canais de filmes, 99 = nÃ£o Ã© filme.
  static int moviePriority(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('telecine')) return 0;
    if (lower.contains('hbo')) return 1;
    if (isMovieChannel(name)) return 2;
    return 99;
  }
  /// Palavras-chave de esporte (nome do canal ou categoria).
  static const List<String> sportKeywords = [
    'esporte', 'esportes', 'sport', 'sports', 'espn', 'fox sports',
    'premiere', 'combate', 'band sports', 'dazn', 'futebol', 'football',
    'basquete', 'basquetebol', 'basketball', 'nba', 'nfl', 'nhl', 'mlb',
    'ufc', 'boxe', 'boxing', 'hoquei', 'hóquei', 'hockey', 'volei', 'vôlei',
    'volleyball', 'tenis', 'tênis', 'tennis', 'golfe', 'golf', 'f1',
    'formula 1', 'fórmula 1', 'motogp', 'automobilismo', 'sporTV', 'sportv',
    'tnt sports', 'discovery+', 'eurosport', 'canal go', 'goat',
  ];

  static bool isSportChannel(String name, {String? categoryName}) {
    final lowerName = name.toLowerCase();
    final lowerCat = (categoryName ?? '').toLowerCase();
    return sportKeywords.any((k) => lowerCat.contains(k) || lowerName.contains(k));
  }


}




