import 'package:drift/drift.dart';

import 'buildings.dart';

/// Smoke shaft types
enum ShaftType { natural, mechanical }

/// SmokeShafts table - Smoke ventilation shafts
class SmokeShafts extends Table {
  TextColumn get id => text()();
  TextColumn get buildingId => text().references(Buildings, #id)();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get type =>
      textEnum<ShaftType>().withDefault(Constant(ShaftType.natural.name))();
  TextColumn get location => text().nullable()(); // e.g., "Floor 3, North stairwell"
  TextColumn get qrCode => text().nullable()();
  TextColumn get nfcTagId => text().nullable()();
  TextColumn get manufacturer => text().nullable()();
  TextColumn get model => text().nullable()();
  TextColumn get serialNumber => text().nullable()();
  DateTimeColumn get installDate => dateTime().nullable()();
  DateTimeColumn get warrantyExpiry => dateTime().nullable()();
  DateTimeColumn get nextServiceDue => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
