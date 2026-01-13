import 'package:drift/drift.dart';

import 'visits.dart';
import 'checklist_responses.dart';

/// Photo types
enum PhotoType { checklist, defect, defectClosure, general }

/// Photo sync status
enum SyncStatus { pending, uploading, synced, failed }

/// Photos table - Captured photos
class Photos extends Table {
  TextColumn get id => text()();
  TextColumn get visitId => text().references(Visits, #id).nullable()();
  TextColumn get responseId =>
      text().references(ChecklistResponses, #id).nullable()();
  TextColumn get defectId => text().nullable()(); // Reference to defects table
  TextColumn get type =>
      textEnum<PhotoType>().withDefault(Constant(PhotoType.general.name))();

  // Local storage
  TextColumn get localPath => text()();
  TextColumn get thumbnailPath => text().nullable()();
  IntColumn get fileSize => integer().nullable()();
  IntColumn get width => integer().nullable()();
  IntColumn get height => integer().nullable()();

  // Remote storage
  TextColumn get remoteUrl => text().nullable()();
  TextColumn get thumbnailUrl => text().nullable()();

  // Sync status
  TextColumn get syncStatus =>
      textEnum<SyncStatus>().withDefault(Constant(SyncStatus.pending.name))();
  IntColumn get uploadAttempts => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  TextColumn get caption => text().nullable()();
  DateTimeColumn get capturedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
