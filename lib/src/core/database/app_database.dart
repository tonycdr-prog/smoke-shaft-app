import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// Import all tables
import 'tables/companies.dart';
import 'tables/users.dart';
import 'tables/sites.dart';
import 'tables/buildings.dart';
import 'tables/smoke_shafts.dart';
import 'tables/components.dart';
import 'tables/checklist_templates.dart';
import 'tables/visits.dart';
import 'tables/checklist_responses.dart';
import 'tables/photos.dart';
import 'tables/defect_severity_levels.dart';
import 'tables/defects.dart';
import 'tables/signatures.dart';

// Export tables for external use
export 'tables/companies.dart';
export 'tables/users.dart';
export 'tables/sites.dart';
export 'tables/buildings.dart';
export 'tables/smoke_shafts.dart';
export 'tables/components.dart';
export 'tables/checklist_templates.dart';
export 'tables/visits.dart';
export 'tables/checklist_responses.dart';
export 'tables/photos.dart';
export 'tables/defect_severity_levels.dart';
export 'tables/defects.dart';
export 'tables/signatures.dart';

part 'app_database.g.dart';

/// Main application database
@DriftDatabase(tables: [
  Companies,
  Users,
  Sites,
  Buildings,
  SmokeShafts,
  Components,
  ChecklistTemplates,
  ChecklistTemplateItems,
  Visits,
  ChecklistResponses,
  Photos,
  DefectSeverityLevels,
  Defects,
  Signatures,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // For testing with in-memory database
  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
        // Seed default severity levels
        await _seedDefaultSeverityLevels();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Handle migrations here
      },
    );
  }

  /// Seed default defect severity levels
  Future<void> _seedDefaultSeverityLevels() async {
    final defaultLevels = [
      DefectSeverityLevelsCompanion.insert(
        id: const Value('severity-critical'),
        name: 'Critical',
        description: const Value('Requires immediate action - safety risk'),
        color: const Value('#D32F2F'),
        sortOrder: const Value(1),
        isDefault: const Value(true),
        requiresImmediateAction: const Value(true),
      ),
      DefectSeverityLevelsCompanion.insert(
        id: const Value('severity-high'),
        name: 'High',
        description: const Value('Requires urgent attention within 24 hours'),
        color: const Value('#F44336'),
        sortOrder: const Value(2),
        isDefault: const Value(true),
        requiresImmediateAction: const Value(false),
      ),
      DefectSeverityLevelsCompanion.insert(
        id: const Value('severity-medium'),
        name: 'Medium',
        description: const Value('Should be addressed within 7 days'),
        color: const Value('#FFA726'),
        sortOrder: const Value(3),
        isDefault: const Value(true),
        requiresImmediateAction: const Value(false),
      ),
      DefectSeverityLevelsCompanion.insert(
        id: const Value('severity-low'),
        name: 'Low',
        description: const Value('Can be addressed at next scheduled visit'),
        color: const Value('#4CAF50'),
        sortOrder: const Value(4),
        isDefault: const Value(true),
        requiresImmediateAction: const Value(false),
      ),
    ];

    for (final level in defaultLevels) {
      await into(defectSeverityLevels).insert(
        level,
        mode: InsertMode.insertOrIgnore,
      );
    }
  }

  /// Clear all data (for logout/testing)
  Future<void> clearAllData() async {
    await transaction(() async {
      // Delete in reverse order of dependencies
      await delete(signatures).go();
      await delete(defects).go();
      await delete(photos).go();
      await delete(checklistResponses).go();
      await delete(visits).go();
      await delete(checklistTemplateItems).go();
      await delete(checklistTemplates).go();
      await delete(defectSeverityLevels).go();
      await delete(components).go();
      await delete(smokeShafts).go();
      await delete(buildings).go();
      await delete(sites).go();
      await delete(users).go();
      await delete(companies).go();

      // Re-seed default severity levels
      await _seedDefaultSeverityLevels();
    });
  }
}

/// Open database connection
LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'smoke_shaft.db'));
    return NativeDatabase.createInBackground(file);
  });
}

/// Database provider for Riverpod
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();

  ref.onDispose(() {
    db.close();
  });

  return db;
});
