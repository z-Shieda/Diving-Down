import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';

/// Um bloco da tradução que "Esconder traduções" cobre (HIDE-01); tocar o bloco coberto revela
/// só ele (HIDE-02). Desligar mostra tudo (HIDE-06); ligar de novo volta a cobrir.
class HiddenBlock extends StatefulWidget {
  const HiddenBlock({super.key, required this.hidden, required this.child});

  final bool hidden;
  final Widget child;

  @override
  State<HiddenBlock> createState() => _HiddenBlockState();
}

class _HiddenBlockState extends State<HiddenBlock> {
  bool _revealed = false;

  @override
  void didUpdateWidget(HiddenBlock old) {
    super.didUpdateWidget(old);
    if (old.hidden != widget.hidden) _revealed = false;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.hidden || _revealed) return widget.child;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      key: const ValueKey('hidden-block'),
      color: scheme.surfaceContainer,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => setState(() => _revealed = true),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            AppLocalizations.of(context).writingTapToReveal,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        ),
      ),
    );
  }
}
