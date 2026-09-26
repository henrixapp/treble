part of 'db.dart';

extension MultiplicityOnThrw on Thrw {
  Multiplicity get multiplicity {
    if (!multiplicityy.present) return Multiplicity.MISS;
    return Multiplicity.values[multiplicityy.value];
  }

  // set multiplicity(Multiplicity e) {
  //   if (e != null) multiplicityy = e.index;
  //   print(multiplicityy);
  //   print(e);
  // }
}

class DThrws extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get multiplicityy => integer()();
  IntColumn get section => integer()();
  IntColumn get turnId => integer().nullable()();
  RealColumn get xCoord => real().nullable()();
  RealColumn get yCoord => real().nullable()();

  /*
  Multiplicity get multiplicity {
    if (multiplicityy == null) return Multiplicity.miss;
    return Multiplicity.values[multiplicityy];
  }

  set multiplicity(Multiplicity e) {
    if (e != null) multiplicityy = e.index;
    print(multiplicityy);
    print(e);
  }

 

  Thrw({this.id, Multiplicity multiplicity, this.section, this.turnId}) {
    this.multiplicity = multiplicity;
  }

  @override
  List<Object> get props => [id, multiplicity, section];

  @override
  String toString() =>
      'Thrw { id: $id multiplicity: $multiplicity sec: $section tId: $turnId}';


  }*/
}
