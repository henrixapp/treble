// This is a generated file - do not edit.
//
// Generated from service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use multiplicityDescriptor instead')
const Multiplicity$json = {
  '1': 'Multiplicity',
  '2': [
    {'1': 'MISS', '2': 0},
    {'1': 'SINGLE', '2': 1},
    {'1': 'DOUBLE', '2': 2},
    {'1': 'TREBLE', '2': 3},
  ],
};

/// Descriptor for `Multiplicity`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List multiplicityDescriptor = $convert.base64Decode(
    'CgxNdWx0aXBsaWNpdHkSCAoETUlTUxAAEgoKBlNJTkdMRRABEgoKBkRPVUJMRRACEgoKBlRSRU'
    'JMRRAD');

@$core.Deprecated('Use fieldDescriptor instead')
const Field$json = {
  '1': 'Field',
  '2': [
    {'1': 'MISSFIELD', '2': 0},
    {'1': 'ONE', '2': 1},
    {'1': 'TWO', '2': 2},
    {'1': 'THREE', '2': 3},
    {'1': 'FOUR', '2': 4},
    {'1': 'FIVE', '2': 5},
    {'1': 'SIX', '2': 6},
    {'1': 'SEVEN', '2': 7},
    {'1': 'EIGHT', '2': 8},
    {'1': 'NINE', '2': 9},
    {'1': 'TEN', '2': 10},
    {'1': 'ELEVEN', '2': 11},
    {'1': 'TWELVE', '2': 12},
    {'1': 'THIRTEEN', '2': 13},
    {'1': 'FOURTEEN', '2': 14},
    {'1': 'FIFTEEN', '2': 15},
    {'1': 'SIXTEEN', '2': 16},
    {'1': 'SEVENTEEN', '2': 17},
    {'1': 'EIGHTEEN', '2': 18},
    {'1': 'NINETEEN', '2': 19},
    {'1': 'TWENTY', '2': 20},
    {'1': 'SINGLEBULL', '2': 25},
  ],
};

/// Descriptor for `Field`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List fieldDescriptor = $convert.base64Decode(
    'CgVGaWVsZBINCglNSVNTRklFTEQQABIHCgNPTkUQARIHCgNUV08QAhIJCgVUSFJFRRADEggKBE'
    'ZPVVIQBBIICgRGSVZFEAUSBwoDU0lYEAYSCQoFU0VWRU4QBxIJCgVFSUdIVBAIEggKBE5JTkUQ'
    'CRIHCgNURU4QChIKCgZFTEVWRU4QCxIKCgZUV0VMVkUQDBIMCghUSElSVEVFThANEgwKCEZPVV'
    'JURUVOEA4SCwoHRklGVEVFThAPEgsKB1NJWFRFRU4QEBINCglTRVZFTlRFRU4QERIMCghFSUdI'
    'VEVFThASEgwKCE5JTkVURUVOEBMSCgoGVFdFTlRZEBQSDgoKU0lOR0xFQlVMTBAZ');

@$core.Deprecated('Use throwOutcomeTypeDescriptor instead')
const ThrowOutcomeType$json = {
  '1': 'ThrowOutcomeType',
  '2': [
    {'1': 'CONFIRMED', '2': 0},
    {'1': 'CORRECTED', '2': 1},
    {'1': 'FALSE_POSITIVE', '2': 2},
  ],
};

/// Descriptor for `ThrowOutcomeType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List throwOutcomeTypeDescriptor = $convert.base64Decode(
    'ChBUaHJvd091dGNvbWVUeXBlEg0KCUNPTkZJUk1FRBAAEg0KCUNPUlJFQ1RFRBABEhIKDkZBTF'
    'NFX1BPU0lUSVZFEAI=');

@$core.Deprecated('Use statusTypeDescriptor instead')
const StatusType$json = {
  '1': 'StatusType',
  '2': [
    {'1': 'FAIL', '2': 0},
    {'1': 'SUCCESS', '2': 1},
  ],
};

/// Descriptor for `StatusType`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List statusTypeDescriptor =
    $convert.base64Decode('CgpTdGF0dXNUeXBlEggKBEZBSUwQABILCgdTVUNDRVNTEAE=');

@$core.Deprecated('Use coordinateDescriptor instead')
const Coordinate$json = {
  '1': 'Coordinate',
  '2': [
    {'1': 'x', '3': 1, '4': 1, '5': 1, '10': 'x'},
    {'1': 'y', '3': 2, '4': 1, '5': 1, '10': 'y'},
  ],
};

