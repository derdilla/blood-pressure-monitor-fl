import 'package:health_data_store/src/database_manager.dart';
import 'package:health_data_store/src/repositories/blood_pressure_repository_impl.dart';
import 'package:health_data_store/src/types/blood_pressure_record.dart';
import 'package:health_data_store/src/types/body_position.dart';
import 'package:health_data_store/src/types/date_range.dart';
import 'package:health_data_store/src/types/measurement_location.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

import '../database_manager_test.dart';
import '../types/blood_pressure_record_test.dart';

void main() {
  sqfliteTestInit();
  test('should initialize', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    BloodPressureRepositoryImpl(db.db);
  });
  test('should store records without errors', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    await repo.add(mockRecord(sys: 123, dia: 456, pul: 789));
    await repo.add(mockRecord(sys: 123, pul: 789));
    await repo.add(mockRecord(sys: 123));
    expect(() async => repo.add(mockRecord()), throwsA(isA<AssertionError>()));
  });
  test('should return stored records', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(time: 50000, sys: 123);
    final r2 = mockRecord(
      time: 80000,
      sys: 456,
      dia: 457,
      pul: 458,
      bodyPosition: BodyPosition.sitting,
      measurementLocation: MeasurementLocation.leftUpperArm,
    );
    final r3 = mockRecord(
      time: 20000,
      sys: 788,
      pul: 789,
      bodyPosition: BodyPosition.standing,
      measurementLocation: MeasurementLocation.rightWrist,
    );
    await repo.add(r1);
    await repo.add(r2);
    await repo.add(r3);

    final values = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(20000),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values, hasLength(3));
    expect(values, containsAll([r1, r2, r3]));
  });
  test('should clear bodyPosition and measurementLocation on overwrite',
      () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(
      time: 10000,
      sys: 120,
      dia: 80,
      pul: 70,
      bodyPosition: BodyPosition.lyingDown,
      measurementLocation: MeasurementLocation.rightUpperArm,
    );
    await repo.add(r1);

    final r2 = mockRecord(time: 10000, sys: 120, dia: 80, pul: 70);
    await repo.add(r2);

    final values = await repo.get(DateRange.all());
    expect(values, [r2]);
    expect(values.first.bodyPosition, isNull);
    expect(values.first.measurementLocation, isNull);
  });
  test('should remove records', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(
      time: 10000,
      sys: 456,
      dia: 457,
      pul: 458,
      bodyPosition: BodyPosition.reclining,
      measurementLocation: MeasurementLocation.leftWrist,
    );
    await repo.add(r1);

    final values1 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values1, hasLength(1));
    expect(values1, contains(r1));

    await repo.remove(r1);
    final values2 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values2, isEmpty);
    expect(await db.db.query('BodyPosition'), isEmpty);
    expect(await db.db.query('MeasurementLocation'), isEmpty);
  });
  test('should read legacy read-only v4 db without metadata tables', () async {
    final rawDb = await openDatabase(inMemoryDatabasePath);
    addTearDown(rawDb.close);
    await rawDb.setVersion(4);
    await rawDb.execute('CREATE TABLE "Medicine" ('
        '"medID" INTEGER NOT NULL UNIQUE, "designation" TEXT NOT NULL, '
        '"defaultDose" REAL, "color" INTEGER, "removed" BOOLEAN, PRIMARY KEY("medID"));');
    await rawDb.execute('CREATE TABLE "Timestamps" ('
        '"entryID" INTEGER NOT NULL UNIQUE, "timestampUnixS" INTEGER NOT NULL, '
        'PRIMARY KEY("entryID"));');
    await rawDb.execute('CREATE TABLE "Intake" ('
        '"entryID" INTEGER NOT NULL, "medID" INTEGER NOT NULL, "dosis" REAL NOT NULL, '
        'PRIMARY KEY("entryID"));');
    await rawDb.execute('CREATE TABLE "Systolic" ("entryID" INTEGER NOT NULL, "sys" REAL, PRIMARY KEY("entryID"));');
    await rawDb.execute('CREATE TABLE "Diastolic" ("entryID" INTEGER NOT NULL, "dia" REAL, PRIMARY KEY("entryID"));');
    await rawDb.execute('CREATE TABLE "Pulse" ("entryID" INTEGER NOT NULL, "pul" REAL, PRIMARY KEY("entryID"));');
    await rawDb.execute('CREATE TABLE "Notes" ("entryID" INTEGER NOT NULL, "note" TEXT, "color" INTEGER, PRIMARY KEY("entryID"));');
    await rawDb.execute('CREATE TABLE "Weight" ("entryID" INTEGER NOT NULL, "weightKg" REAL NOT NULL, PRIMARY KEY("entryID"));');
    await rawDb.insert('Timestamps', {'entryID': 1, 'timestampUnixS': 10});
    await rawDb.insert('Systolic', {'entryID': 1, 'sys': 16.0});

    final manager = await DatabaseManager.load(rawDb, true);
    expect(await manager.db.getVersion(), 4);
    final repo = BloodPressureRepositoryImpl(manager.db);
    final values = await repo.get(DateRange.all());
    expect(values, hasLength(1));
    expect(values.first.bodyPosition, isNull);
    expect(values.first.measurementLocation, isNull);
  });
  test('should remove partial records', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(time: 10000, sys: 456, dia: 457, pul: 458);
    final r2 = mockRecord(time: 20000, sys: 123);
    final r3 = mockRecord(time: 30000, sys: 788, pul: 789);
    await repo.add(r1);
    await repo.add(r2);
    await repo.add(r3);

    final values0 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values0, hasLength(3));
    expect(values0, containsAll([r1, r2, r3]));

    await repo.remove(r1);
    final values1 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values1, hasLength(2));
    expect(values1, containsAll([r2, r3]));

    await repo.remove(r2);
    final values2 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values2, hasLength(1));
    expect(values2, containsAll([r3]));

    await repo.remove(r3);
    final values3 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values3, isEmpty);
  });
  test('overrides when inserting multiple records are at same time', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(time: 10000, sys: 456, dia: 457, pul: 458);
    final r2 = mockRecord(time: 10000, sys: 678, dia: 457, pul: 458);
    await repo.add(r1);
    await repo.add(r2);
    final values2 = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values2, hasLength(1));
    expect(values2, contains(r2));
  });
  test('should not throw when removing non existent record', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(time: 10000, sys: 456, dia: 457, pul: 458);

    await repo.remove(r1);
    final values = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(0),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values, isEmpty);
  });
  test('should not return records out of range', () async {
    final db = await mockDBManager();
    addTearDown(db.close);
    final repo = BloodPressureRepositoryImpl(db.db);
    final r1 = mockRecord(time: 10000, sys: 456, dia: 457, pul: 458);
    await repo.add(r1);

    final values = await repo.get(DateRange(
      start: DateTime.fromMillisecondsSinceEpoch(20000),
      end: DateTime.fromMillisecondsSinceEpoch(80000),
    ));
    expect(values, isEmpty);
  });
  test('should emit stream events on changes', () async {
    final db = await mockDBManager();
    addTearDown(db.close);

    int notifyCount = 0;
    BloodPressureRecord? lastRecord;

    final repo = BloodPressureRepositoryImpl(db.db);
    final subscription = repo.subscribe().listen((r) {
      lastRecord = r;
      notifyCount++;
    });
    addTearDown(subscription.cancel);
    final r = mockRecord(time: 10000, sys: 456, dia: 457, pul: 458);
    expect(notifyCount, 0);
    expect(lastRecord, null);
    await repo.add(r);
    expect(notifyCount, 1);
    expect(lastRecord?.time.millisecondsSinceEpoch, 10000);
    await repo.add(mockRecord(time: 20000, sys: 123));
    expect(notifyCount, 2);
    expect(lastRecord?.time.millisecondsSinceEpoch, 20000);
    await repo.add(mockRecord(time: 30000, sys: 788, pul: 789));
    expect(notifyCount, 3);
    expect(lastRecord?.time.millisecondsSinceEpoch, 30000);
    await repo.remove(r);
    expect(notifyCount, 4);
    expect(lastRecord?.time.millisecondsSinceEpoch, null);
  });
}
