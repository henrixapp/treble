export * from '../proto/service';

// 20 Outer Double Ring Calibration Reference Point Names
export const OUTSIDE_CORNER_NAMES = [
  "outside1to20", "outside20to5", "outside5to12", "outside12to9", "outside9to14",
  "outside14to11", "outside11to8", "outside8to16", "outside16to7", "outside7to19",
  "outside19to3", "outside3to17", "outside17to2", "outside2to15", "outside15to10",
  "outside10to6", "outside6to13", "outside13to4", "outside4to18", "outside18to1"
] as const;

// 20 Outer Treble Ring Calibration Reference Point Names
export const TREBLE_CORNER_NAMES = [
  "treble1to20", "treble20to5", "treble5to12", "treble12to9", "treble9to14",
  "treble14to11", "treble11to8", "treble8to16", "treble16to7", "treble7to19",
  "treble19to3", "treble3to17", "treble17to2", "treble2to15", "treble15to10",
  "treble10to6", "treble6to13", "treble13to4", "treble4to18", "treble18to1"
] as const;

export const ALL_CORNER_NAMES = [
  ...OUTSIDE_CORNER_NAMES,
  ...TREBLE_CORNER_NAMES,
] as const;

export const CORNER_NAMES = OUTSIDE_CORNER_NAMES;