/// Descriptor for `Coordinate`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List coordinateDescriptor = $convert
    .base64Decode('CgpDb29yZGluYXRlEgwKAXgYASABKAFSAXgSDAoBeRgCIAEoAVIBeQ==');

@$core.Deprecated('Use pictureDescriptor instead')
const Picture$json = {
  '1': 'Picture',
  '2': [
    {'1': 'data', '3': 1, '4': 1, '5': 12, '10': 'data'},
    {'1': 'encoding', '3': 2, '4': 1, '5': 9, '10': 'encoding'},
  ],
};

/// Descriptor for `Picture`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pictureDescriptor = $convert.base64Decode(
    'CgdQaWN0dXJlEhIKBGRhdGEYASABKAxSBGRhdGESGgoIZW5jb2RpbmcYAiABKAlSCGVuY29kaW'
    '5n');

@$core.Deprecated('Use lineDescriptor instead')
const Line$json = {
  '1': 'Line',
  '2': [
    {
      '1': 'a',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'a'
    },
    {
      '1': 'b',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'b'
    },
  ],
};

/// Descriptor for `Line`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List lineDescriptor = $convert.base64Decode(
    'CgRMaW5lEjIKAWEYASABKAsyJC5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuQ29vcmRpbmF0ZV'
    'IBYRIyCgFiGAIgASgLMiQuYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLkNvb3JkaW5hdGVSAWI=');

@$core.Deprecated('Use namedLineDescriptor instead')
const NamedLine$json = {
  '1': 'NamedLine',
  '2': [
    {'1': 'strategy_name', '3': 1, '4': 1, '5': 9, '10': 'strategyName'},
    {
      '1': 'line',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Line',
      '10': 'line'
    },
    {'1': 'confidence', '3': 3, '4': 1, '5': 2, '10': 'confidence'},
    {
      '1': 'tip_point',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'tipPoint'
    },
    {'1': 'failed', '3': 5, '4': 1, '5': 8, '10': 'failed'},
    {'1': 'fail_reason', '3': 6, '4': 1, '5': 9, '10': 'failReason'},
  ],
};

/// Descriptor for `NamedLine`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List namedLineDescriptor = $convert.base64Decode(
    'CglOYW1lZExpbmUSIwoNc3RyYXRlZ3lfbmFtZRgBIAEoCVIMc3RyYXRlZ3lOYW1lEjIKBGxpbm'
    'UYAiABKAsyHi5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuTGluZVIEbGluZRIeCgpjb25maWRl'
    'bmNlGAMgASgCUgpjb25maWRlbmNlEkEKCXRpcF9wb2ludBgEIAEoCzIkLmFwcC5oZW5yaXguZG'
    'FydG9uLnNlcnZlci5Db29yZGluYXRlUgh0aXBQb2ludBIWCgZmYWlsZWQYBSABKAhSBmZhaWxl'
    'ZBIfCgtmYWlsX3JlYXNvbhgGIAEoCVIKZmFpbFJlYXNvbg==');

@$core.Deprecated('Use cornerDescriptor instead')
const Corner$json = {
  '1': 'Corner',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {
      '1': 'image_coord',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'imageCoord'
    },
  ],
};

/// Descriptor for `Corner`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cornerDescriptor = $convert.base64Decode(
    'CgZDb3JuZXISEgoEbmFtZRgBIAEoCVIEbmFtZRJFCgtpbWFnZV9jb29yZBgCIAEoCzIkLmFwcC'
    '5oZW5yaXguZGFydG9uLnNlcnZlci5Db29yZGluYXRlUgppbWFnZUNvb3Jk');

@$core.Deprecated('Use cameraConfigDescriptor instead')
const CameraConfig$json = {
  '1': 'CameraConfig',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
    {
      '1': 'corners',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.Corner',
      '10': 'corners'
    },
  ],
};

/// Descriptor for `CameraConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraConfigDescriptor = $convert.base64Decode(
    'CgxDYW1lcmFDb25maWcSFQoGY2FtX2lkGAEgASgJUgVjYW1JZBI6Cgdjb3JuZXJzGAIgAygLMi'
    'AuYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLkNvcm5lclIHY29ybmVycw==');

