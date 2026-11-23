import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../domain/speech/speaker.dart';
import '../l10n/app_localizations.dart';
import 'speech_scope.dart';

/// VOZ-11, EDGE-04 (011): aviso de voz japonesa ausente, com os passos do
/// [platform] (padrão `defaultTargetPlatform`).
Future<void> showNoVoiceDialog(BuildContext context, {TargetPlatform? platform}) {
  final l10n = AppLocalizations.of(context);
  final steps = (platform ?? defaultTargetPlatform) == TargetPlatform.windows
      ? l10n.speechStepsWindows
      : l10n.speechStepsAndroid;
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.speechNoVoiceTitle),
      content: Text(steps),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
}

/// Botões "Ouvir" e "Ouvir devagar" de um texto em japonês.
class ListenButtons extends StatefulWidget {
  const ListenButtons({super.key, required this.text, this.platform, this.showSlow = true, this.style});

  final String text;

  /// Sistema cujos passos o aviso mostra; padrão `defaultTargetPlatform`.
  final TargetPlatform? platform;

  /// Sem o "Ouvir devagar": o cartão do kanji do dia tem um botão só (LOBBY-39).
  final bool showSlow;

  /// Aparência dos botões; padrão a do `IconButton`.
  final ButtonStyle? style;

  @override
  State<ListenButtons> createState() => _ListenButtonsState();
}

class _ListenButtonsState extends State<ListenButtons> {
  /// Nulo fora de um [SpeechScope] (telas montadas sozinhas): sem botões.
  Speaker? _speaker;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _speaker = SpeechScope.maybeOf(context);
  }

  Future<void> _listen(Speaker speaker, {required bool slow}) async {
    final result = await speaker.speak(
      widget.text,
      slow: slow,
      owner: this,
      // VOZ-26: erro que o mecanismo informa depois de começar a fala.
      onFailure: () {
        if (mounted) _showNoVoice();
      },
    );
    if (result == SpeakResult.spoken || !mounted) return;
    await _showNoVoice();
  }

  Future<void> _showNoVoice() => showNoVoiceDialog(context, platform: widget.platform);

  @override
  void dispose() {
    // VOZ-14: sair para só a fala destes botões.
    _speaker?.stopIfOwner(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final speaker = _speaker;
    if (speaker == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          key: const Key('listen-normal'),
          icon: const Icon(Icons.volume_up),
          tooltip: l10n.listen,
          style: widget.style,
          onPressed: () => _listen(speaker, slow: false),
        ),
        if (widget.showSlow)
          IconButton(
            key: const Key('listen-slow'),
            icon: const Icon(Icons.slow_motion_video),
            tooltip: l10n.listenSlow,
            style: widget.style,
            onPressed: () => _listen(speaker, slow: true),
          ),
      ],
    );
  }
}
