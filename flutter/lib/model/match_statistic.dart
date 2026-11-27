part of 'db.dart';

class DMatchStatistics extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get playerId => integer()();
  IntColumn get matchId => integer().nullable()();
  IntColumn get gameType => integer()();
  DateTimeColumn get date => dateTime()();
  RealColumn get average => real()();
  RealColumn get firstNineAverage => real()();
  RealColumn get checkoutPercentage => real()();
  IntColumn get plus60 => integer().withDefault(const Constant(0))();
  IntColumn get plus80 => integer().withDefault(const Constant(0))();
  IntColumn get plus100 => integer().withDefault(const Constant(0))();
  IntColumn get plus120 => integer().withDefault(const Constant(0))();
  IntColumn get plus140 => integer().withDefault(const Constant(0))();
  IntColumn get plus180 => integer().withDefault(const Constant(0))();
  IntColumn get legStart => integer().withDefault(const Constant(501))();
  IntColumn get inType => integer().withDefault(const Constant(0))();
  IntColumn get outType => integer().withDefault(const Constant(1))();
  TextColumn get extraStats => text().withDefault(const Constant('{}'))();
  TextColumn get modeConfig => text().withDefault(const Constant('{}'))();
}