@$core.Deprecated('Use boardConfigDescriptor instead')
const BoardConfig$json = {
  '1': 'BoardConfig',
  '2': [
    {
      '1': 'camera_configs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.CameraConfig',
      '10': 'cameraConfigs'
    },
  ],
};

/// Descriptor for `BoardConfig`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List boardConfigDescriptor = $convert.base64Decode(
    'CgtCb2FyZENvbmZpZxJNCg5jYW1lcmFfY29uZmlncxgBIAMoCzImLmFwcC5oZW5yaXguZGFydG'
    '9uLnNlcnZlci5DYW1lcmFDb25maWdSDWNhbWVyYUNvbmZpZ3M=');

@$core.Deprecated('Use singleDartScoreDescriptor instead')
const SingleDartScore$json = {
  '1': 'SingleDartScore',
  '2': [
    {
      '1': 'multiplicity',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.Multiplicity',
      '10': 'multiplicity'
    },
    {
      '1': 'section',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.Field',
      '10': 'section'
    },
    {
      '1': 'coords',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'coords'
    },
    {'1': 'hit_zoom_jpeg', '3': 4, '4': 1, '5': 12, '10': 'hitZoomJpeg'},
    {'1': 'event_id', '3': 5, '4': 1, '5': 9, '10': 'eventId'},
  ],
};

/// Descriptor for `SingleDartScore`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List singleDartScoreDescriptor = $convert.base64Decode(
    'Cg9TaW5nbGVEYXJ0U2NvcmUSSgoMbXVsdGlwbGljaXR5GAEgASgOMiYuYXBwLmhlbnJpeC5kYX'
    'J0b24uc2VydmVyLk11bHRpcGxpY2l0eVIMbXVsdGlwbGljaXR5EjkKB3NlY3Rpb24YAiABKA4y'
    'Hy5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuRmllbGRSB3NlY3Rpb24SPAoGY29vcmRzGAMgAS'
    'gLMiQuYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLkNvb3JkaW5hdGVSBmNvb3JkcxIiCg1oaXRf'
    'em9vbV9qcGVnGAQgASgMUgtoaXRab29tSnBlZxIZCghldmVudF9pZBgFIAEoCVIHZXZlbnRJZA'
    '==');

@$core.Deprecated('Use throwOutcomeDescriptor instead')
const ThrowOutcome$json = {
  '1': 'ThrowOutcome',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {
      '1': 'outcome',
      '3': 2,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.ThrowOutcomeType',
      '10': 'outcome'
    },
    {
      '1': 'corrected_multiplicity',
      '3': 3,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.Multiplicity',
      '10': 'correctedMultiplicity'
    },
    {
      '1': 'corrected_section',
      '3': 4,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.Field',
      '10': 'correctedSection'
    },
  ],
};

/// Descriptor for `ThrowOutcome`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List throwOutcomeDescriptor = $convert.base64Decode(
    'CgxUaHJvd091dGNvbWUSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSRAoHb3V0Y29tZRgCIA'
    'EoDjIqLmFwcC5oZW5yaXguZGFydG9uLnNlcnZlci5UaHJvd091dGNvbWVUeXBlUgdvdXRjb21l'
    'El0KFmNvcnJlY3RlZF9tdWx0aXBsaWNpdHkYAyABKA4yJi5hcHAuaGVucml4LmRhcnRvbi5zZX'
    'J2ZXIuTXVsdGlwbGljaXR5UhVjb3JyZWN0ZWRNdWx0aXBsaWNpdHkSTAoRY29ycmVjdGVkX3Nl'
    'Y3Rpb24YBCABKA4yHy5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuRmllbGRSEGNvcnJlY3RlZF'
    'NlY3Rpb24=');

@$core.Deprecated('Use submitTurnFeedbackRequestDescriptor instead')
const SubmitTurnFeedbackRequest$json = {
  '1': 'SubmitTurnFeedbackRequest',
  '2': [
    {
      '1': 'outcomes',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.ThrowOutcome',
      '10': 'outcomes'
    },
  ],
};

/// Descriptor for `SubmitTurnFeedbackRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List submitTurnFeedbackRequestDescriptor =
    $convert.base64Decode(
        'ChlTdWJtaXRUdXJuRmVlZGJhY2tSZXF1ZXN0EkIKCG91dGNvbWVzGAEgAygLMiYuYXBwLmhlbn'
        'JpeC5kYXJ0b24uc2VydmVyLlRocm93T3V0Y29tZVIIb3V0Y29tZXM=');

