import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/domain/writing/fallback_recognizer.dart';
import 'package:diving_down/domain/writing/kanji_dictionary.dart';
import 'package:diving_down/domain/writing/recognizer.dart';
import 'package:diving_down/domain/writing/segmenter.dart';
import 'package:diving_down/domain/writing/stroke_library.dart';
import 'package:diving_down/domain/writing/translator.dart';
import 'package:diving_down/domain/writing/word_dictionary.dart';
import 'package:diving_down/ui/writing_page.dart';

/// Reconhecedor falso: devolve [answer] para a tinta (ou lança [error]) e grava cada tinta
/// recebida. Com [hold], cada pedido espera um completer em [pending].
class FakeRecognizer implements HandwritingRecognizer {
  FakeRecognizer([this.answer]);

  List<String> Function(Ink ink)? answer;
  Object? error;
  bool hold = false;
  bool never = false;
  final List<Ink> calls = [];
  final List<Completer<List<String>>> pending = [];

  @override
  Future<List<String>> recognize(Ink ink) {
    calls.add(ink);
    if (never) return Completer<List<String>>().future;
    if (hold) {
      final c = Completer<List<String>>();
      pending.add(c);
      return c.future;
    }
    if (error != null) return Future.error(error!);
    return Future.value(answer!(ink));
  }
}

/// Tradutor falso: devolve [answer] ou lança; grava as frases pedidas.
class FakeTranslator implements Translator {
  FakeTranslator([this.answer = 'tradução']);

  String answer;
  bool fail = false;
  bool never = false;
  final List<String> calls = [];

  @override
  Future<String> translate(String ja) {
    calls.add(ja);
    if (never) return Completer<String>().future;
    if (fail) return Future.error(const TranslationException('sem rede'));
    return Future.value(answer);
  }
}

/// Os dados reais do app, lidos uma vez do disco (sem rootBundle, que não termina no relógio
/// falso dos testes de tela).
class WritingData {
  WritingData._(this.strokes, this.kanji, this.segmenter);

  final StrokeLibrary strokes;
  final KanjiDictionary kanji;
  final Segmenter segmenter;

  static WritingData? _cached;

  static WritingData load() => _cached ??= () {
        final bytes = File('assets/writing/strokes_v1.bin').readAsBytesSync();
        final strokes = StrokeLibrary.parse(ByteData.sublistView(Uint8List.fromList(bytes)));
        final kanji = KanjiDictionary.parse(File('assets/writing/kanji_v1.json').readAsStringSync());
        final packs = [
          for (final name in ['pack_ja_v1.json', 'pack_ja_v2.json'])
            LessonPack.parse(File('assets/lessons/$name').readAsStringSync()),
        ];
        final words = WordDictionary.build(
          jmdictJson: File('assets/writing/words_v1.json').readAsStringSync(),
          lessonWords: [for (final l in LessonPack.combine(packs).lessons) ...l.words],
        );
        return WritingData._(strokes, kanji, Segmenter(words, kanji));
      }();
}

/// O kit da escrita com os dados reais e o reconhecimento e a tradução falsos.
class FakeWritingKit {
  FakeWritingKit({
    List<String> Function(Ink ink)? candidates,
    List<String> Function(Ink ink)? offlineCandidates,
    Translator? translator,
  })  : online = FakeRecognizer(candidates ?? ((_) => const ['日', '目', '白', '旧', '田'])),
        offline = FakeRecognizer(offlineCandidates ?? ((_) => const ['月', '用', '円', '冂', '同'])),
        translator = translator ?? FakeTranslator();

  final FakeRecognizer online;
  final FakeRecognizer offline;
  final Translator translator;

  late final WritingKit kit = () {
    final data = WritingData.load();
    return WritingKit(
      strokes: data.strokes,
      kanji: data.kanji,
      segmenter: data.segmenter,
      recognizer: FallbackRecognizer(online, offline),
      translator: translator,
    );
  }();

  Future<WritingKit> load() async => kit;
}
