import 'dart:async';

import '../domain/speech/speaker.dart';
import 'process_runner.dart';

/// Caminhos do Open JTalk nos pacotes do Debian/Ubuntu (design.md): o
/// programa no PATH ou em [program], o dicionário e a voz.
class JTalkPaths {
  JTalkPaths._();

  static const program = '/usr/bin/open_jtalk';
  static const dictionary = '/var/lib/mecab/dic/open-jtalk/naist-jdic';
  static const voice = '/usr/share/hts-voice/nitech-jp-atr503-m001/nitech_jp_atr503_m001.htsvoice';

  /// Tocadores de WAV, nesta ordem: PipeWire, PulseAudio, ALSA.
  static const players = [
    ('pw-play', <String>[]),
    ('paplay', <String>[]),
    ('aplay', ['-q']),
  ];
}

/// [Speaker] do Linux: o Open JTalk do sistema grava um WAV e um tocador o toca,
/// tudo como processo pelo [ProcessRunner], sem internet (LNX-10..17).
///
/// Os arquivos são conferidos a cada pedido: instalar com o app aberto faz o
/// próximo pedido falar (LNX-16). `speak` responde ao iniciar o tocador, como o
/// `TtsSpeaker`; saída ≠ 0 do tocador que não foi parado por nós chega a quem
/// pediu por [reportFailure] (VOZ-26).
class JTalkSpeaker with SpeechOwnership {
  JTalkSpeaker({ProcessRunner? runner}) : _runner = runner ?? IoProcessRunner();

  final ProcessRunner _runner;

  /// Tocador da fala em curso; `null` quando nada toca.
  RunningProcess? _player;

  /// Muda a cada pedido e a cada parada: um pedido trocado por outro (ou parado)
  /// durante a síntese não inicia o tocador.
  int _turn = 0;

  /// Síntese em curso: um pedido novo espera ela terminar antes de gravar os
  /// mesmos arquivos (F1 da 015), e o pedido antigo, já trocado, não toca.
  Future<void>? _synthesis;

  @override
  Future<SpeakResult> speakText(String text, {required bool slow}) async {
    await stopSpeaking(); // LNX-12: a fala anterior para antes da nova.
    final turn = _turn;
    // SPEC_DEVIATION: LNX-40 ("só espaços → fala a frente") fica acima do speaker,
    // em SpeechText.forCard, que troca a leitura em branco pela frente.
    // Reason: aqui não há frente; o speaker só garante que o open_jtalk nunca
    // recebe texto vazio, e não há o que falar (como o flutter_tts, que aceita).
    // LNX-43: o open_jtalk lê só a primeira linha e falha com quebra no início;
    // as linhas viram uma frase só, separadas por 、.
    text = text.split(RegExp(r'[\r\n]+')).map((l) => l.trim()).where((l) => l.isNotEmpty).join('、');
    if (text.isEmpty) return SpeakResult.spoken;

    final program = await _runner.which('open_jtalk') ??
        (await _runner.exists(JTalkPaths.program) ? JTalkPaths.program : null);
    if (program == null ||
        !await _runner.exists(JTalkPaths.dictionary) ||
        !await _runner.exists(JTalkPaths.voice)) {
      return SpeakResult.noJapaneseVoice;
    }

    final previous = _synthesis;
    if (previous != null) await previous;
    if (turn != _turn) return SpeakResult.spoken; // Trocado enquanto esperava.
    final done = Completer<void>();
    _synthesis = done.future;
    try {
      return await _synthesize(text, slow: slow, program: program, turn: turn);
    } finally {
      if (identical(_synthesis, done.future)) _synthesis = null;
      done.complete();
    }
  }

  Future<SpeakResult> _synthesize(String text, {required bool slow, required String program, required int turn}) async {
    final dir = _runner.tempDir;
    final txt = '$dir/fala.txt';
    final wav = '$dir/fala.wav';
    try {
      await _runner.writeText(txt, text);
      final code = await _runner.run(program, [
        '-x', JTalkPaths.dictionary,
        '-m', JTalkPaths.voice,
        '-r', slow ? '0.5' : '1.0',
        '-ow', wav,
        txt,
      ]);
      if (code != 0) return SpeakResult.failed;

      (String, List<String>)? player;
      for (final (name, args) in JTalkPaths.players) {
        final path = await _runner.which(name);
        if (path != null) {
          player = (path, args);
          break;
        }
      }
      if (player == null) return SpeakResult.failed;
      // Trocado ou parado durante a síntese: quem pediu não ouve nada, sem aviso.
      if (turn != _turn) return SpeakResult.spoken;

      final process = await _runner.start(player.$1, [...player.$2, wav]);
      // Parado enquanto o tocador iniciava (F2 da 015): o tocador não segue.
      if (turn != _turn) {
        process.kill();
        return SpeakResult.spoken;
      }
      _player = process;
      process.exitCode.then((code) {
        if (!identical(_player, process)) return; // Parado por nós.
        _player = null;
        if (code != 0) reportFailure();
      });
      return SpeakResult.spoken;
    } catch (_) {
      return SpeakResult.failed;
    }
  }

  @override
  Future<void> stopSpeaking() async {
    _turn++;
    final player = _player;
    _player = null;
    player?.kill();
  }
}
