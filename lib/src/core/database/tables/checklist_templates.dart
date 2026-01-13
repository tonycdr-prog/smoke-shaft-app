import 'package:drift/drift.dart';

import 'companies.dart';

/// Checklist item response types
enum ResponseType {
  passFailNa, // Pass, Fail, N/A
  numeric, // Numeric reading (e.g., RPM, m/s)
  text, // Free text
  photo, // Photo required
  multiSelect, // Multiple choice
  yesNo, // Yes/No
}

/// ChecklistTemplates table - Reusable checklist templates
class ChecklistTemplates extends Table {
  TextColumn get id => text()();
  TextColumn get companyId => text().references(Companies, #id).nullable()();
  TextColumn get name => text().withLength(min: 1, max: 255)();
  TextColumn get description => text().nullable()();
  TextColumn get shaftType => text().nullable()(); // natural, mechanical, or null for both
  TextColumn get serviceType => text().nullable()(); // ppm, commissioning, reactive, annual
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// ChecklistTemplateItems table - Individual items within a template
class ChecklistTemplateItems extends Table {
  TextColumn get id => text()();
  TextColumn get templateId => text().references(ChecklistTemplates, #id)();
  TextColumn get section => text().nullable()(); // Group items by section
  TextColumn get question => text()();
  TextColumn get responseType =>
      textEnum<ResponseType>().withDefault(Constant(ResponseType.passFailNa.name))();
  TextColumn get unit => text().nullable()(); // For numeric: RPM, m/s, Pa, etc.
  RealColumn get minValue => real().nullable()(); // For numeric validation
  RealColumn get maxValue => real().nullable()();
  TextColumn get options => text().nullable()(); // JSON array for multiSelect
  BoolColumn get isRequired => boolean().withDefault(const Constant(true))();
  BoolColumn get photoRequired => boolean().withDefault(const Constant(false))();
  TextColumn get helpText => text().nullable()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
