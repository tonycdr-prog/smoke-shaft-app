import 'package:drift/drift.dart';

import 'visits.dart';
import 'checklist_templates.dart';
import 'components.dart';

/// ChecklistResponses table - Answers to checklist items
class ChecklistResponses extends Table {
  TextColumn get id => text()();
  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get templateItemId => text().references(ChecklistTemplateItems, #id)();
  TextColumn get componentId => text().references(Components, #id).nullable()();

  // Response values (only one populated based on response type)
  TextColumn get passFailValue => text().nullable()(); // pass, fail, na
  RealColumn get numericValue => real().nullable()();
  TextColumn get textValue => text().nullable()();
  TextColumn get selectedOptions => text().nullable()(); // JSON array for multiSelect
  BoolColumn get boolValue => boolean().nullable()(); // For yes/no

  TextColumn get notes => text().nullable()();
  BoolColumn get hasDefect => boolean().withDefault(const Constant(false))();
  DateTimeColumn get respondedAt => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
