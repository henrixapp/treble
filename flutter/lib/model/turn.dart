part of 'db.dart';

class DTurns extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get score => integer().nullable()();
  IntColumn get legId => integer().nullable()();

/*
  Turn({this.legId, this.thrws, this.id});

  @override
  List<Object> get props => [id, ...thrws];

  @override
  String toString() => 'Turn { id: $id  thrws: $thrws}';
  int simpleScore() {
    int sum = 0;
    for (var t in thrws) {
      sum += t.simpleScore();
    }
    return sum;
  }
  */
}
