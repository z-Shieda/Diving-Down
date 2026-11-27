import 'dart:math';

import 'package:flutter/material.dart';

import '../data/database.dart';
import '../data/last_lesson_store.dart';
import '../domain/lessons/continue_lesson.dart';
import '../domain/lessons/lesson_repository.dart';
import '../l10n/app_localizations.dart';
import 'home_shell.dart';
import 'lessons_page.dart';
import 'settings_page.dart';

/// "Continuar: título" da última lição aberta e não concluída
/// (LOBBY-32 a LOBBY-34). Relê a lição sempre que [refresh] avisa e ao voltar
/// da lição.
class LobbyContinue extends StatefulWidget {
  const LobbyContinue({
    super.key,
    required this.db,
    required this.reading,
    required this.lastLesson,
    required this.refresh,
    this.loadPack = loadBundledLessonPack,
    this.now = DateTime.now,
    this.random,
    this.onReturn,
  });

  final AppDatabase db;
  final ReadingSettings reading;
  final LastLessonStore lastLesson;
  final Listenable refresh;
  final LessonPackLoader loadPack;
  final DateTime Function() now;
  final Random? random;

  /// SEQ-08: chamado na volta da lição, para o Início reler a sequência.
  final VoidCallback? onReturn;

  @override
  State<LobbyContinue> createState() => _LobbyContinueState();
}

class _LobbyContinueState extends State<LobbyContinue> {
  late final Future<LessonPack> _pack = widget.loadPack();
  LessonEntry? _entry;

  @override
  void initState() {
    super.initState();
    widget.refresh.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.refresh.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final key = await widget.lastLesson.key();
    final entry = key == null ? null : continueEntry(key, await LessonRepository(widget.db, await _pack).list());
    if (mounted && entry?.key != _entry?.key) setState(() => _entry = entry);
  }

  /// LOBBY-33: abre a lição; ao voltar, ela pode ter sido concluída.
  Future<void> _open(LessonEntry entry) async {
    final pack = await _pack;
    if (!mounted) return;
    await openLesson(
      context,
      db: widget.db,
      pack: pack,
      lessonKey: entry.key,
      reading: widget.reading,
      lastLesson: widget.lastLesson,
      now: widget.now,
      random: widget.random,
    );
    await _load();
    widget.onReturn?.call();
  }

  @override
  Widget build(BuildContext context) {
    final entry = _entry;
    if (entry == null) return const SizedBox.shrink();
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    const radius = 14.0;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: usesSideNavigation ? 8 : 6),
      child: CustomPaint(
        painter: _DashedBorder(color: scheme.outline, radius: radius),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            key: const ValueKey('lobby-continue'),
            borderRadius: BorderRadius.circular(radius),
            onTap: () => _open(entry),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: usesSideNavigation ? 12 : 10),
              child: Row(
                children: [
                  Icon(Icons.play_arrow, size: 20, color: scheme.secondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: '${l.lobbyContinue}: ',
                        style: TextStyle(color: scheme.onSurfaceVariant),
                        children: [
                          TextSpan(
                            text: entry.title,
                            style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A borda tracejada do "Continuar", como nas capturas.
class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(0.5));
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += 7) {
        canvas.drawPath(metric.extractPath(d, min(d + 4, metric.length)), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color || old.radius != radius;
}