@$core.Deprecated('Use connectRequestDescriptor instead')
const ConnectRequest$json = {
  '1': 'ConnectRequest',
};

/// Descriptor for `ConnectRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List connectRequestDescriptor =
    $convert.base64Decode('Cg5Db25uZWN0UmVxdWVzdA==');

@$core.Deprecated('Use configStatusDescriptor instead')
const ConfigStatus$json = {
  '1': 'ConfigStatus',
  '2': [
    {
      '1': 'status',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.StatusType',
      '10': 'status'
    },
    {'1': 'status_text', '3': 2, '4': 1, '5': 9, '10': 'statusText'},
  ],
};

/// Descriptor for `ConfigStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List configStatusDescriptor = $convert.base64Decode(
    'CgxDb25maWdTdGF0dXMSPAoGc3RhdHVzGAEgASgOMiQuYXBwLmhlbnJpeC5kYXJ0b24uc2Vydm'
    'VyLlN0YXR1c1R5cGVSBnN0YXR1cxIfCgtzdGF0dXNfdGV4dBgCIAEoCVIKc3RhdHVzVGV4dA==');

@$core.Deprecated('Use getBoardConfigMessageDescriptor instead')
const GetBoardConfigMessage$json = {
  '1': 'GetBoardConfigMessage',
};

/// Descriptor for `GetBoardConfigMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getBoardConfigMessageDescriptor =
    $convert.base64Decode('ChVHZXRCb2FyZENvbmZpZ01lc3NhZ2U=');

@$core.Deprecated('Use cameraImageRequestDescriptor instead')
const CameraImageRequest$json = {
  '1': 'CameraImageRequest',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
  ],
};

/// Descriptor for `CameraImageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraImageRequestDescriptor =
    $convert.base64Decode(
        'ChJDYW1lcmFJbWFnZVJlcXVlc3QSFQoGY2FtX2lkGAEgASgJUgVjYW1JZA==');

@$core.Deprecated('Use cameraImageDescriptor instead')
const CameraImage$json = {
  '1': 'CameraImage',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
    {
      '1': 'image',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Picture',
      '10': 'image'
    },
  ],
};

/// Descriptor for `CameraImage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraImageDescriptor = $convert.base64Decode(
    'CgtDYW1lcmFJbWFnZRIVCgZjYW1faWQYASABKAlSBWNhbUlkEjcKBWltYWdlGAIgASgLMiEuYX'
    'BwLmhlbnJpeC5kYXJ0b24uc2VydmVyLlBpY3R1cmVSBWltYWdl');

@$core.Deprecated('Use systemStatusDescriptor instead')
const SystemStatus$json = {
  '1': 'SystemStatus',
  '2': [
    {
      '1': 'state',
      '3': 1,
      '4': 1,
      '5': 14,
      '6': '.app.henrix.treble.server.SystemStatus.State',
      '10': 'state'
    },
    {'1': 'system_fps', '3': 2, '4': 1, '5': 2, '10': 'systemFps'},
    {
      '1': 'camera_statuses',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.CameraStatus',
      '10': 'cameraStatuses'
    },
    {'1': 'message', '3': 4, '4': 1, '5': 9, '10': 'message'},
    {'1': 'timestamp_ms', '3': 5, '4': 1, '5': 3, '10': 'timestampMs'},
  ],
  '4': [SystemStatus_State$json],
};

@$core.Deprecated('Use systemStatusDescriptor instead')
const SystemStatus_State$json = {
  '1': 'State',
  '2': [
    {'1': 'UNINITIALIZED', '2': 0},
    {'1': 'IDLE', '2': 1},
    {'1': 'MOTION_DETECTED', '2': 2},
    {'1': 'PROCESSING_DART', '2': 3},
    {'1': 'CALIBRATING', '2': 4},
    {'1': 'ERROR', '2': 5},
    {'1': 'OVERMOTION_DETECTED', '2': 6},
  ],
};

