import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/database/app_database.dart';
import 'package:mass_marsh_app/services/species_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart' show inMemoryDatabasePath;
import '../support/sync_harness.dart' show useInMemorySqlite;

Map<String, dynamic> _species(String code, [String? common]) =>
    {'species_code': code, 'scientific_name': '$code sci', 'common_name': common};

void main() {
  setUpAll(useInMemorySqlite);

  late AppDatabase appDb;

  setUp(() => appDb = AppDatabase.forTesting(path: inMemoryDatabasePath));
  tearDown(() => appDb.close());

  Future<Map<String, int>> activeByCode() async {
    final rows = await (await appDb.database).query('species_lookup', columns: ['species_code', 'active']);
    return {for (final r in rows) r['species_code'] as String: r['active'] as int};
  }

  test('a code the server no longer offers stops being offered', () async {
    final db = await appDb.database;
    await cacheServerSpecies(db, [_species('DISP'), _species('DISPI'), _species('SPALT')]);

    await cacheServerSpecies(db, [_species('DISPI'), _species('SPALT')]);

    final active = await activeByCode();
    expect(active['DISP'], 0);
    expect(active['DISPI'], 1);
    expect(active['SPALT'], 1);
  });

  test('a seeded code missing from the server list is hidden', () async {
    final db = await appDb.database;
    await db.insert('species_lookup', {'species_code': 'TRMAR2', 'scientific_name': 'Triglochin maritima', 'active': 1});

    await cacheServerSpecies(db, [_species('TRMAR'), _species('SPALT')]);

    expect((await activeByCode())['TRMAR2'], 0);
  });

  test('a code the server offers again comes back with the server names', () async {
    final db = await appDb.database;
    await cacheServerSpecies(db, [_species('SPALT')]);
    await cacheServerSpecies(db, [_species('SPPAT')]);

    await cacheServerSpecies(db, [_species('SPALT', 'Saltwater Cordgrass'), _species('SPPAT')]);

    final row = (await db.query('species_lookup', where: 'species_code = ?', whereArgs: ['SPALT'])).single;
    expect(row['active'], 1);
    expect(row['common_name'], 'Saltwater Cordgrass');
  });

  test('an empty server list leaves the cached species alone', () async {
    final db = await appDb.database;
    final before = await activeByCode();

    await cacheServerSpecies(db, []);

    expect(await activeByCode(), before);
    expect(before.values.where((a) => a == 1), isNotEmpty);
  });
}
