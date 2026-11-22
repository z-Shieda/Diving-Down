import 'dart:convert';

import 'package:flutter/material.dart';

import '../domain/lessons/lesson_repository.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'lessons_page.dart';

/// As fontes de um conjunto de dados embutido.
typedef SourcesLoader = Future<List<PackSource>> Function();

/// As fontes dos dados da escrita (NAV-03): KanjiVG e KANJIDIC2 em `kanji_v1.json`, JMdict em
/// `words_v1.json`.
Future<List<PackSource>> loadWritingSources() async => [
      for (final path in ['assets/writing/kanji_v1.json', 'assets/writing/words_v1.json'])
        for (final s in ((jsonDecode(await loadAssetText(path)) as Map<String, Object?>)['fontes'] as List<Object?>)
            .cast<Map<String, Object?>>())
          PackSource(name: s['nome'] as String, license: s['licenca'] as String, site: s['site'] as String),
    ];

/// Créditos das fontes das lições, do catálogo e da escrita, sem repetir (CRED-01, NAV-03).
class CreditsPage extends StatefulWidget {
  const CreditsPage({
    super.key,
    this.loadPack = loadBundledLessonPack,
    this.loadCatalog = loadBundledCatalog,
    this.loadWriting = loadWritingSources,
  });

  final LessonPackLoader loadPack;
  final CatalogLoader loadCatalog;
  final SourcesLoader loadWriting;

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  late final Future<List<PackSource>> _sources = _load();

  Future<List<PackSource>> _load() async {
    final pack = await widget.loadPack();
    final catalog = await widget.loadCatalog();
    final writing = await widget.loadWriting();
    return PackSource.merge([pack.sources, catalog.sources, writing]);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsCredits)),
      body: FutureBuilder<List<PackSource>>(
        future: _sources,
        builder: (context, snapshot) {
          final sources = snapshot.data;
          if (sources == null) return const Center(child: CircularProgressIndicator());
          return ListView(
            children: [
              ListTile(title: Text(l.creditsIntro)),
              for (final source in sources)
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
