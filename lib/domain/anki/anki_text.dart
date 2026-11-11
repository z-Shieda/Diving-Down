/// Limpeza de um campo do Anki: o app só mostra texto (CONT-01 a CONT-04).
abstract final class AnkiText {
  static final _sound = RegExp(r'\[sound:[^\]]*\]');

  /// Uma marcação, com `>` permitido dentro de atributos entre aspas.
  static final _tag = RegExp(r'''</?[a-zA-Z](?:[^>"']|"[^"]*"|'[^']*')*>''');
  static final _lineBreakTag = RegExp(r'^<(br|/?div)\b', caseSensitive: false);
  static final _entity = RegExp(r'&(#[0-9]+|#[xX][0-9a-fA-F]+|[a-zA-Z][a-zA-Z0-9]*);');

  /// Nomes das entidades de U+00A0 a U+00FF, em ordem.
  static final _latin1 = ('nbsp iexcl cent pound curren yen brvbar sect uml copy ordf laquo not shy reg macr '
          'deg plusmn sup2 sup3 acute micro para middot cedil sup1 ordm raquo frac14 frac12 frac34 iquest '
          'Agrave Aacute Acirc Atilde Auml Aring AElig Ccedil Egrave Eacute Ecirc Euml Igrave Iacute Icirc Iuml '
          'ETH Ntilde Ograve Oacute Ocirc Otilde Ouml times Oslash Ugrave Uacute Ucirc Uuml Yacute THORN szlig '
          'agrave aacute acirc atilde auml aring aelig ccedil egrave eacute ecirc euml igrave iacute icirc iuml '
          'eth ntilde ograve oacute ocirc otilde ouml divide oslash ugrave uacute ucirc uuml yacute thorn yuml')
      .split(' ');

  static final _named = <String, String>{
    for (var i = 0; i < _latin1.length; i++) _latin1[i]: String.fromCharCode(0xA0 + i),
    'amp': '&',
    'lt': '<',
    'gt': '>',
    'quot': '"',
    'apos': "'",
    'ndash': '–',
    'mdash': '—',
    'lsquo': '‘',
    'rsquo': '’',
    'ldquo': '“',
    'rdquo': '”',
    'bull': '•',
    'hellip': '…',
    'euro': '€',
    'trade': '™',
  };

  /// Texto de [field], sem marcações, sem referências a mídia e sem espaços nas pontas.
  static String clean(String field) {
    final text = _decodeEntities(_stripTags(field.replaceAll(_sound, '')));
    return text.replaceAll(' ', ' ').trim();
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
    for (final match in _tag.allMatches(field)) {
      write(field.substring(at, match.start));
      at = match.end;
      final kind = _lineBreakTag.firstMatch(match[0]!)?[1]?.toLowerCase();
      if (kind == 'br' || (kind != null && lineHasText)) write('\n');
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
