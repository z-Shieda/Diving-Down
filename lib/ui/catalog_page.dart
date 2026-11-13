import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/catalog/catalog_service.dart';
import '../domain/rule_error.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';

/// Lê o catálogo. Os testes podem trocar por outro.
typedef CatalogLoader = Future<Catalog> Function();

/// O catálogo embutido no app (CAT-09: sem rede).
/// Lê os bytes e decodifica aqui: sem o cache e o isolate de `loadString`.
Future<Catalog> loadBundledCatalog() async {
  final data = await rootBundle.load('assets/catalog/catalog_ja_v1.json');
  return Catalog.parse(utf8.decode(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes)));
}

/// Nome do deck do catálogo na língua da interface (AD-005).
String catalogDeckName(AppLocalizations l, CatalogDeck deck) => switch (deck.id) {
      'hiragana' => l.catalogHiraganaName,
      'katakana' => l.catalogKatakanaName,
      'kanji-basicos' => l.catalogKanjiName,
      _ => deck.id,
    };

/// Frase que diz o que o deck ensina.
String catalogDeckDescription(AppLocalizations l, CatalogDeck deck) => switch (deck.id) {
      'hiragana' => l.catalogHiraganaDescription,
      'katakana' => l.catalogKatakanaDescription,
      'kanji-basicos' => l.catalogKanjiDescription,
      _ => '',
    };

/// Conteúdo pronto: CAT-01 a CAT-03, CAT-06, CAT-07.
class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key, required this.db, this.loadCatalog = loadBundledCatalog, this.now = DateTime.now});

  final AppDatabase db;
  final CatalogLoader loadCatalog;
  final DateTime Function() now;

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  late final _service = CatalogService(widget.db, now: widget.now);
  Catalog? _catalog;
  Set<String> _added = const {};

  /// Ids sendo gravados: o botão fica desativado para não adicionar duas vezes.
  final Set<String> _adding = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final catalog = await widget.loadCatalog();
    final added = await _service.addedIds();
    if (mounted) {
      setState(() {
        _catalog = catalog;
        _added = added;
      });
    }
  }

  /// CAT-02: cria o deck com o nome na língua do app; CAT-07: falha não deixa nada.
  Future<void> _add(CatalogDeck deck) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding.add(deck.id));
    String message;
    try {
      final created = await _service.add(deck, catalogDeckName(l, deck));
      message = l.catalogDeckAdded(created.name);
    } on RuleError catch (e) {
      message = ruleMessage(l, e);
    } catch (_) {
      message = l.catalogAddFailed;
    }
    final added = await _service.addedIds();
    if (!mounted) return;
    setState(() {
      _adding.remove(deck.id);
      _added = added;
    });
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final catalog = _catalog;
    return Scaffold(
      appBar: AppBar(title: Text(l.catalogTitle)),
      body: catalog == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                for (final deck in catalog.decks)
                  ListTile(
                    title: Text(catalogDeckName(l, deck)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.catalogCardCount(deck.cardCount)),
                        Text(catalogDeckDescription(l, deck)),
                      ],
                    ),
                    trailing: _added.contains(deck.id)
                        ? Text(l.catalogAlreadyAdded)
                        : FilledButton(
                            onPressed: _adding.contains(deck.id) ? null : () => _add(deck),
                            child: Text(l.catalogAdd),
                          ),
                  ),
              ],
            ),
    );
  }
}
