import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Banco mínimo, sem tabelas: só prova que o SQLite do drift abre no
/// `flutter test` desta máquina. A T03 troca este teste pelo do AppDatabase.
class _SmokeDatabase extends GeneratedDatabase {
  _SmokeDatabase(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;
}

void main() {
  test('DATA-02 teste de fumaça: banco drift em memória abre e responde', () async {
    final db = _SmokeDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final row = await db.customSelect('SELECT 1 + 1 AS soma').getSingle();

    expect(row.read<int>('soma'), 2);
  });
}
