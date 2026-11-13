import 'package:flutter/material.dart';

import '../domain/lessons/lesson_repository.dart';
import '../l10n/app_localizations.dart';
import 'catalog_page.dart';
import 'lessons_page.dart';

/// Créditos das fontes das lições e do catálogo, sem repetir (CRED-01).
class CreditsPage extends StatefulWidget {
  const CreditsPage({super.key, this.loadPack = loadBundledLessonPack, this.loadCatalog = loadBundledCatalog});

  final LessonPackLoader loadPack;
  final CatalogLoader loadCatalog;

  @override
  State<CreditsPage> createState() => _CreditsPageState();
}

class _CreditsPageState extends State<CreditsPage> {
  late final Future<List<PackSource>> _sources = _load();

  Future<List<PackSource>> _load() async {
    final pack = await widget.loadPack();
    final catalog = await widget.loadCatalog();
    return PackSource.merge([pack.sources, catalog.sources]);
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