/// Descriptor for `SystemStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List systemStatusDescriptor = $convert.base64Decode(
    'CgxTeXN0ZW1TdGF0dXMSQgoFc3RhdGUYASABKA4yLC5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZX'
    'IuU3lzdGVtU3RhdHVzLlN0YXRlUgVzdGF0ZRIdCgpzeXN0ZW1fZnBzGAIgASgCUglzeXN0ZW1G'
    'cHMSTwoPY2FtZXJhX3N0YXR1c2VzGAMgAygLMiYuYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLk'
    'NhbWVyYVN0YXR1c1IOY2FtZXJhU3RhdHVzZXMSGAoHbWVzc2FnZRgEIAEoCVIHbWVzc2FnZRIh'
    'Cgx0aW1lc3RhbXBfbXMYBSABKANSC3RpbWVzdGFtcE1zIoMBCgVTdGF0ZRIRCg1VTklOSVRJQU'
    'xJWkVEEAASCAoESURMRRABEhMKD01PVElPTl9ERVRFQ1RFRBACEhMKD1BST0NFU1NJTkdfREFS'
    'VBADEg8KC0NBTElCUkFUSU5HEAQSCQoFRVJST1IQBRIXChNPVkVSTU9USU9OX0RFVEVDVEVEEA'
    'Y=');

@$core.Deprecated('Use cameraStatusDescriptor instead')
const CameraStatus$json = {
  '1': 'CameraStatus',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
    {'1': 'connected', '3': 2, '4': 1, '5': 8, '10': 'connected'},
    {'1': 'fps', '3': 3, '4': 1, '5': 2, '10': 'fps'},
    {'1': 'dropped_frames', '3': 4, '4': 1, '5': 5, '10': 'droppedFrames'},
  ],
};

/// Descriptor for `CameraStatus`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraStatusDescriptor = $convert.base64Decode(
    'CgxDYW1lcmFTdGF0dXMSFQoGY2FtX2lkGAEgASgJUgVjYW1JZBIcCgljb25uZWN0ZWQYAiABKA'
    'hSCWNvbm5lY3RlZBIQCgNmcHMYAyABKAJSA2ZwcxIlCg5kcm9wcGVkX2ZyYW1lcxgEIAEoBVIN'
    'ZHJvcHBlZEZyYW1lcw==');

@$core.Deprecated('Use debugImageInfoDescriptor instead')
const DebugImageInfo$json = {
  '1': 'DebugImageInfo',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
    {'1': 'image_id', '3': 2, '4': 1, '5': 9, '10': 'imageId'},
    {'1': 'image_type', '3': 3, '4': 1, '5': 9, '10': 'imageType'},
    {'1': 'label', '3': 4, '4': 1, '5': 9, '10': 'label'},
    {'1': 'width', '3': 5, '4': 1, '5': 5, '10': 'width'},
    {'1': 'height', '3': 6, '4': 1, '5': 5, '10': 'height'},
  ],
};

/// Descriptor for `DebugImageInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List debugImageInfoDescriptor = $convert.base64Decode(
    'Cg5EZWJ1Z0ltYWdlSW5mbxIVCgZjYW1faWQYASABKAlSBWNhbUlkEhkKCGltYWdlX2lkGAIgAS'
    'gJUgdpbWFnZUlkEh0KCmltYWdlX3R5cGUYAyABKAlSCWltYWdlVHlwZRIUCgVsYWJlbBgEIAEo'
    'CVIFbGFiZWwSFAoFd2lkdGgYBSABKAVSBXdpZHRoEhYKBmhlaWdodBgGIAEoBVIGaGVpZ2h0');

@$core.Deprecated('Use cameraCalibrationDescriptor instead')
const CameraCalibration$json = {
  '1': 'CameraCalibration',
  '2': [
    {'1': 'camera_matrix', '3': 1, '4': 3, '5': 2, '10': 'cameraMatrix'},
    {'1': 'dist_coeffs', '3': 2, '4': 3, '5': 2, '10': 'distCoeffs'},
    {'1': 'rvec', '3': 3, '4': 3, '5': 2, '10': 'rvec'},
    {'1': 'tvec', '3': 4, '4': 3, '5': 2, '10': 'tvec'},
  ],
};

/// Descriptor for `CameraCalibration`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraCalibrationDescriptor = $convert.base64Decode(
    'ChFDYW1lcmFDYWxpYnJhdGlvbhIjCg1jYW1lcmFfbWF0cml4GAEgAygCUgxjYW1lcmFNYXRyaX'
    'gSHwoLZGlzdF9jb2VmZnMYAiADKAJSCmRpc3RDb2VmZnMSEgoEcnZlYxgDIAMoAlIEcnZlYxIS'
    'CgR0dmVjGAQgAygCUgR0dmVj');

