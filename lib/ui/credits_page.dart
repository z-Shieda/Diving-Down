import 'package:flutter/material.dart';

import '../domain/lessons/lesson_repository.dart';
import '../l10n/app_localizations.dart';
import 'lessons_page.dart';

/// Créditos das fontes do pacote de lições (CRED-01).
class CreditsPage extends StatefulWidget {
  const CreditsPage({super.key, this.loadPack = loadBundledLessonPack});

  final LessonPackLoader loadPack;

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  late final Future<LessonPack> _pack = widget.loadPack();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsCredits)),
      body: FutureBuilder<LessonPack>(
        future: _pack,
        builder: (context, snapshot) {
          final pack = snapshot.data;
          if (pack == null) return const Center(child: CircularProgressIndicator());
          return ListView(
            children: [
              ListTile(title: Text(l.creditsIntro)),
              for (final source in pack.sources)
                ListTile(
                  title: Text(source.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l.creditsLicense(source.license)),
                      SelectableText(source.site),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
