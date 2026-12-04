// This is a generated file - do not edit.
//
// Generated from service.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class Multiplicity extends $pb.ProtobufEnum {
  static const Multiplicity MISS =
      Multiplicity._(0, _omitEnumNames ? '' : 'MISS');
  static const Multiplicity SINGLE =
      Multiplicity._(1, _omitEnumNames ? '' : 'SINGLE');
  static const Multiplicity DOUBLE =
      Multiplicity._(2, _omitEnumNames ? '' : 'DOUBLE');
  static const Multiplicity TREBLE =
      Multiplicity._(3, _omitEnumNames ? '' : 'TREBLE');

  static const $core.List<Multiplicity> values = <Multiplicity>[
    MISS,
    SINGLE,
    DOUBLE,
    TREBLE,
  ];

  static final $core.List<Multiplicity?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 3);
  static Multiplicity? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Multiplicity._(super.value, super.name);
}

class Field extends $pb.ProtobufEnum {
  static const Field MISSFIELD = Field._(0, _omitEnumNames ? '' : 'MISSFIELD');
  static const Field ONE = Field._(1, _omitEnumNames ? '' : 'ONE');
  static const Field TWO = Field._(2, _omitEnumNames ? '' : 'TWO');
  static const Field THREE = Field._(3, _omitEnumNames ? '' : 'THREE');
  static const Field FOUR = Field._(4, _omitEnumNames ? '' : 'FOUR');
  static const Field FIVE = Field._(5, _omitEnumNames ? '' : 'FIVE');
  static const Field SIX = Field._(6, _omitEnumNames ? '' : 'SIX');
  static const Field SEVEN = Field._(7, _omitEnumNames ? '' : 'SEVEN');
  static const Field EIGHT = Field._(8, _omitEnumNames ? '' : 'EIGHT');
  static const Field NINE = Field._(9, _omitEnumNames ? '' : 'NINE');
  static const Field TEN = Field._(10, _omitEnumNames ? '' : 'TEN');
  static const Field ELEVEN = Field._(11, _omitEnumNames ? '' : 'ELEVEN');
  static const Field TWELVE = Field._(12, _omitEnumNames ? '' : 'TWELVE');
  static const Field THIRTEEN = Field._(13, _omitEnumNames ? '' : 'THIRTEEN');
  static const Field FOURTEEN = Field._(14, _omitEnumNames ? '' : 'FOURTEEN');
  static const Field FIFTEEN = Field._(15, _omitEnumNames ? '' : 'FIFTEEN');
  static const Field SIXTEEN = Field._(16, _omitEnumNames ? '' : 'SIXTEEN');
  static const Field SEVENTEEN = Field._(17, _omitEnumNames ? '' : 'SEVENTEEN');
  static const Field EIGHTEEN = Field._(18, _omitEnumNames ? '' : 'EIGHTEEN');
  static const Field NINETEEN = Field._(19, _omitEnumNames ? '' : 'NINETEEN');
  static const Field TWENTY = Field._(20, _omitEnumNames ? '' : 'TWENTY');
  static const Field SINGLEBULL =
      Field._(25, _omitEnumNames ? '' : 'SINGLEBULL');

  static const $core.List<Field> values = <Field>[
    MISSFIELD,
    ONE,
    TWO,
    THREE,
    FOUR,
    FIVE,
    SIX,
    SEVEN,
    EIGHT,
    NINE,
    TEN,
    ELEVEN,
    TWELVE,
    THIRTEEN,
    FOURTEEN,
    FIFTEEN,
    SIXTEEN,
    SEVENTEEN,
    EIGHTEEN,
    NINETEEN,
    TWENTY,
    SINGLEBULL,
  ];

  static final $core.List<Field?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 25);
  static Field? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const Field._(super.value, super.name);
}

class ThrowOutcomeType extends $pb.ProtobufEnum {
  static const ThrowOutcomeType CONFIRMED =
      ThrowOutcomeType._(0, _omitEnumNames ? '' : 'CONFIRMED');
  static const ThrowOutcomeType CORRECTED =
      ThrowOutcomeType._(1, _omitEnumNames ? '' : 'CORRECTED');
  static const ThrowOutcomeType FALSE_POSITIVE =
      ThrowOutcomeType._(2, _omitEnumNames ? '' : 'FALSE_POSITIVE');

