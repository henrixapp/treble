export * from '../proto/service';

// 20 Standard Board Calibration Reference Point Names
export const CORNER_NAMES = [
  "outside1to20", "outside20to5", "outside5to12", "outside12to9", "outside9to14",
  "outside14to11", "outside11to8", "outside8to16", "outside16to7", "outside7to19",
  "outside19to3", "outside3to17", "outside17to2", "outside2to15", "outside15to10",
  "outside10to6", "outside6to13", "outside13to4", "outside4to18", "outside18to1"
] as const;
