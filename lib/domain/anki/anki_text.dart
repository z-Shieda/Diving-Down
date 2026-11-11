/// Limpeza de um campo do Anki: o app só mostra texto (CONT-01 a CONT-04).
abstract final class AnkiText {
  static final _sound = RegExp(r'\[sound:[^\]]*\]');
  static final _comment = RegExp(r'<!--[\s\S]*?-->');
  static final _styleOrScript = RegExp(r'<(style|script)\b[\s\S]*?</\1\s*>', caseSensitive: false);
  static final _tagStart = RegExp(r'</?[a-zA-Z]');
  static final _lineBreakTag = RegExp(r'^<(br|/?div)\b', caseSensitive: false);
  static final _entity = RegExp(r'&(#[0-9]+|#[xX][0-9a-fA-F]+|[a-zA-Z][a-zA-Z0-9]*);');

  /// Nomes em sequência a partir de um código: o 1º nome é [start], o 2º é [start] + 1...
  static Map<String, String> _run(int start, String names) {
    final list = names.split(' ');
    return {for (var i = 0; i < list.length; i++) list[i]: String.fromCharCode(start + i)};
  }

  /// As 252 entidades nomeadas do HTML 4.
  static final _named = <String, String>{
    ..._run(0xA0, 'nbsp iexcl cent pound curren yen brvbar sect uml copy ordf laquo not shy reg macr '
        'deg plusmn sup2 sup3 acute micro para middot cedil sup1 ordm raquo frac14 frac12 frac34 iquest '
        'Agrave Aacute Acirc Atilde Auml Aring AElig Ccedil Egrave Eacute Ecirc Euml Igrave Iacute Icirc Iuml '
        'ETH Ntilde Ograve Oacute Ocirc Otilde Ouml times Oslash Ugrave Uacute Ucirc Uuml Yacute THORN szlig '
        'agrave aacute acirc atilde auml aring aelig ccedil egrave eacute ecirc euml igrave iacute icirc iuml '
        'eth ntilde ograve oacute ocirc otilde ouml divide oslash ugrave uacute ucirc uuml yacute thorn yuml'),
    ..._run(0x391, 'Alpha Beta Gamma Delta Epsilon Zeta Eta Theta Iota Kappa Lambda Mu Nu Xi Omicron Pi Rho'),
    ..._run(0x3A3, 'Sigma Tau Upsilon Phi Chi Psi Omega'),
    ..._run(0x3B1, 'alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi omicron pi rho '
        'sigmaf sigma tau upsilon phi chi psi omega'),
    ..._run(0x2190, 'larr uarr rarr darr harr'),
    ..._run(0x21D0, 'lArr uArr rArr dArr hArr'),
    ..._run(0x2308, 'lceil rceil lfloor rfloor'),
    'quot': '"', 'amp': '&', 'apos': "'", 'lt': '<', 'gt': '>',
    'OElig': 'Œ', 'oelig': 'œ', 'Scaron': 'Š', 'scaron': 'š', 'Yuml': 'Ÿ',
    'fnof': 'ƒ', 'circ': 'ˆ', 'tilde': '˜',
    'thetasym': 'ϑ', 'upsih': 'ϒ', 'piv': 'ϖ',
    'ensp': ' ', 'emsp': ' ', 'thinsp': ' ',
    'zwnj': '‌', 'zwj': '‍', 'lrm': '‎', 'rlm': '‏',
    'ndash': '–', 'mdash': '—', 'lsquo': '‘', 'rsquo': '’', 'sbquo': '‚',
    'ldquo': '“', 'rdquo': '”', 'bdquo': '„', 'dagger': '†', 'Dagger': '‡',
    'bull': '•', 'hellip': '…', 'permil': '‰', 'prime': '′', 'Prime': '″',
    'lsaquo': '‹', 'rsaquo': '›', 'oline': '‾', 'frasl': '⁄', 'euro': '€',
    'image': 'ℑ', 'weierp': '℘', 'real': 'ℜ', 'trade': '™', 'alefsym': 'ℵ',
    'crarr': '↵',
    'forall': '∀', 'part': '∂', 'exist': '∃', 'empty': '∅', 'nabla': '∇',
    'isin': '∈', 'notin': '∉', 'ni': '∋', 'prod': '∏', 'sum': '∑',
    'minus': '−', 'lowast': '∗', 'radic': '√', 'prop': '∝', 'infin': '∞',
    'ang': '∠', 'and': '∧', 'or': '∨', 'cap': '∩', 'cup': '∪', 'int': '∫',
    'there4': '∴', 'sim': '∼', 'cong': '≅', 'asymp': '≈', 'ne': '≠',
    'equiv': '≡', 'le': '≤', 'ge': '≥', 'sub': '⊂', 'sup': '⊃',
    'nsub': '⊄', 'sube': '⊆', 'supe': '⊇', 'oplus': '⊕', 'otimes': '⊗',
    'perp': '⊥', 'sdot': '⋅', 'lang': '〈', 'rang': '〉', 'loz': '◊',
    'spades': '♠', 'clubs': '♣', 'hearts': '♥', 'diams': '♦',
  };

  /// Texto de [field], sem marcações, sem referências a mídia e sem espaços nas pontas.
  static String clean(String field) {
    final withoutHidden = field.replaceAll(_sound, '').replaceAll(_comment, '').replaceAll(_styleOrScript, '');
    final text = _decodeEntities(_stripTags(withoutHidden));
    return text.replaceAll(' ', ' ').trim();
  }

  /// Fim (índice do `>`) da marcação que começa em [start], ou -1. Um `>` dentro
  /// de atributo entre aspas não fecha a marcação; se uma aspa nunca fecha
  /// (`src=it's.png`), vale o primeiro `>`.
  static int _tagEnd(String field, int start) {
    String? quote;
    for (var i = start + 1; i < field.length; i++) {
      final c = field[i];
      if (quote != null) {
        if (c == quote) quote = null;
      } else if (c == '"' || c == "'") {
        quote = c;
      } else if (c == '>') {
        return i;
      }
    }
    return field.indexOf('>', start + 1);
  }

  /// `<br>` sempre quebra a linha; `<div>` e `</div>` só começam uma linha nova
  /// se a atual tiver texto, como um bloco no navegador.
  static String _stripTags(String field) {
    final out = StringBuffer();
    var lineHasText = false;
    void write(String text) {
      if (text.isEmpty) return;
      out.write(text);
      lineHasText = !text.endsWith('\n');
    }

    var at = 0;
    while (true) {
      final next = _tagStart.allMatches(field, at).iterator;
      if (!next.moveNext()) break;
      final start = next.current.start;
      // Sem nenhum `>` depois daqui, o resto é texto.
      final end = _tagEnd(field, start);
      if (end < 0) break;
      write(field.substring(at, start));
      final kind = _lineBreakTag.firstMatch(field.substring(start, end + 1))?[1]?.toLowerCase();
      if (kind == 'br' || (kind != null && lineHasText)) write('\n');
      at = end + 1;
    }
    write(field.substring(at));
    return out.toString();
  }

  static String _decodeEntities(String text) => text.replaceAllMapped(_entity, (m) {
        final body = m[1]!;
        if (!body.startsWith('#')) return _named[body] ?? m[0]!;
        final hex = body.length > 1 && (body[1] == 'x' || body[1] == 'X');
        final code = int.tryParse(body.substring(hex ? 2 : 1), radix: hex ? 16 : 10);
        final valid = code != null && code > 0 && code <= 0x10FFFF && (code < 0xD800 || code > 0xDFFF);
        return valid ? String.fromCharCode(code) : m[0]!;
      });
}
