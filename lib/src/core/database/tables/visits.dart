import 'package:drift/drift.dart';

import 'smoke_shafts.dart';
import 'users.dart';
import 'checklist_templates.dart';

/// Visit types
enum VisitType { ppm, commissioning, reactive, annual }

/// Visit status
enum VisitStatus { scheduled, inProgress, completed, cancelled }

/// Visits table - Maintenance visits
class Visits extends Table {
  TextColumn get id => text()();
  TextColumn get shaftId => text().references(SmokeShafts, #id)();
  TextColumn get engineerId => text().references(Users, #id).nullable()();
  TextColumn get templateId => text().references(ChecklistTemplates, #id).nullable()();
  TextColumn get type =>
      textEnum<VisitType>().withDefault(Constant(VisitType.ppm.name))();
  TextColumn get status =>
      textEnum<VisitStatus>().withDefault(Constant(VisitStatus.scheduled.name))();
  DateTimeColumn get scheduledDate => dateTime()();
  DateTimeColumn get startedAt => dateTime().nullable()();
  DateTimeColumn get completedAt => dateTime().nullable()();
  TextColumn get notes => text().nullable()();
  TextColumn get engineerSignatureId => text().nullable()();
  TextColumn get clientSignatureId => text().nullable()();
  TextColumn get clientName => text().nullable()();
  TextColumn get pdfUrl => text().nullable()();
  TextColumn get localPdfPath => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
