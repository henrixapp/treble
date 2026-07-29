export interface Coordinate {
  x: number;
  y: number;
}

export interface Picture {
  data: Uint8Array | string;
  encoding: string;
}

export interface Corner {
  name: string;
  image_coord: Coordinate;
}

export interface CameraConfig {
  cam_id: number;
  corners: Corner[];
}

export interface BoardConfig {
  camera_configs: CameraConfig[];
}

export enum Multiplicity {
  MISS = 0,
  SINGLE = 1,
  DOUBLE = 2,
  TREBLE = 3,
}

export enum Field {
  MISSFIELD = 0,
  ONE = 1,
  TWO = 2,
  THREE = 3,
  FOUR = 4,
  FIVE = 5,
  SIX = 6,
  SEVEN = 7,
  EIGHT = 8,
  NINE = 9,
  TEN = 10,
  ELEVEN = 11,
  TWELVE = 12,
  THIRTEEN = 13,
  FOURTEEN = 14,
  FIFTEEN = 15,
  SIXTEEN = 16,
  SEVENTEEN = 17,
  EIGHTEEN = 18,
  NINETEEN = 19,
  TWENTY = 20,
  SINGLEBULL = 25,
}

export interface SingleDartScore {
  multiplicity: Multiplicity;
  section: Field;
  coords: Coordinate;
  timestamp?: number;
}

export interface CameraImageRequest {
  cam_id: number;
}

export interface CameraImage {
  cam_id: number;
  image: Picture;
}

export interface ConfigStatus {
  status: number;
  status_text: string;
}

// 20 Standard Board Calibration Reference Point Names
export const CORNER_NAMES = [
  "outside1to20", "outside20to5", "outside5to12", "outside12to9", "outside9to14",
  "outside14to11", "outside11to8", "outside8to16", "outside16to7", "outside7to19",
  "outside19to3", "outside3to17", "outside17to2", "outside2to15", "outside15to10",
  "outside10to6", "outside6to13", "outside13to4", "outside4to18", "outside18to1"
] as const;
