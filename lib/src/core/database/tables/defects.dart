import 'package:drift/drift.dart';

import 'visits.dart';
import 'components.dart';
import 'checklist_responses.dart';
import 'defect_severity_levels.dart';
import 'users.dart';

/// Defect status
enum DefectStatus { open, inProgress, closed, deferred }

/// Defects table - Logged defects
class Defects extends Table {
  TextColumn get id => text()();
  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get componentId => text().references(Components, #id).nullable()();
  TextColumn get responseId =>
      text().references(ChecklistResponses, #id).nullable()();
  TextColumn get severityId =>
      text().references(DefectSeverityLevels, #id).nullable()();
  TextColumn get reportedById => text().references(Users, #id).nullable()();
  TextColumn get closedById => text().references(Users, #id).nullable()();

  TextColumn get title => text().withLength(min: 1, max: 255)();
  TextColumn get description => text()();
  TextColumn get status =>
      textEnum<DefectStatus>().withDefault(Constant(DefectStatus.open.name))();
  TextColumn get location => text().nullable()();
  TextColumn get recommendedAction => text().nullable()();

  // Closure details
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get closureNotes => text().nullable()();
  TextColumn get closurePhotoId => text().nullable()(); // Reference to photos table

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