@$core.Deprecated('Use cameraAnalysisDataDescriptor instead')
const CameraAnalysisData$json = {
  '1': 'CameraAnalysisData',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
    {'1': 'timestamp_ms', '3': 2, '4': 1, '5': 3, '10': 'timestampMs'},
    {
      '1': 'camera_config',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.CameraConfig',
      '10': 'cameraConfig'
    },
    {
      '1': 'calibration',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.CameraCalibration',
      '10': 'calibration'
    },
    {'1': 'motion_detected', '3': 5, '4': 1, '5': 8, '10': 'motionDetected'},
    {'1': 'changed_pixels', '3': 6, '4': 1, '5': 5, '10': 'changedPixels'},
    {'1': 'percent_change', '3': 7, '4': 1, '5': 2, '10': 'percentChange'},
    {
      '1': 'detected_dart_line',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Line',
      '10': 'detectedDartLine'
    },
    {
      '1': 'candidate_lines',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.NamedLine',
      '10': 'candidateLines'
    },
    {
      '1': 'projected_wires',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.Line',
      '10': 'projectedWires'
    },
    {
      '1': 'images',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.DebugImageInfo',
      '10': 'images'
    },
    {'1': 'confidence', '3': 12, '4': 1, '5': 2, '10': 'confidence'},
    {'1': 'inlier_ratio', '3': 13, '4': 1, '5': 2, '10': 'inlierRatio'},
    {
      '1': 'line_disagreement',
      '3': 14,
      '4': 1,
      '5': 8,
      '10': 'lineDisagreement'
    },
    {
      '1': 'before_frame_path',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'beforeFramePath'
    },
    {
      '1': 'current_frame_path',
      '3': 16,
      '4': 1,
      '5': 9,
      '10': 'currentFramePath'
    },
  ],
};

/// Descriptor for `CameraAnalysisData`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraAnalysisDataDescriptor = $convert.base64Decode(
    'ChJDYW1lcmFBbmFseXNpc0RhdGESFQoGY2FtX2lkGAEgASgJUgVjYW1JZBIhCgx0aW1lc3RhbX'
    'BfbXMYAiABKANSC3RpbWVzdGFtcE1zEksKDWNhbWVyYV9jb25maWcYAyABKAsyJi5hcHAuaGVu'
    'cml4LmRhcnRvbi5zZXJ2ZXIuQ2FtZXJhQ29uZmlnUgxjYW1lcmFDb25maWcSTQoLY2FsaWJyYX'
    'Rpb24YBCABKAsyKy5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuQ2FtZXJhQ2FsaWJyYXRpb25S'
    'C2NhbGlicmF0aW9uEicKD21vdGlvbl9kZXRlY3RlZBgFIAEoCFIObW90aW9uRGV0ZWN0ZWQSJQ'
    'oOY2hhbmdlZF9waXhlbHMYBiABKAVSDWNoYW5nZWRQaXhlbHMSJQoOcGVyY2VudF9jaGFuZ2UY'
    'ByABKAJSDXBlcmNlbnRDaGFuZ2USTAoSZGV0ZWN0ZWRfZGFydF9saW5lGAggASgLMh4uYXBwLm'
    'hlbnJpeC5kYXJ0b24uc2VydmVyLkxpbmVSEGRldGVjdGVkRGFydExpbmUSTAoPY2FuZGlkYXRl'
    'X2xpbmVzGAkgAygLMiMuYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLk5hbWVkTGluZVIOY2FuZG'
    'lkYXRlTGluZXMSRwoPcHJvamVjdGVkX3dpcmVzGAogAygLMh4uYXBwLmhlbnJpeC5kYXJ0b24u'
    'c2VydmVyLkxpbmVSDnByb2plY3RlZFdpcmVzEkAKBmltYWdlcxgLIAMoCzIoLmFwcC5oZW5yaX'
    'guZGFydG9uLnNlcnZlci5EZWJ1Z0ltYWdlSW5mb1IGaW1hZ2VzEh4KCmNvbmZpZGVuY2UYDCAB'
    'KAJSCmNvbmZpZGVuY2USIQoMaW5saWVyX3JhdGlvGA0gASgCUgtpbmxpZXJSYXRpbxIrChFsaW'
    '5lX2Rpc2FncmVlbWVudBgOIAEoCFIQbGluZURpc2FncmVlbWVudBIqChFiZWZvcmVfZnJhbWVf'
    'cGF0aBgPIAEoCVIPYmVmb3JlRnJhbWVQYXRoEiwKEmN1cnJlbnRfZnJhbWVfcGF0aBgQIAEoCV'
    'IQY3VycmVudEZyYW1lUGF0aA==');

