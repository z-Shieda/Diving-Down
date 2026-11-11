import 'package:diving_down/domain/anki/anki_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CONT-01 HTML vira texto', () {
    expect(AnkiText.clean('<u>A</u>'), 'A');
    expect(AnkiText.clean('Find the capital \n<u>A</u> in あ.'), 'Find the capital \nA in あ.');
    expect(AnkiText.clean('<b class="x">um</b> <span style="color: red">dois</span>'), 'um dois');
    expect(AnkiText.clean('um<br>dois'), 'um\ndois');
    expect(AnkiText.clean('um<br />dois<BR>três'), 'um\ndois\ntrês');
    expect(AnkiText.clean('um<br><br>dois'), 'um\n\ndois');
    expect(AnkiText.clean('um<div>dois</div>'), 'um\ndois');
    expect(AnkiText.clean('<div>um</div><div>dois</div>'), 'um\ndois');
    expect(AnkiText.clean('um<div>dois</div><div><br></div><div>quatro</div>'), 'um\ndois\n\nquatro');
    expect(AnkiText.clean('a < b'), 'a < b');
  });

  test('CONT-02 entidades viram caracteres', () {
    expect(AnkiText.clean('a&nbsp;b'), 'a b');
    expect(AnkiText.clean('a &amp; b'), 'a & b');
    expect(AnkiText.clean('&lt;b&gt;'), '<b>');
    expect(AnkiText.clean('&quot;x&quot; &apos;y&apos;'), '"x" \'y\'');
    expect(AnkiText.clean('&#12354;&#x3042;&#X3042;'), 'あああ');
    expect(AnkiText.clean('&#128512;'), '😀');
    expect(AnkiText.clean('caf&eacute; &mdash; &Ccedil;'), 'café — Ç');
    // Uma passada só: o texto decodificado não é decodificado de novo.
    expect(AnkiText.clean('&amp;lt;'), '&lt;');
    // O que não é entidade conhecida fica como está.
    expect(AnkiText.clean('&naoexiste; &#x110000; R&D'), '&naoexiste; &#x110000; R&D');
    // Só espaços codificados: campo vazio (CONT-05).
    expect(AnkiText.clean('&nbsp;&nbsp;'), '');
  });

  test('CONT-03 remove som e imagem', () {
    expect(AnkiText.clean('[sound:x.mp3]'), '');
    expect(AnkiText.clean('<img src="y.png">'), '');
    expect(AnkiText.clean('antes[sound:a b.mp3]depois'), 'antesdepois');
    expect(AnkiText.clean('antes<img src="a>b.png" alt=\'c\'/>depois'), 'antesdepois');
    expect(AnkiText.clean('[sound:x.mp3]<img src="y.png">texto'), 'texto');
  });

  test('CONT-01 remove comentários, style e script', () {
    expect(AnkiText.clean('<!--StartFragment-->texto<!--EndFragment-->'), 'texto');
    expect(AnkiText.clean('a<!-- várias\nlinhas -->b'), 'ab');
    expect(AnkiText.clean('<style>.x{color:red}</style>texto'), 'texto');
    expect(AnkiText.clean('<STYLE type="text/css">p{}</STYLE>texto'), 'texto');
    expect(AnkiText.clean('<script>var a=1;</script>texto'), 'texto');
    expect(AnkiText.clean('<script>if (a < b) x();</script>um<br>dois'), 'um\ndois');
  });

  test('CONT-02 decodifica entidades nomeadas do HTML', () {
    expect(AnkiText.clean('a &rarr; b'), 'a → b');
    expect(AnkiText.clean('&alpha;&Omega;&sigmaf;'), 'αΩς');
    expect(AnkiText.clean('&oelig; &Scaron; &hearts;'), 'œ Š ♥');
    expect(AnkiText.clean('a&ensp;b'), 'a b');
    expect(AnkiText.clean('&infin; &ne; &le; &euro;'), '∞ ≠ ≤ €');
  });

  test('CONT-03 remove imagem com aspas soltas no atributo', () {
    expect(AnkiText.clean("<img src=it's.png>texto"), 'texto');
    expect(AnkiText.clean('<img src=a"b.png>texto'), 'texto');
    // Aspas fechadas continuam protegendo o ">" de dentro do atributo.
    expect(AnkiText.clean('<img src="a>b.png">texto'), 'texto');
  });

  test('CONT-04 preserva Unicode', () {
    expect(AnkiText.clean('あ'), 'あ');
    expect(AnkiText.clean('漢字'), '漢字');
    expect(AnkiText.clean('<u>漢字</u>は😀'), '漢字は😀');
  });
}
