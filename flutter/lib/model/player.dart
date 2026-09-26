part of 'db.dart';

class DPlayers extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get displayName => text()();
  TextColumn get avatarLink => text()();

  // @override
  // // TODO: implement props
  // List<Object> get props => [id, displayName, avatarLink];
  // String stats = "Loading";
}
