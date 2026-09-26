part of 'db.dart';

class DGames extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get mtchId => integer().nullable()();
  IntColumn get playerId => integer().nullable()();

  // @override
  // List<Object> get props => [id, mtchId, ...legs];

  // @override
  //String toString() => 'Game { id: $id mtchId: $mtchId thrws: $legs}';
}