  static const $core.List<ThrowOutcomeType> values = <ThrowOutcomeType>[
    CONFIRMED,
    CORRECTED,
    FALSE_POSITIVE,
  ];

  static final $core.List<ThrowOutcomeType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static ThrowOutcomeType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const ThrowOutcomeType._(super.value, super.name);
}

class StatusType extends $pb.ProtobufEnum {
  static const StatusType FAIL = StatusType._(0, _omitEnumNames ? '' : 'FAIL');
  static const StatusType SUCCESS =
      StatusType._(1, _omitEnumNames ? '' : 'SUCCESS');

  static const $core.List<StatusType> values = <StatusType>[
    FAIL,
    SUCCESS,
  ];

  static final $core.List<StatusType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static StatusType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const StatusType._(super.value, super.name);
}

class DatasetFilter extends $pb.ProtobufEnum {
  static const DatasetFilter UNVERIFIED_MISMATCHES =
      DatasetFilter._(0, _omitEnumNames ? '' : 'UNVERIFIED_MISMATCHES');
  static const DatasetFilter ALL_MISMATCHES =
      DatasetFilter._(1, _omitEnumNames ? '' : 'ALL_MISMATCHES');
  static const DatasetFilter ALL_SAMPLES =
      DatasetFilter._(2, _omitEnumNames ? '' : 'ALL_SAMPLES');

  static const $core.List<DatasetFilter> values = <DatasetFilter>[
    UNVERIFIED_MISMATCHES,
    ALL_MISMATCHES,
    ALL_SAMPLES,
  ];

  static final $core.List<DatasetFilter?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static DatasetFilter? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DatasetFilter._(super.value, super.name);
}

class DatasetFrameType extends $pb.ProtobufEnum {
  static const DatasetFrameType DATASET_FRAME_CURRENT =
      DatasetFrameType._(0, _omitEnumNames ? '' : 'DATASET_FRAME_CURRENT');
  static const DatasetFrameType DATASET_FRAME_BEFORE =
      DatasetFrameType._(1, _omitEnumNames ? '' : 'DATASET_FRAME_BEFORE');

  static const $core.List<DatasetFrameType> values = <DatasetFrameType>[
    DATASET_FRAME_CURRENT,
    DATASET_FRAME_BEFORE,
  ];

  static final $core.List<DatasetFrameType?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static DatasetFrameType? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const DatasetFrameType._(super.value, super.name);
}

class SystemStatus_State extends $pb.ProtobufEnum {
  static const SystemStatus_State UNINITIALIZED =
      SystemStatus_State._(0, _omitEnumNames ? '' : 'UNINITIALIZED');
  static const SystemStatus_State IDLE =
      SystemStatus_State._(1, _omitEnumNames ? '' : 'IDLE');
  static const SystemStatus_State MOTION_DETECTED =
      SystemStatus_State._(2, _omitEnumNames ? '' : 'MOTION_DETECTED');
  static const SystemStatus_State PROCESSING_DART =
      SystemStatus_State._(3, _omitEnumNames ? '' : 'PROCESSING_DART');
  static const SystemStatus_State CALIBRATING =
      SystemStatus_State._(4, _omitEnumNames ? '' : 'CALIBRATING');
  static const SystemStatus_State ERROR =
      SystemStatus_State._(5, _omitEnumNames ? '' : 'ERROR');
  static const SystemStatus_State OVERMOTION_DETECTED =
      SystemStatus_State._(6, _omitEnumNames ? '' : 'OVERMOTION_DETECTED');
  static const SystemStatus_State TRIANGULATION_FAILED =
      SystemStatus_State._(7, _omitEnumNames ? '' : 'TRIANGULATION_FAILED');

  static const $core.List<SystemStatus_State> values = <SystemStatus_State>[
    UNINITIALIZED,
    IDLE,
    MOTION_DETECTED,
    PROCESSING_DART,
    CALIBRATING,
    ERROR,
    OVERMOTION_DETECTED,
    TRIANGULATION_FAILED,
  ];

  static final $core.List<SystemStatus_State?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 7);
  static SystemStatus_State? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const SystemStatus_State._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