@$core.Deprecated('Use cvDebugEventDescriptor instead')
const CvDebugEvent$json = {
  '1': 'CvDebugEvent',
  '2': [
    {'1': 'event_id', '3': 1, '4': 1, '5': 9, '10': 'eventId'},
    {'1': 'timestamp_ms', '3': 2, '4': 1, '5': 3, '10': 'timestampMs'},
    {'1': 'stage_name', '3': 3, '4': 1, '5': 9, '10': 'stageName'},
    {
      '1': 'board_2d_point',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'board2dPoint'
    },
    {'1': 'confidence', '3': 5, '4': 1, '5': 2, '10': 'confidence'},
    {'1': 'has_disagreement', '3': 6, '4': 1, '5': 8, '10': 'hasDisagreement'},
    {
      '1': 'dart_score',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.app.henrix.treble.server.SingleDartScore',
      '10': 'dartScore'
    },
    {
      '1': 'camera_analyses',
      '3': 8,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.CameraAnalysisData',
      '10': 'cameraAnalyses'
    },
  ],
};

/// Descriptor for `CvDebugEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cvDebugEventDescriptor = $convert.base64Decode(
    'CgxDdkRlYnVnRXZlbnQSGQoIZXZlbnRfaWQYASABKAlSB2V2ZW50SWQSIQoMdGltZXN0YW1wX2'
    '1zGAIgASgDUgt0aW1lc3RhbXBNcxIdCgpzdGFnZV9uYW1lGAMgASgJUglzdGFnZU5hbWUSSgoO'
    'Ym9hcmRfMmRfcG9pbnQYBCABKAsyJC5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuQ29vcmRpbm'
    'F0ZVIMYm9hcmQyZFBvaW50Eh4KCmNvbmZpZGVuY2UYBSABKAJSCmNvbmZpZGVuY2USKQoQaGFz'
    'X2Rpc2FncmVlbWVudBgGIAEoCFIPaGFzRGlzYWdyZWVtZW50EkgKCmRhcnRfc2NvcmUYByABKA'
    'syKS5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuU2luZ2xlRGFydFNjb3JlUglkYXJ0U2NvcmUS'
    'VQoPY2FtZXJhX2FuYWx5c2VzGAggAygLMiwuYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLkNhbW'
    'VyYUFuYWx5c2lzRGF0YVIOY2FtZXJhQW5hbHlzZXM=');

@$core.Deprecated('Use debugImageRequestDescriptor instead')
const DebugImageRequest$json = {
  '1': 'DebugImageRequest',
  '2': [
    {'1': 'image_id', '3': 1, '4': 1, '5': 9, '10': 'imageId'},
  ],
};

/// Descriptor for `DebugImageRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List debugImageRequestDescriptor = $convert.base64Decode(
    'ChFEZWJ1Z0ltYWdlUmVxdWVzdBIZCghpbWFnZV9pZBgBIAEoCVIHaW1hZ2VJZA==');

@$core.Deprecated('Use streamCvDebugRequestDescriptor instead')
const StreamCvDebugRequest$json = {
  '1': 'StreamCvDebugRequest',
  '2': [
    {
      '1': 'include_motion_events',
      '3': 1,
      '4': 1,
      '5': 8,
      '10': 'includeMotionEvents'
    },
    {
      '1': 'include_triangulation',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'includeTriangulation'
    },
  ],
};

/// Descriptor for `StreamCvDebugRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List streamCvDebugRequestDescriptor = $convert.base64Decode(
    'ChRTdHJlYW1DdkRlYnVnUmVxdWVzdBIyChVpbmNsdWRlX21vdGlvbl9ldmVudHMYASABKAhSE2'
    'luY2x1ZGVNb3Rpb25FdmVudHMSMwoVaW5jbHVkZV90cmlhbmd1bGF0aW9uGAIgASgIUhRpbmNs'
    'dWRlVHJpYW5ndWxhdGlvbg==');

