import 'package:drift/drift.dart';

import 'visits.dart';

/// Signature types
enum SignatureType { engineer, client }

/// Signatures table - Captured signatures
class Signatures extends Table {
  TextColumn get id => text()();
  TextColumn get visitId => text().references(Visits, #id)();
  TextColumn get type =>
      textEnum<SignatureType>().withDefault(Constant(SignatureType.engineer.name))();
  TextColumn get signerName => text().withLength(min: 1, max: 255)();
  TextColumn get signerTitle => text().nullable()();
  TextColumn get signerEmail => text().nullable()();

  // Signature data
  TextColumn get localPath => text()(); // PNG file path
  TextColumn get svgData => text().nullable()(); // SVG path data for rendering
  TextColumn get remoteUrl => text().nullable()();

  // Sync status
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  DateTimeColumn get signedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
