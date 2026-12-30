class SearchNormalizer {
  static String normalize(String text) {
    const accented = 'Ã¡Ã Ã¢Ã£Ã¤Ã©Ã¨ÃªÃ«Ã­Ã¬Ã®Ã¯Ã³Ã²Ã´ÃµÃ¶ÃºÃ¹Ã»Ã¼Ã§Ã±';
    const plain = 'aaaaaeeeeiiiiooooouuuucn';

    var result = text.toLowerCase().trim();

    for (var i = 0; i < accented.length; i++) {
      result = result.replaceAll(accented[i], plain[i]);
    }

    return result;
  }
}