@$core.Deprecated('Use listCamerasRequestDescriptor instead')
const ListCamerasRequest$json = {
  '1': 'ListCamerasRequest',
};

/// Descriptor for `ListCamerasRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listCamerasRequestDescriptor =
    $convert.base64Decode('ChJMaXN0Q2FtZXJhc1JlcXVlc3Q=');

@$core.Deprecated('Use cameraInfoDescriptor instead')
const CameraInfo$json = {
  '1': 'CameraInfo',
  '2': [
    {'1': 'cam_id', '3': 1, '4': 1, '5': 9, '10': 'camId'},
    {'1': 'dev_path', '3': 2, '4': 1, '5': 9, '10': 'devPath'},
    {'1': 'connected', '3': 3, '4': 1, '5': 8, '10': 'connected'},
    {'1': 'configured', '3': 4, '4': 1, '5': 8, '10': 'configured'},
  ],
};

/// Descriptor for `CameraInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cameraInfoDescriptor = $convert.base64Decode(
    'CgpDYW1lcmFJbmZvEhUKBmNhbV9pZBgBIAEoCVIFY2FtSWQSGQoIZGV2X3BhdGgYAiABKAlSB2'
    'RldlBhdGgSHAoJY29ubmVjdGVkGAMgASgIUgljb25uZWN0ZWQSHgoKY29uZmlndXJlZBgEIAEo'
    'CFIKY29uZmlndXJlZA==');

@$core.Deprecated('Use listCamerasResponseDescriptor instead')
const ListCamerasResponse$json = {
  '1': 'ListCamerasResponse',
  '2': [
    {
      '1': 'cameras',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.CameraInfo',
      '10': 'cameras'
    },
  ],
};

/// Descriptor for `ListCamerasResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listCamerasResponseDescriptor = $convert.base64Decode(
    'ChNMaXN0Q2FtZXJhc1Jlc3BvbnNlEj4KB2NhbWVyYXMYASADKAsyJC5hcHAuaGVucml4LmRhcn'
    'Rvbi5zZXJ2ZXIuQ2FtZXJhSW5mb1IHY2FtZXJhcw==');

@$core.Deprecated('Use calibrationWireframeDescriptor instead')
const CalibrationWireframe$json = {
  '1': 'CalibrationWireframe',
  '2': [
    {'1': 'valid', '3': 1, '4': 1, '5': 8, '10': 'valid'},
    {
      '1': 'radial_lines',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.Line',
      '10': 'radialLines'
    },
    {
      '1': 'outer_ring',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'outerRing'
    },
    {
      '1': 'treble_outer_ring',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'trebleOuterRing'
    },
    {
      '1': 'treble_inner_ring',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.app.henrix.treble.server.Coordinate',
      '10': 'trebleInnerRing'
    },
    {'1': 'error_message', '3': 6, '4': 1, '5': 9, '10': 'errorMessage'},
  ],
};

/// Descriptor for `CalibrationWireframe`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List calibrationWireframeDescriptor = $convert.base64Decode(
    'ChRDYWxpYnJhdGlvbldpcmVmcmFtZRIUCgV2YWxpZBgBIAEoCFIFdmFsaWQSQQoMcmFkaWFsX2'
    'xpbmVzGAIgAygLMh4uYXBwLmhlbnJpeC5kYXJ0b24uc2VydmVyLkxpbmVSC3JhZGlhbExpbmVz'
    'EkMKCm91dGVyX3JpbmcYAyADKAsyJC5hcHAuaGVucml4LmRhcnRvbi5zZXJ2ZXIuQ29vcmRpbm'
    'F0ZVIJb3V0ZXJSaW5nElAKEXRyZWJsZV9vdXRlcl9yaW5nGAQgAygLMiQuYXBwLmhlbnJpeC5k'
    'YXJ0b24uc2VydmVyLkNvb3JkaW5hdGVSD3RyZWJsZU91dGVyUmluZxJQChF0cmVibGVfaW5uZX'
    'JfcmluZxgFIAMoCzIkLmFwcC5oZW5yaXguZGFydG9uLnNlcnZlci5Db29yZGluYXRlUg90cmVi'
    'bGVJbm5lclJpbmcSIwoNZXJyb3JfbWVzc2FnZRgGIAEoCVIMZXJyb3JNZXNzYWdl');
