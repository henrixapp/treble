part of 'db.dart';

class DLegs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get gameId => integer().nullable()();

  // @override
  // List<Object> get props => [id, gameId, ...turns];

  // @override
  // String toString() => 'Leg { id: $id player: $gameId thrws: $turns}';
}
