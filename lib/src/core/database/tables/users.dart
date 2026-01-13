import 'package:drift/drift.dart';

import 'companies.dart';

/// Users table - Company members/engineers
class Users extends Table {
  TextColumn get id => text()();
  TextColumn get companyId => text().references(Companies, #id)();
  TextColumn get email => text().withLength(min: 1, max: 255)();
  TextColumn get fullName => text().withLength(min: 1, max: 255)();
  TextColumn get phone => text().nullable()();
  TextColumn get role => text().withDefault(const Constant('engineer'))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get syncedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
