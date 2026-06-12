import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

part 'app_database.g.dart';

enum Shelf {
  reading,
  read,
  wantToRead,
  onHold,
  didNotFinish,
}

enum NoteType {
  note,
  quote,
  thought,
}

class Books extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get author => text()();
  TextColumn? get coverUrl => text().nullable()();
  TextColumn? get isbn => text().nullable()();
  TextColumn? get description => text().nullable()();
  IntColumn get totalPages => integer()();
  IntColumn get currentPage => integer().withDefault(const Constant(0))();
  IntColumn get shelf => intEnum<Shelf>()();
  DateTimeColumn? get dateStarted => dateTime().nullable()();
  DateTimeColumn? get dateFinished => dateTime().nullable()();
  IntColumn? get rating => integer().nullable()();
  TextColumn? get genres => text().nullable()();
}

class ReadingSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().references(Books, #id)();
  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn? get endTime => dateTime().nullable()();
  IntColumn get pagesStart => integer()();
  IntColumn? get pagesEnd => integer().nullable()();
  IntColumn? get durationSeconds => integer().nullable()();
}

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get bookId => integer().references(Books, #id)();
  TextColumn get content => text()();
  IntColumn? get pageNumber => integer().nullable()();
  IntColumn get type => intEnum<NoteType>()();
  DateTimeColumn get createdAt => dateTime()();
}

class Goals extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn? get dailyPages => integer().nullable()();
  IntColumn? get dailyMinutes => integer().nullable()();
  IntColumn get yearlyBooks => integer().withDefault(const Constant(0))();
}

@DriftDatabase(tables: [Books, ReadingSessions, Notes, Goals])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {},
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'folio.sqlite'));
    return NativeDatabase(file);
  });
}
