import 'package:drift/drift.dart';

import 'companies.dart';

/// DefectSeverityLevels table - Company-customizable severity levels
class DefectSeverityLevels extends Table {
  TextColumn get id => text()();
  TextColumn get companyId => text().references(Companies, #id).nullable()();
  TextColumn get name => text().withLength(min: 1, max: 50)();
  TextColumn get description => text().nullable()();
  TextColumn get color => text().nullable()(); // Hex color code
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get requiresImmediateAction =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
