import 'package:drift/drift.dart';

import 'smoke_shafts.dart';

/// Component types for smoke shafts
enum ComponentType {
  // Natural shaft components
  aov, // Automatic Opening Vent
  smokeDamper,
  controlPanel,
  fireAlarmInterface,

  // Mechanical shaft components
  extractFan,
  inletDamper,
  inverterVfd, // Variable Frequency Drive
  pressureSensor,
  smokeDetector,

  // Common
  other,
}

/// Components table - Individual components within shafts
class Components extends Table {
  TextColumn get id => text()();
  TextColumn get shaftId => text().references(SmokeShafts, #id)();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get type =>
      textEnum<ComponentType>().withDefault(Constant(ComponentType.other.name))();
  TextColumn get manufacturer => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  TextColumn get location => text().nullable()(); // Location within shaft
  TextColumn get qrCode => text().nullable()();
  TextColumn get nfcTagId => text().nullable()();
  DateTimeColumn get installDate => dateTime().nullable()();
  DateTimeColumn get warrantyExpiry => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
