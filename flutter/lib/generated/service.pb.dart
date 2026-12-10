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

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'service.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'service.pbenum.dart';

class Coordinate extends $pb.GeneratedMessage {
  factory Coordinate({
    $core.double? x,
    $core.double? y,
  }) {
    final result = Coordinate._();
    if (x != null) result.x = x;
    if (y != null) result.y = y;
    return result;
  }

  Coordinate._();

  factory Coordinate.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Coordinate()..mergeFromBuffer(data, registry);
  factory Coordinate.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Coordinate()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Coordinate',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: Coordinate.$_createMessage)
    ..aD(1, _omitFieldNames ? '' : 'x')
    ..aD(2, _omitFieldNames ? '' : 'y')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Coordinate clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Coordinate copyWith(void Function(Coordinate) updates) =>
      super.copyWith((message) => updates(message as Coordinate)) as Coordinate;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Coordinate() / Coordinate.new instead')
  static Coordinate create() => Coordinate._();
  static $pb.GeneratedMessage $_createMessage() => Coordinate._();
  @$core.override
  Coordinate createEmptyInstance() => Coordinate._();
  @$core.pragma('dart2js:noInline')
  static Coordinate getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Coordinate>(Coordinate.$_createMessage);
  static Coordinate? _defaultInstance;

  @$pb.TagNumber(1)
  $core.double get x => $_getN(0);
  @$pb.TagNumber(1)
  set x($core.double value) => $_setDouble(0, value);
  @$pb.TagNumber(1)
  $core.bool hasX() => $_has(0);
  @$pb.TagNumber(1)
  void clearX() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get y => $_getN(1);
  @$pb.TagNumber(2)
  set y($core.double value) => $_setDouble(1, value);
  @$pb.TagNumber(2)
  $core.bool hasY() => $_has(1);
  @$pb.TagNumber(2)
  void clearY() => $_clearField(2);
}

class Picture extends $pb.GeneratedMessage {
  factory Picture({
    $core.List<$core.int>? data,
    $core.String? encoding,
  }) {
    final result = Picture._();
    if (data != null) result.data = data;
    if (encoding != null) result.encoding = encoding;
    return result;
  }

  Picture._();

  factory Picture.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Picture()..mergeFromBuffer(data, registry);
  factory Picture.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Picture()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Picture',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: Picture.$_createMessage)
    ..a<$core.List<$core.int>>(
        1, _omitFieldNames ? '' : 'data', $pb.PbFieldType.OY)
    ..aOS(2, _omitFieldNames ? '' : 'encoding')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Picture clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Picture copyWith(void Function(Picture) updates) =>
      super.copyWith((message) => updates(message as Picture)) as Picture;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Picture() / Picture.new instead')
  static Picture create() => Picture._();
  static $pb.GeneratedMessage $_createMessage() => Picture._();
  @$core.override
  Picture createEmptyInstance() => Picture._();
  @$core.pragma('dart2js:noInline')
  static Picture getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Picture>(Picture.$_createMessage);
  static Picture? _defaultInstance;

  @$pb.TagNumber(1)
  $core.List<$core.int> get data => $_getN(0);
  @$pb.TagNumber(1)
  set data($core.List<$core.int> value) => $_setBytes(0, value);
  @$pb.TagNumber(1)
  $core.bool hasData() => $_has(0);
  @$pb.TagNumber(1)
  void clearData() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get encoding => $_getSZ(1);
  @$pb.TagNumber(2)
  set encoding($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEncoding() => $_has(1);
  @$pb.TagNumber(2)
  void clearEncoding() => $_clearField(2);
}

class Line extends $pb.GeneratedMessage {
  factory Line({
    Coordinate? a,
    Coordinate? b,
  }) {
    final result = Line._();
    if (a != null) result.a = a;
    if (b != null) result.b = b;
    return result;
  }

  Line._();

  factory Line.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Line()..mergeFromBuffer(data, registry);
  factory Line.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Line()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Line',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: Line.$_createMessage)
    ..aOM<Coordinate>(1, _omitFieldNames ? '' : 'a',
        subBuilder: Coordinate.$_createMessage)
    ..aOM<Coordinate>(2, _omitFieldNames ? '' : 'b',
        subBuilder: Coordinate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Line clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Line copyWith(void Function(Line) updates) =>
      super.copyWith((message) => updates(message as Line)) as Line;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Line() / Line.new instead')
  static Line create() => Line._();
  static $pb.GeneratedMessage $_createMessage() => Line._();
  @$core.override
  Line createEmptyInstance() => Line._();
  @$core.pragma('dart2js:noInline')
  static Line getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Line>(Line.$_createMessage);
  static Line? _defaultInstance;

  @$pb.TagNumber(1)
  Coordinate get a => $_getN(0);
  @$pb.TagNumber(1)
  set a(Coordinate value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasA() => $_has(0);
  @$pb.TagNumber(1)
  void clearA() => $_clearField(1);
  @$pb.TagNumber(1)
  Coordinate ensureA() => $_ensure(0);

  @$pb.TagNumber(2)
  Coordinate get b => $_getN(1);
  @$pb.TagNumber(2)
  set b(Coordinate value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasB() => $_has(1);
  @$pb.TagNumber(2)
  void clearB() => $_clearField(2);
  @$pb.TagNumber(2)
  Coordinate ensureB() => $_ensure(1);
}

class NamedLine extends $pb.GeneratedMessage {
  factory NamedLine({
    $core.String? strategyName,
    Line? line,
    $core.double? confidence,
    Coordinate? tipPoint,
    $core.bool? failed,
    $core.String? failReason,
  }) {
    final result = NamedLine._();
    if (strategyName != null) result.strategyName = strategyName;
    if (line != null) result.line = line;
    if (confidence != null) result.confidence = confidence;
    if (tipPoint != null) result.tipPoint = tipPoint;
    if (failed != null) result.failed = failed;
    if (failReason != null) result.failReason = failReason;
    return result;
  }

  NamedLine._();

  factory NamedLine.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NamedLine()..mergeFromBuffer(data, registry);
  factory NamedLine.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      NamedLine()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'NamedLine',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: NamedLine.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'strategyName')
    ..aOM<Line>(2, _omitFieldNames ? '' : 'line',
        subBuilder: Line.$_createMessage)
    ..aD(3, _omitFieldNames ? '' : 'confidence', fieldType: $pb.PbFieldType.OF)
    ..aOM<Coordinate>(4, _omitFieldNames ? '' : 'tipPoint',
        subBuilder: Coordinate.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'failed')
    ..aOS(6, _omitFieldNames ? '' : 'failReason')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NamedLine clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  NamedLine copyWith(void Function(NamedLine) updates) =>
      super.copyWith((message) => updates(message as NamedLine)) as NamedLine;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use NamedLine() / NamedLine.new instead')
  static NamedLine create() => NamedLine._();
  static $pb.GeneratedMessage $_createMessage() => NamedLine._();
  @$core.override
  NamedLine createEmptyInstance() => NamedLine._();
  @$core.pragma('dart2js:noInline')
  static NamedLine getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<NamedLine>(NamedLine.$_createMessage);
  static NamedLine? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get strategyName => $_getSZ(0);
  @$pb.TagNumber(1)
  set strategyName($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStrategyName() => $_has(0);
  @$pb.TagNumber(1)
  void clearStrategyName() => $_clearField(1);

  @$pb.TagNumber(2)
  Line get line => $_getN(1);
  @$pb.TagNumber(2)
  set line(Line value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasLine() => $_has(1);
  @$pb.TagNumber(2)
  void clearLine() => $_clearField(2);
  @$pb.TagNumber(2)
  Line ensureLine() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.double get confidence => $_getN(2);
  @$pb.TagNumber(3)
  set confidence($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConfidence() => $_has(2);
  @$pb.TagNumber(3)
  void clearConfidence() => $_clearField(3);

  @$pb.TagNumber(4)
  Coordinate get tipPoint => $_getN(3);
  @$pb.TagNumber(4)
  set tipPoint(Coordinate value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasTipPoint() => $_has(3);
  @$pb.TagNumber(4)
  void clearTipPoint() => $_clearField(4);
  @$pb.TagNumber(4)
  Coordinate ensureTipPoint() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.bool get failed => $_getBF(4);
  @$pb.TagNumber(5)
  set failed($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasFailed() => $_has(4);
  @$pb.TagNumber(5)
  void clearFailed() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get failReason => $_getSZ(5);
  @$pb.TagNumber(6)
  set failReason($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasFailReason() => $_has(5);
  @$pb.TagNumber(6)
  void clearFailReason() => $_clearField(6);
}

class Corner extends $pb.GeneratedMessage {
  factory Corner({
    $core.String? name,
    Coordinate? imageCoord,
  }) {
    final result = Corner._();
    if (name != null) result.name = name;
    if (imageCoord != null) result.imageCoord = imageCoord;
    return result;
  }

  Corner._();

  factory Corner.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Corner()..mergeFromBuffer(data, registry);
  factory Corner.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      Corner()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Corner',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: Corner.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..aOM<Coordinate>(2, _omitFieldNames ? '' : 'imageCoord',
        subBuilder: Coordinate.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Corner clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Corner copyWith(void Function(Corner) updates) =>
      super.copyWith((message) => updates(message as Corner)) as Corner;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use Corner() / Corner.new instead')
  static Corner create() => Corner._();
  static $pb.GeneratedMessage $_createMessage() => Corner._();
  @$core.override
  Corner createEmptyInstance() => Corner._();
  @$core.pragma('dart2js:noInline')
  static Corner getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<Corner>(Corner.$_createMessage);
  static Corner? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);

  @$pb.TagNumber(2)
  Coordinate get imageCoord => $_getN(1);
  @$pb.TagNumber(2)
  set imageCoord(Coordinate value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasImageCoord() => $_has(1);
  @$pb.TagNumber(2)
  void clearImageCoord() => $_clearField(2);
  @$pb.TagNumber(2)
  Coordinate ensureImageCoord() => $_ensure(1);
}

class CameraConfig extends $pb.GeneratedMessage {
  factory CameraConfig({
    $core.String? camId,
    $core.Iterable<Corner>? corners,
  }) {
    final result = CameraConfig._();
    if (camId != null) result.camId = camId;
    if (corners != null) result.corners.addAll(corners);
    return result;
  }

  CameraConfig._();

  factory CameraConfig.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraConfig()..mergeFromBuffer(data, registry);
  factory CameraConfig.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraConfig()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraConfig',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraConfig.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..pPM<Corner>(2, _omitFieldNames ? '' : 'corners',
        subBuilder: Corner.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraConfig clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraConfig copyWith(void Function(CameraConfig) updates) =>
      super.copyWith((message) => updates(message as CameraConfig))
          as CameraConfig;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraConfig() / CameraConfig.new instead')
  static CameraConfig create() => CameraConfig._();
  static $pb.GeneratedMessage $_createMessage() => CameraConfig._();
  @$core.override
  CameraConfig createEmptyInstance() => CameraConfig._();
  @$core.pragma('dart2js:noInline')
  static CameraConfig getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CameraConfig>(
          CameraConfig.$_createMessage);
  static CameraConfig? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Corner> get corners => $_getList(1);
}

class BoardConfig extends $pb.GeneratedMessage {
  factory BoardConfig({
    $core.Iterable<CameraConfig>? cameraConfigs,
  }) {
    final result = BoardConfig._();
    if (cameraConfigs != null) result.cameraConfigs.addAll(cameraConfigs);
    return result;
  }

  BoardConfig._();

  factory BoardConfig.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BoardConfig()..mergeFromBuffer(data, registry);
  factory BoardConfig.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      BoardConfig()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'BoardConfig',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: BoardConfig.$_createMessage)
    ..pPM<CameraConfig>(1, _omitFieldNames ? '' : 'cameraConfigs',
        subBuilder: CameraConfig.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BoardConfig clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  BoardConfig copyWith(void Function(BoardConfig) updates) =>
      super.copyWith((message) => updates(message as BoardConfig))
          as BoardConfig;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use BoardConfig() / BoardConfig.new instead')
  static BoardConfig create() => BoardConfig._();
  static $pb.GeneratedMessage $_createMessage() => BoardConfig._();
  @$core.override
  BoardConfig createEmptyInstance() => BoardConfig._();
  @$core.pragma('dart2js:noInline')
  static BoardConfig getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<BoardConfig>(
          BoardConfig.$_createMessage);
  static BoardConfig? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<CameraConfig> get cameraConfigs => $_getList(0);
}

class SingleDartScore extends $pb.GeneratedMessage {
  factory SingleDartScore({
    Multiplicity? multiplicity,
    Field? section,
    Coordinate? coords,
    $core.List<$core.int>? hitZoomJpeg,
    $core.String? eventId,
  }) {
    final result = SingleDartScore._();
    if (multiplicity != null) result.multiplicity = multiplicity;
    if (section != null) result.section = section;
    if (coords != null) result.coords = coords;
    if (hitZoomJpeg != null) result.hitZoomJpeg = hitZoomJpeg;
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  SingleDartScore._();

  factory SingleDartScore.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SingleDartScore()..mergeFromBuffer(data, registry);
  factory SingleDartScore.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SingleDartScore()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SingleDartScore',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: SingleDartScore.$_createMessage)
    ..aE<Multiplicity>(1, _omitFieldNames ? '' : 'multiplicity',
        enumValues: Multiplicity.values)
    ..aE<Field>(2, _omitFieldNames ? '' : 'section', enumValues: Field.values)
    ..aOM<Coordinate>(3, _omitFieldNames ? '' : 'coords',
        subBuilder: Coordinate.$_createMessage)
    ..a<$core.List<$core.int>>(
        4, _omitFieldNames ? '' : 'hitZoomJpeg', $pb.PbFieldType.OY)
    ..aOS(5, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SingleDartScore clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SingleDartScore copyWith(void Function(SingleDartScore) updates) =>
      super.copyWith((message) => updates(message as SingleDartScore))
          as SingleDartScore;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SingleDartScore() / SingleDartScore.new instead')
  static SingleDartScore create() => SingleDartScore._();
  static $pb.GeneratedMessage $_createMessage() => SingleDartScore._();
  @$core.override
  SingleDartScore createEmptyInstance() => SingleDartScore._();
  @$core.pragma('dart2js:noInline')
  static SingleDartScore getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SingleDartScore>(
          SingleDartScore.$_createMessage);
  static SingleDartScore? _defaultInstance;

  @$pb.TagNumber(1)
  Multiplicity get multiplicity => $_getN(0);
  @$pb.TagNumber(1)
  set multiplicity(Multiplicity value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMultiplicity() => $_has(0);
  @$pb.TagNumber(1)
  void clearMultiplicity() => $_clearField(1);

  @$pb.TagNumber(2)
  Field get section => $_getN(1);
  @$pb.TagNumber(2)
  set section(Field value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasSection() => $_has(1);
  @$pb.TagNumber(2)
  void clearSection() => $_clearField(2);

  @$pb.TagNumber(3)
  Coordinate get coords => $_getN(2);
  @$pb.TagNumber(3)
  set coords(Coordinate value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCoords() => $_has(2);
  @$pb.TagNumber(3)
  void clearCoords() => $_clearField(3);
  @$pb.TagNumber(3)
  Coordinate ensureCoords() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.List<$core.int> get hitZoomJpeg => $_getN(3);
  @$pb.TagNumber(4)
  set hitZoomJpeg($core.List<$core.int> value) => $_setBytes(3, value);
  @$pb.TagNumber(4)
  $core.bool hasHitZoomJpeg() => $_has(3);
  @$pb.TagNumber(4)
  void clearHitZoomJpeg() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get eventId => $_getSZ(4);
  @$pb.TagNumber(5)
  set eventId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasEventId() => $_has(4);
  @$pb.TagNumber(5)
  void clearEventId() => $_clearField(5);
}

class ThrowOutcome extends $pb.GeneratedMessage {
  factory ThrowOutcome({
    $core.String? eventId,
    ThrowOutcomeType? outcome,
    Multiplicity? correctedMultiplicity,
    Field? correctedSection,
  }) {
    final result = ThrowOutcome._();
    if (eventId != null) result.eventId = eventId;
    if (outcome != null) result.outcome = outcome;
    if (correctedMultiplicity != null)
      result.correctedMultiplicity = correctedMultiplicity;
    if (correctedSection != null) result.correctedSection = correctedSection;
    return result;
  }

  ThrowOutcome._();

  factory ThrowOutcome.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThrowOutcome()..mergeFromBuffer(data, registry);
  factory ThrowOutcome.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ThrowOutcome()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ThrowOutcome',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ThrowOutcome.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aE<ThrowOutcomeType>(2, _omitFieldNames ? '' : 'outcome',
        enumValues: ThrowOutcomeType.values)
    ..aE<Multiplicity>(3, _omitFieldNames ? '' : 'correctedMultiplicity',
        enumValues: Multiplicity.values)
    ..aE<Field>(4, _omitFieldNames ? '' : 'correctedSection',
        enumValues: Field.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThrowOutcome clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ThrowOutcome copyWith(void Function(ThrowOutcome) updates) =>
      super.copyWith((message) => updates(message as ThrowOutcome))
          as ThrowOutcome;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ThrowOutcome() / ThrowOutcome.new instead')
  static ThrowOutcome create() => ThrowOutcome._();
  static $pb.GeneratedMessage $_createMessage() => ThrowOutcome._();
  @$core.override
  ThrowOutcome createEmptyInstance() => ThrowOutcome._();
  @$core.pragma('dart2js:noInline')
  static ThrowOutcome getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ThrowOutcome>(
          ThrowOutcome.$_createMessage);
  static ThrowOutcome? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  ThrowOutcomeType get outcome => $_getN(1);
  @$pb.TagNumber(2)
  set outcome(ThrowOutcomeType value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasOutcome() => $_has(1);
  @$pb.TagNumber(2)
  void clearOutcome() => $_clearField(2);

  @$pb.TagNumber(3)
  Multiplicity get correctedMultiplicity => $_getN(2);
  @$pb.TagNumber(3)
  set correctedMultiplicity(Multiplicity value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCorrectedMultiplicity() => $_has(2);
  @$pb.TagNumber(3)
  void clearCorrectedMultiplicity() => $_clearField(3);

  @$pb.TagNumber(4)
  Field get correctedSection => $_getN(3);
  @$pb.TagNumber(4)
  set correctedSection(Field value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCorrectedSection() => $_has(3);
  @$pb.TagNumber(4)
  void clearCorrectedSection() => $_clearField(4);
}

class SubmitTurnFeedbackRequest extends $pb.GeneratedMessage {
  factory SubmitTurnFeedbackRequest({
    $core.Iterable<ThrowOutcome>? outcomes,
  }) {
    final result = SubmitTurnFeedbackRequest._();
    if (outcomes != null) result.outcomes.addAll(outcomes);
    return result;
  }

  SubmitTurnFeedbackRequest._();

  factory SubmitTurnFeedbackRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitTurnFeedbackRequest()..mergeFromBuffer(data, registry);
  factory SubmitTurnFeedbackRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SubmitTurnFeedbackRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubmitTurnFeedbackRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: SubmitTurnFeedbackRequest.$_createMessage)
    ..pPM<ThrowOutcome>(1, _omitFieldNames ? '' : 'outcomes',
        subBuilder: ThrowOutcome.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitTurnFeedbackRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubmitTurnFeedbackRequest copyWith(
          void Function(SubmitTurnFeedbackRequest) updates) =>
      super.copyWith((message) => updates(message as SubmitTurnFeedbackRequest))
          as SubmitTurnFeedbackRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use SubmitTurnFeedbackRequest() / SubmitTurnFeedbackRequest.new instead')
  static SubmitTurnFeedbackRequest create() => SubmitTurnFeedbackRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      SubmitTurnFeedbackRequest._();
  @$core.override
  SubmitTurnFeedbackRequest createEmptyInstance() =>
      SubmitTurnFeedbackRequest._();
  @$core.pragma('dart2js:noInline')
  static SubmitTurnFeedbackRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubmitTurnFeedbackRequest>(
          SubmitTurnFeedbackRequest.$_createMessage);
  static SubmitTurnFeedbackRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<ThrowOutcome> get outcomes => $_getList(0);
}

class ConnectRequest extends $pb.GeneratedMessage {
  factory ConnectRequest() => ConnectRequest._();

  ConnectRequest._();

  factory ConnectRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectRequest()..mergeFromBuffer(data, registry);
  factory ConnectRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConnectRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConnectRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ConnectRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConnectRequest copyWith(void Function(ConnectRequest) updates) =>
      super.copyWith((message) => updates(message as ConnectRequest))
          as ConnectRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConnectRequest() / ConnectRequest.new instead')
  static ConnectRequest create() => ConnectRequest._();
  static $pb.GeneratedMessage $_createMessage() => ConnectRequest._();
  @$core.override
  ConnectRequest createEmptyInstance() => ConnectRequest._();
  @$core.pragma('dart2js:noInline')
  static ConnectRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConnectRequest>(
          ConnectRequest.$_createMessage);
  static ConnectRequest? _defaultInstance;
}

class ConfigStatus extends $pb.GeneratedMessage {
  factory ConfigStatus({
    StatusType? status,
    $core.String? statusText,
  }) {
    final result = ConfigStatus._();
    if (status != null) result.status = status;
    if (statusText != null) result.statusText = statusText;
    return result;
  }

  ConfigStatus._();

  factory ConfigStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigStatus()..mergeFromBuffer(data, registry);
  factory ConfigStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ConfigStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ConfigStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ConfigStatus.$_createMessage)
    ..aE<StatusType>(1, _omitFieldNames ? '' : 'status',
        enumValues: StatusType.values)
    ..aOS(2, _omitFieldNames ? '' : 'statusText')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ConfigStatus copyWith(void Function(ConfigStatus) updates) =>
      super.copyWith((message) => updates(message as ConfigStatus))
          as ConfigStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ConfigStatus() / ConfigStatus.new instead')
  static ConfigStatus create() => ConfigStatus._();
  static $pb.GeneratedMessage $_createMessage() => ConfigStatus._();
  @$core.override
  ConfigStatus createEmptyInstance() => ConfigStatus._();
  @$core.pragma('dart2js:noInline')
  static ConfigStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ConfigStatus>(
          ConfigStatus.$_createMessage);
  static ConfigStatus? _defaultInstance;

  @$pb.TagNumber(1)
  StatusType get status => $_getN(0);
  @$pb.TagNumber(1)
  set status(StatusType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get statusText => $_getSZ(1);
  @$pb.TagNumber(2)
  set statusText($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStatusText() => $_has(1);
  @$pb.TagNumber(2)
  void clearStatusText() => $_clearField(2);
}

class GetBoardConfigMessage extends $pb.GeneratedMessage {
  factory GetBoardConfigMessage() => GetBoardConfigMessage._();

  GetBoardConfigMessage._();

  factory GetBoardConfigMessage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBoardConfigMessage()..mergeFromBuffer(data, registry);
  factory GetBoardConfigMessage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetBoardConfigMessage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetBoardConfigMessage',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: GetBoardConfigMessage.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBoardConfigMessage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetBoardConfigMessage copyWith(
          void Function(GetBoardConfigMessage) updates) =>
      super.copyWith((message) => updates(message as GetBoardConfigMessage))
          as GetBoardConfigMessage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetBoardConfigMessage() / GetBoardConfigMessage.new instead')
  static GetBoardConfigMessage create() => GetBoardConfigMessage._();
  static $pb.GeneratedMessage $_createMessage() => GetBoardConfigMessage._();
  @$core.override
  GetBoardConfigMessage createEmptyInstance() => GetBoardConfigMessage._();
  @$core.pragma('dart2js:noInline')
  static GetBoardConfigMessage getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetBoardConfigMessage>(
          GetBoardConfigMessage.$_createMessage);
  static GetBoardConfigMessage? _defaultInstance;
}

class CameraImageRequest extends $pb.GeneratedMessage {
  factory CameraImageRequest({
    $core.String? camId,
  }) {
    final result = CameraImageRequest._();
    if (camId != null) result.camId = camId;
    return result;
  }

  CameraImageRequest._();

  factory CameraImageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraImageRequest()..mergeFromBuffer(data, registry);
  factory CameraImageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraImageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraImageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraImageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraImageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraImageRequest copyWith(void Function(CameraImageRequest) updates) =>
      super.copyWith((message) => updates(message as CameraImageRequest))
          as CameraImageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraImageRequest() / CameraImageRequest.new instead')
  static CameraImageRequest create() => CameraImageRequest._();
  static $pb.GeneratedMessage $_createMessage() => CameraImageRequest._();
  @$core.override
  CameraImageRequest createEmptyInstance() => CameraImageRequest._();
  @$core.pragma('dart2js:noInline')
  static CameraImageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CameraImageRequest>(
          CameraImageRequest.$_createMessage);
  static CameraImageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);
}

class CameraImage extends $pb.GeneratedMessage {
  factory CameraImage({
    $core.String? camId,
    Picture? image,
  }) {
    final result = CameraImage._();
    if (camId != null) result.camId = camId;
    if (image != null) result.image = image;
    return result;
  }

  CameraImage._();

  factory CameraImage.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraImage()..mergeFromBuffer(data, registry);
  factory CameraImage.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraImage()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraImage',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraImage.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..aOM<Picture>(2, _omitFieldNames ? '' : 'image',
        subBuilder: Picture.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraImage clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraImage copyWith(void Function(CameraImage) updates) =>
      super.copyWith((message) => updates(message as CameraImage))
          as CameraImage;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraImage() / CameraImage.new instead')
  static CameraImage create() => CameraImage._();
  static $pb.GeneratedMessage $_createMessage() => CameraImage._();
  @$core.override
  CameraImage createEmptyInstance() => CameraImage._();
  @$core.pragma('dart2js:noInline')
  static CameraImage getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CameraImage>(
          CameraImage.$_createMessage);
  static CameraImage? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  Picture get image => $_getN(1);
  @$pb.TagNumber(2)
  set image(Picture value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasImage() => $_has(1);
  @$pb.TagNumber(2)
  void clearImage() => $_clearField(2);
  @$pb.TagNumber(2)
  Picture ensureImage() => $_ensure(1);
}

class SystemStatus extends $pb.GeneratedMessage {
  factory SystemStatus({
    SystemStatus_State? state,
    $core.double? systemFps,
    $core.Iterable<CameraStatus>? cameraStatuses,
    $core.String? message,
    $fixnum.Int64? timestampMs,
  }) {
    final result = SystemStatus._();
    if (state != null) result.state = state;
    if (systemFps != null) result.systemFps = systemFps;
    if (cameraStatuses != null) result.cameraStatuses.addAll(cameraStatuses);
    if (message != null) result.message = message;
    if (timestampMs != null) result.timestampMs = timestampMs;
    return result;
  }

  SystemStatus._();

  factory SystemStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SystemStatus()..mergeFromBuffer(data, registry);
  factory SystemStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      SystemStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SystemStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: SystemStatus.$_createMessage)
    ..aE<SystemStatus_State>(1, _omitFieldNames ? '' : 'state',
        enumValues: SystemStatus_State.values)
    ..aD(2, _omitFieldNames ? '' : 'systemFps', fieldType: $pb.PbFieldType.OF)
    ..pPM<CameraStatus>(3, _omitFieldNames ? '' : 'cameraStatuses',
        subBuilder: CameraStatus.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'message')
    ..aInt64(5, _omitFieldNames ? '' : 'timestampMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SystemStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SystemStatus copyWith(void Function(SystemStatus) updates) =>
      super.copyWith((message) => updates(message as SystemStatus))
          as SystemStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use SystemStatus() / SystemStatus.new instead')
  static SystemStatus create() => SystemStatus._();
  static $pb.GeneratedMessage $_createMessage() => SystemStatus._();
  @$core.override
  SystemStatus createEmptyInstance() => SystemStatus._();
  @$core.pragma('dart2js:noInline')
  static SystemStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<SystemStatus>(
          SystemStatus.$_createMessage);
  static SystemStatus? _defaultInstance;

  @$pb.TagNumber(1)
  SystemStatus_State get state => $_getN(0);
  @$pb.TagNumber(1)
  set state(SystemStatus_State value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasState() => $_has(0);
  @$pb.TagNumber(1)
  void clearState() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get systemFps => $_getN(1);
  @$pb.TagNumber(2)
  set systemFps($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSystemFps() => $_has(1);
  @$pb.TagNumber(2)
  void clearSystemFps() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<CameraStatus> get cameraStatuses => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get message => $_getSZ(3);
  @$pb.TagNumber(4)
  set message($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasMessage() => $_has(3);
  @$pb.TagNumber(4)
  void clearMessage() => $_clearField(4);

  @$pb.TagNumber(5)
  $fixnum.Int64 get timestampMs => $_getI64(4);
  @$pb.TagNumber(5)
  set timestampMs($fixnum.Int64 value) => $_setInt64(4, value);
  @$pb.TagNumber(5)
  $core.bool hasTimestampMs() => $_has(4);
  @$pb.TagNumber(5)
  void clearTimestampMs() => $_clearField(5);
}

class CameraStatus extends $pb.GeneratedMessage {
  factory CameraStatus({
    $core.String? camId,
    $core.bool? connected,
    $core.double? fps,
    $core.int? droppedFrames,
    $core.bool? calibrationSuspect,
    $core.String? calibrationWarning,
    $core.int? consecutiveOutliers,
    $core.double? lastReprojectionErrorPx,
  }) {
    final result = CameraStatus._();
    if (camId != null) result.camId = camId;
    if (connected != null) result.connected = connected;
    if (fps != null) result.fps = fps;
    if (droppedFrames != null) result.droppedFrames = droppedFrames;
    if (calibrationSuspect != null)
      result.calibrationSuspect = calibrationSuspect;
    if (calibrationWarning != null)
      result.calibrationWarning = calibrationWarning;
    if (consecutiveOutliers != null)
      result.consecutiveOutliers = consecutiveOutliers;
    if (lastReprojectionErrorPx != null)
      result.lastReprojectionErrorPx = lastReprojectionErrorPx;
    return result;
  }

  CameraStatus._();

  factory CameraStatus.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraStatus()..mergeFromBuffer(data, registry);
  factory CameraStatus.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraStatus()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraStatus',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraStatus.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..aOB(2, _omitFieldNames ? '' : 'connected')
    ..aD(3, _omitFieldNames ? '' : 'fps', fieldType: $pb.PbFieldType.OF)
    ..aI(4, _omitFieldNames ? '' : 'droppedFrames')
    ..aOB(5, _omitFieldNames ? '' : 'calibrationSuspect')
    ..aOS(6, _omitFieldNames ? '' : 'calibrationWarning')
    ..aI(7, _omitFieldNames ? '' : 'consecutiveOutliers')
    ..aD(8, _omitFieldNames ? '' : 'lastReprojectionErrorPx',
        fieldType: $pb.PbFieldType.OF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraStatus clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraStatus copyWith(void Function(CameraStatus) updates) =>
      super.copyWith((message) => updates(message as CameraStatus))
          as CameraStatus;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraStatus() / CameraStatus.new instead')
  static CameraStatus create() => CameraStatus._();
  static $pb.GeneratedMessage $_createMessage() => CameraStatus._();
  @$core.override
  CameraStatus createEmptyInstance() => CameraStatus._();
  @$core.pragma('dart2js:noInline')
  static CameraStatus getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CameraStatus>(
          CameraStatus.$_createMessage);
  static CameraStatus? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get connected => $_getBF(1);
  @$pb.TagNumber(2)
  set connected($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasConnected() => $_has(1);
  @$pb.TagNumber(2)
  void clearConnected() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get fps => $_getN(2);
  @$pb.TagNumber(3)
  set fps($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFps() => $_has(2);
  @$pb.TagNumber(3)
  void clearFps() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get droppedFrames => $_getIZ(3);
  @$pb.TagNumber(4)
  set droppedFrames($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDroppedFrames() => $_has(3);
  @$pb.TagNumber(4)
  void clearDroppedFrames() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get calibrationSuspect => $_getBF(4);
  @$pb.TagNumber(5)
  set calibrationSuspect($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCalibrationSuspect() => $_has(4);
  @$pb.TagNumber(5)
  void clearCalibrationSuspect() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get calibrationWarning => $_getSZ(5);
  @$pb.TagNumber(6)
  set calibrationWarning($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCalibrationWarning() => $_has(5);
  @$pb.TagNumber(6)
  void clearCalibrationWarning() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get consecutiveOutliers => $_getIZ(6);
  @$pb.TagNumber(7)
  set consecutiveOutliers($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasConsecutiveOutliers() => $_has(6);
  @$pb.TagNumber(7)
  void clearConsecutiveOutliers() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.double get lastReprojectionErrorPx => $_getN(7);
  @$pb.TagNumber(8)
  set lastReprojectionErrorPx($core.double value) => $_setFloat(7, value);
  @$pb.TagNumber(8)
  $core.bool hasLastReprojectionErrorPx() => $_has(7);
  @$pb.TagNumber(8)
  void clearLastReprojectionErrorPx() => $_clearField(8);
}

class DebugImageInfo extends $pb.GeneratedMessage {
  factory DebugImageInfo({
    $core.String? camId,
    $core.String? imageId,
    $core.String? imageType,
    $core.String? label,
    $core.int? width,
    $core.int? height,
  }) {
    final result = DebugImageInfo._();
    if (camId != null) result.camId = camId;
    if (imageId != null) result.imageId = imageId;
    if (imageType != null) result.imageType = imageType;
    if (label != null) result.label = label;
    if (width != null) result.width = width;
    if (height != null) result.height = height;
    return result;
  }

  DebugImageInfo._();

  factory DebugImageInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DebugImageInfo()..mergeFromBuffer(data, registry);
  factory DebugImageInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DebugImageInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DebugImageInfo',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: DebugImageInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..aOS(2, _omitFieldNames ? '' : 'imageId')
    ..aOS(3, _omitFieldNames ? '' : 'imageType')
    ..aOS(4, _omitFieldNames ? '' : 'label')
    ..aI(5, _omitFieldNames ? '' : 'width')
    ..aI(6, _omitFieldNames ? '' : 'height')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DebugImageInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DebugImageInfo copyWith(void Function(DebugImageInfo) updates) =>
      super.copyWith((message) => updates(message as DebugImageInfo))
          as DebugImageInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DebugImageInfo() / DebugImageInfo.new instead')
  static DebugImageInfo create() => DebugImageInfo._();
  static $pb.GeneratedMessage $_createMessage() => DebugImageInfo._();
  @$core.override
  DebugImageInfo createEmptyInstance() => DebugImageInfo._();
  @$core.pragma('dart2js:noInline')
  static DebugImageInfo getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DebugImageInfo>(
          DebugImageInfo.$_createMessage);
  static DebugImageInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get imageId => $_getSZ(1);
  @$pb.TagNumber(2)
  set imageId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasImageId() => $_has(1);
  @$pb.TagNumber(2)
  void clearImageId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get imageType => $_getSZ(2);
  @$pb.TagNumber(3)
  set imageType($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasImageType() => $_has(2);
  @$pb.TagNumber(3)
  void clearImageType() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get label => $_getSZ(3);
  @$pb.TagNumber(4)
  set label($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLabel() => $_has(3);
  @$pb.TagNumber(4)
  void clearLabel() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get width => $_getIZ(4);
  @$pb.TagNumber(5)
  set width($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasWidth() => $_has(4);
  @$pb.TagNumber(5)
  void clearWidth() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get height => $_getIZ(5);
  @$pb.TagNumber(6)
  set height($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHeight() => $_has(5);
  @$pb.TagNumber(6)
  void clearHeight() => $_clearField(6);
}

class CameraCalibration extends $pb.GeneratedMessage {
  factory CameraCalibration({
    $core.Iterable<$core.double>? cameraMatrix,
    $core.Iterable<$core.double>? distCoeffs,
    $core.Iterable<$core.double>? rvec,
    $core.Iterable<$core.double>? tvec,
  }) {
    final result = CameraCalibration._();
    if (cameraMatrix != null) result.cameraMatrix.addAll(cameraMatrix);
    if (distCoeffs != null) result.distCoeffs.addAll(distCoeffs);
    if (rvec != null) result.rvec.addAll(rvec);
    if (tvec != null) result.tvec.addAll(tvec);
    return result;
  }

  CameraCalibration._();

  factory CameraCalibration.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraCalibration()..mergeFromBuffer(data, registry);
  factory CameraCalibration.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraCalibration()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraCalibration',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraCalibration.$_createMessage)
    ..p<$core.double>(
        1, _omitFieldNames ? '' : 'cameraMatrix', $pb.PbFieldType.KF)
    ..p<$core.double>(
        2, _omitFieldNames ? '' : 'distCoeffs', $pb.PbFieldType.KF)
    ..p<$core.double>(3, _omitFieldNames ? '' : 'rvec', $pb.PbFieldType.KF)
    ..p<$core.double>(4, _omitFieldNames ? '' : 'tvec', $pb.PbFieldType.KF)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraCalibration clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraCalibration copyWith(void Function(CameraCalibration) updates) =>
      super.copyWith((message) => updates(message as CameraCalibration))
          as CameraCalibration;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraCalibration() / CameraCalibration.new instead')
  static CameraCalibration create() => CameraCalibration._();
  static $pb.GeneratedMessage $_createMessage() => CameraCalibration._();
  @$core.override
  CameraCalibration createEmptyInstance() => CameraCalibration._();
  @$core.pragma('dart2js:noInline')
  static CameraCalibration getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CameraCalibration>(
          CameraCalibration.$_createMessage);
  static CameraCalibration? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.double> get cameraMatrix => $_getList(0);

  @$pb.TagNumber(2)
  $pb.PbList<$core.double> get distCoeffs => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.double> get rvec => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<$core.double> get tvec => $_getList(3);
}

class CameraAnalysisData extends $pb.GeneratedMessage {
  factory CameraAnalysisData({
    $core.String? camId,
    $fixnum.Int64? timestampMs,
    CameraConfig? cameraConfig,
    CameraCalibration? calibration,
    $core.bool? motionDetected,
    $core.int? changedPixels,
    $core.double? percentChange,
    Line? detectedDartLine,
    $core.Iterable<NamedLine>? candidateLines,
    $core.Iterable<Line>? projectedWires,
    $core.Iterable<DebugImageInfo>? images,
    $core.double? confidence,
    $core.double? inlierRatio,
    $core.bool? lineDisagreement,
    $core.String? beforeFramePath,
    $core.String? currentFramePath,
  }) {
    final result = CameraAnalysisData._();
    if (camId != null) result.camId = camId;
    if (timestampMs != null) result.timestampMs = timestampMs;
    if (cameraConfig != null) result.cameraConfig = cameraConfig;
    if (calibration != null) result.calibration = calibration;
    if (motionDetected != null) result.motionDetected = motionDetected;
    if (changedPixels != null) result.changedPixels = changedPixels;
    if (percentChange != null) result.percentChange = percentChange;
    if (detectedDartLine != null) result.detectedDartLine = detectedDartLine;
    if (candidateLines != null) result.candidateLines.addAll(candidateLines);
    if (projectedWires != null) result.projectedWires.addAll(projectedWires);
    if (images != null) result.images.addAll(images);
    if (confidence != null) result.confidence = confidence;
    if (inlierRatio != null) result.inlierRatio = inlierRatio;
    if (lineDisagreement != null) result.lineDisagreement = lineDisagreement;
    if (beforeFramePath != null) result.beforeFramePath = beforeFramePath;
    if (currentFramePath != null) result.currentFramePath = currentFramePath;
    return result;
  }

  CameraAnalysisData._();

  factory CameraAnalysisData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraAnalysisData()..mergeFromBuffer(data, registry);
  factory CameraAnalysisData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraAnalysisData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraAnalysisData',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraAnalysisData.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..aInt64(2, _omitFieldNames ? '' : 'timestampMs')
    ..aOM<CameraConfig>(3, _omitFieldNames ? '' : 'cameraConfig',
        subBuilder: CameraConfig.$_createMessage)
    ..aOM<CameraCalibration>(4, _omitFieldNames ? '' : 'calibration',
        subBuilder: CameraCalibration.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'motionDetected')
    ..aI(6, _omitFieldNames ? '' : 'changedPixels')
    ..aD(7, _omitFieldNames ? '' : 'percentChange',
        fieldType: $pb.PbFieldType.OF)
    ..aOM<Line>(8, _omitFieldNames ? '' : 'detectedDartLine',
        subBuilder: Line.$_createMessage)
    ..pPM<NamedLine>(9, _omitFieldNames ? '' : 'candidateLines',
        subBuilder: NamedLine.$_createMessage)
    ..pPM<Line>(10, _omitFieldNames ? '' : 'projectedWires',
        subBuilder: Line.$_createMessage)
    ..pPM<DebugImageInfo>(11, _omitFieldNames ? '' : 'images',
        subBuilder: DebugImageInfo.$_createMessage)
    ..aD(12, _omitFieldNames ? '' : 'confidence', fieldType: $pb.PbFieldType.OF)
    ..aD(13, _omitFieldNames ? '' : 'inlierRatio',
        fieldType: $pb.PbFieldType.OF)
    ..aOB(14, _omitFieldNames ? '' : 'lineDisagreement')
    ..aOS(15, _omitFieldNames ? '' : 'beforeFramePath')
    ..aOS(16, _omitFieldNames ? '' : 'currentFramePath')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraAnalysisData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraAnalysisData copyWith(void Function(CameraAnalysisData) updates) =>
      super.copyWith((message) => updates(message as CameraAnalysisData))
          as CameraAnalysisData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraAnalysisData() / CameraAnalysisData.new instead')
  static CameraAnalysisData create() => CameraAnalysisData._();
  static $pb.GeneratedMessage $_createMessage() => CameraAnalysisData._();
  @$core.override
  CameraAnalysisData createEmptyInstance() => CameraAnalysisData._();
  @$core.pragma('dart2js:noInline')
  static CameraAnalysisData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CameraAnalysisData>(
          CameraAnalysisData.$_createMessage);
  static CameraAnalysisData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get timestampMs => $_getI64(1);
  @$pb.TagNumber(2)
  set timestampMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimestampMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimestampMs() => $_clearField(2);

  @$pb.TagNumber(3)
  CameraConfig get cameraConfig => $_getN(2);
  @$pb.TagNumber(3)
  set cameraConfig(CameraConfig value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCameraConfig() => $_has(2);
  @$pb.TagNumber(3)
  void clearCameraConfig() => $_clearField(3);
  @$pb.TagNumber(3)
  CameraConfig ensureCameraConfig() => $_ensure(2);

  @$pb.TagNumber(4)
  CameraCalibration get calibration => $_getN(3);
  @$pb.TagNumber(4)
  set calibration(CameraCalibration value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCalibration() => $_has(3);
  @$pb.TagNumber(4)
  void clearCalibration() => $_clearField(4);
  @$pb.TagNumber(4)
  CameraCalibration ensureCalibration() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.bool get motionDetected => $_getBF(4);
  @$pb.TagNumber(5)
  set motionDetected($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMotionDetected() => $_has(4);
  @$pb.TagNumber(5)
  void clearMotionDetected() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get changedPixels => $_getIZ(5);
  @$pb.TagNumber(6)
  set changedPixels($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasChangedPixels() => $_has(5);
  @$pb.TagNumber(6)
  void clearChangedPixels() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.double get percentChange => $_getN(6);
  @$pb.TagNumber(7)
  set percentChange($core.double value) => $_setFloat(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPercentChange() => $_has(6);
  @$pb.TagNumber(7)
  void clearPercentChange() => $_clearField(7);

  @$pb.TagNumber(8)
  Line get detectedDartLine => $_getN(7);
  @$pb.TagNumber(8)
  set detectedDartLine(Line value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasDetectedDartLine() => $_has(7);
  @$pb.TagNumber(8)
  void clearDetectedDartLine() => $_clearField(8);
  @$pb.TagNumber(8)
  Line ensureDetectedDartLine() => $_ensure(7);

  @$pb.TagNumber(9)
  $pb.PbList<NamedLine> get candidateLines => $_getList(8);

  @$pb.TagNumber(10)
  $pb.PbList<Line> get projectedWires => $_getList(9);

  @$pb.TagNumber(11)
  $pb.PbList<DebugImageInfo> get images => $_getList(10);

  @$pb.TagNumber(12)
  $core.double get confidence => $_getN(11);
  @$pb.TagNumber(12)
  set confidence($core.double value) => $_setFloat(11, value);
  @$pb.TagNumber(12)
  $core.bool hasConfidence() => $_has(11);
  @$pb.TagNumber(12)
  void clearConfidence() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.double get inlierRatio => $_getN(12);
  @$pb.TagNumber(13)
  set inlierRatio($core.double value) => $_setFloat(12, value);
  @$pb.TagNumber(13)
  $core.bool hasInlierRatio() => $_has(12);
  @$pb.TagNumber(13)
  void clearInlierRatio() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.bool get lineDisagreement => $_getBF(13);
  @$pb.TagNumber(14)
  set lineDisagreement($core.bool value) => $_setBool(13, value);
  @$pb.TagNumber(14)
  $core.bool hasLineDisagreement() => $_has(13);
  @$pb.TagNumber(14)
  void clearLineDisagreement() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.String get beforeFramePath => $_getSZ(14);
  @$pb.TagNumber(15)
  set beforeFramePath($core.String value) => $_setString(14, value);
  @$pb.TagNumber(15)
  $core.bool hasBeforeFramePath() => $_has(14);
  @$pb.TagNumber(15)
  void clearBeforeFramePath() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.String get currentFramePath => $_getSZ(15);
  @$pb.TagNumber(16)
  set currentFramePath($core.String value) => $_setString(15, value);
  @$pb.TagNumber(16)
  $core.bool hasCurrentFramePath() => $_has(15);
  @$pb.TagNumber(16)
  void clearCurrentFramePath() => $_clearField(16);
}

class CvDebugEvent extends $pb.GeneratedMessage {
  factory CvDebugEvent({
    $core.String? eventId,
    $fixnum.Int64? timestampMs,
    $core.String? stageName,
    Coordinate? board2dPoint,
    $core.double? confidence,
    $core.bool? hasDisagreement,
    SingleDartScore? dartScore,
    $core.Iterable<CameraAnalysisData>? cameraAnalyses,
  }) {
    final result = CvDebugEvent._();
    if (eventId != null) result.eventId = eventId;
    if (timestampMs != null) result.timestampMs = timestampMs;
    if (stageName != null) result.stageName = stageName;
    if (board2dPoint != null) result.board2dPoint = board2dPoint;
    if (confidence != null) result.confidence = confidence;
    if (hasDisagreement != null) result.hasDisagreement = hasDisagreement;
    if (dartScore != null) result.dartScore = dartScore;
    if (cameraAnalyses != null) result.cameraAnalyses.addAll(cameraAnalyses);
    return result;
  }

  CvDebugEvent._();

  factory CvDebugEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvDebugEvent()..mergeFromBuffer(data, registry);
  factory CvDebugEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CvDebugEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CvDebugEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CvDebugEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aInt64(2, _omitFieldNames ? '' : 'timestampMs')
    ..aOS(3, _omitFieldNames ? '' : 'stageName')
    ..aOM<Coordinate>(4, _omitFieldNames ? '' : 'board2dPoint',
        protoName: 'board_2d_point', subBuilder: Coordinate.$_createMessage)
    ..aD(5, _omitFieldNames ? '' : 'confidence', fieldType: $pb.PbFieldType.OF)
    ..aOB(6, _omitFieldNames ? '' : 'hasDisagreement')
    ..aOM<SingleDartScore>(7, _omitFieldNames ? '' : 'dartScore',
        subBuilder: SingleDartScore.$_createMessage)
    ..pPM<CameraAnalysisData>(8, _omitFieldNames ? '' : 'cameraAnalyses',
        subBuilder: CameraAnalysisData.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvDebugEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CvDebugEvent copyWith(void Function(CvDebugEvent) updates) =>
      super.copyWith((message) => updates(message as CvDebugEvent))
          as CvDebugEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CvDebugEvent() / CvDebugEvent.new instead')
  static CvDebugEvent create() => CvDebugEvent._();
  static $pb.GeneratedMessage $_createMessage() => CvDebugEvent._();
  @$core.override
  CvDebugEvent createEmptyInstance() => CvDebugEvent._();
  @$core.pragma('dart2js:noInline')
  static CvDebugEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<CvDebugEvent>(
          CvDebugEvent.$_createMessage);
  static CvDebugEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get timestampMs => $_getI64(1);
  @$pb.TagNumber(2)
  set timestampMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimestampMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimestampMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get stageName => $_getSZ(2);
  @$pb.TagNumber(3)
  set stageName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStageName() => $_has(2);
  @$pb.TagNumber(3)
  void clearStageName() => $_clearField(3);

  @$pb.TagNumber(4)
  Coordinate get board2dPoint => $_getN(3);
  @$pb.TagNumber(4)
  set board2dPoint(Coordinate value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasBoard2dPoint() => $_has(3);
  @$pb.TagNumber(4)
  void clearBoard2dPoint() => $_clearField(4);
  @$pb.TagNumber(4)
  Coordinate ensureBoard2dPoint() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.double get confidence => $_getN(4);
  @$pb.TagNumber(5)
  set confidence($core.double value) => $_setFloat(4, value);
  @$pb.TagNumber(5)
  $core.bool hasConfidence() => $_has(4);
  @$pb.TagNumber(5)
  void clearConfidence() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get hasDisagreement => $_getBF(5);
  @$pb.TagNumber(6)
  set hasDisagreement($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasHasDisagreement() => $_has(5);
  @$pb.TagNumber(6)
  void clearHasDisagreement() => $_clearField(6);

  @$pb.TagNumber(7)
  SingleDartScore get dartScore => $_getN(6);
  @$pb.TagNumber(7)
  set dartScore(SingleDartScore value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasDartScore() => $_has(6);
  @$pb.TagNumber(7)
  void clearDartScore() => $_clearField(7);
  @$pb.TagNumber(7)
  SingleDartScore ensureDartScore() => $_ensure(6);

  @$pb.TagNumber(8)
  $pb.PbList<CameraAnalysisData> get cameraAnalyses => $_getList(7);
}

class DebugImageRequest extends $pb.GeneratedMessage {
  factory DebugImageRequest({
    $core.String? imageId,
  }) {
    final result = DebugImageRequest._();
    if (imageId != null) result.imageId = imageId;
    return result;
  }

  DebugImageRequest._();

  factory DebugImageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DebugImageRequest()..mergeFromBuffer(data, registry);
  factory DebugImageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DebugImageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DebugImageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: DebugImageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'imageId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DebugImageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DebugImageRequest copyWith(void Function(DebugImageRequest) updates) =>
      super.copyWith((message) => updates(message as DebugImageRequest))
          as DebugImageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DebugImageRequest() / DebugImageRequest.new instead')
  static DebugImageRequest create() => DebugImageRequest._();
  static $pb.GeneratedMessage $_createMessage() => DebugImageRequest._();
  @$core.override
  DebugImageRequest createEmptyInstance() => DebugImageRequest._();
  @$core.pragma('dart2js:noInline')
  static DebugImageRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DebugImageRequest>(
          DebugImageRequest.$_createMessage);
  static DebugImageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get imageId => $_getSZ(0);
  @$pb.TagNumber(1)
  set imageId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasImageId() => $_has(0);
  @$pb.TagNumber(1)
  void clearImageId() => $_clearField(1);
}

class StreamCvDebugRequest extends $pb.GeneratedMessage {
  factory StreamCvDebugRequest({
    $core.bool? includeMotionEvents,
    $core.bool? includeTriangulation,
  }) {
    final result = StreamCvDebugRequest._();
    if (includeMotionEvents != null)
      result.includeMotionEvents = includeMotionEvents;
    if (includeTriangulation != null)
      result.includeTriangulation = includeTriangulation;
    return result;
  }

  StreamCvDebugRequest._();

  factory StreamCvDebugRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamCvDebugRequest()..mergeFromBuffer(data, registry);
  factory StreamCvDebugRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      StreamCvDebugRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'StreamCvDebugRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: StreamCvDebugRequest.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'includeMotionEvents')
    ..aOB(2, _omitFieldNames ? '' : 'includeTriangulation')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamCvDebugRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  StreamCvDebugRequest copyWith(void Function(StreamCvDebugRequest) updates) =>
      super.copyWith((message) => updates(message as StreamCvDebugRequest))
          as StreamCvDebugRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use StreamCvDebugRequest() / StreamCvDebugRequest.new instead')
  static StreamCvDebugRequest create() => StreamCvDebugRequest._();
  static $pb.GeneratedMessage $_createMessage() => StreamCvDebugRequest._();
  @$core.override
  StreamCvDebugRequest createEmptyInstance() => StreamCvDebugRequest._();
  @$core.pragma('dart2js:noInline')
  static StreamCvDebugRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<StreamCvDebugRequest>(
          StreamCvDebugRequest.$_createMessage);
  static StreamCvDebugRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get includeMotionEvents => $_getBF(0);
  @$pb.TagNumber(1)
  set includeMotionEvents($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasIncludeMotionEvents() => $_has(0);
  @$pb.TagNumber(1)
  void clearIncludeMotionEvents() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get includeTriangulation => $_getBF(1);
  @$pb.TagNumber(2)
  set includeTriangulation($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIncludeTriangulation() => $_has(1);
  @$pb.TagNumber(2)
  void clearIncludeTriangulation() => $_clearField(2);
}

class ListCamerasRequest extends $pb.GeneratedMessage {
  factory ListCamerasRequest() => ListCamerasRequest._();

  ListCamerasRequest._();

  factory ListCamerasRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCamerasRequest()..mergeFromBuffer(data, registry);
  factory ListCamerasRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCamerasRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCamerasRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ListCamerasRequest.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCamerasRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCamerasRequest copyWith(void Function(ListCamerasRequest) updates) =>
      super.copyWith((message) => updates(message as ListCamerasRequest))
          as ListCamerasRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use ListCamerasRequest() / ListCamerasRequest.new instead')
  static ListCamerasRequest create() => ListCamerasRequest._();
  static $pb.GeneratedMessage $_createMessage() => ListCamerasRequest._();
  @$core.override
  ListCamerasRequest createEmptyInstance() => ListCamerasRequest._();
  @$core.pragma('dart2js:noInline')
  static ListCamerasRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCamerasRequest>(
          ListCamerasRequest.$_createMessage);
  static ListCamerasRequest? _defaultInstance;
}

class CameraInfo extends $pb.GeneratedMessage {
  factory CameraInfo({
    $core.String? camId,
    $core.String? devPath,
    $core.bool? connected,
    $core.bool? configured,
  }) {
    final result = CameraInfo._();
    if (camId != null) result.camId = camId;
    if (devPath != null) result.devPath = devPath;
    if (connected != null) result.connected = connected;
    if (configured != null) result.configured = configured;
    return result;
  }

  CameraInfo._();

  factory CameraInfo.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraInfo()..mergeFromBuffer(data, registry);
  factory CameraInfo.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CameraInfo()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CameraInfo',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CameraInfo.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..aOS(2, _omitFieldNames ? '' : 'devPath')
    ..aOB(3, _omitFieldNames ? '' : 'connected')
    ..aOB(4, _omitFieldNames ? '' : 'configured')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraInfo clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CameraInfo copyWith(void Function(CameraInfo) updates) =>
      super.copyWith((message) => updates(message as CameraInfo)) as CameraInfo;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use CameraInfo() / CameraInfo.new instead')
  static CameraInfo create() => CameraInfo._();
  static $pb.GeneratedMessage $_createMessage() => CameraInfo._();
  @$core.override
  CameraInfo createEmptyInstance() => CameraInfo._();
  @$core.pragma('dart2js:noInline')
  static CameraInfo getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CameraInfo>(CameraInfo.$_createMessage);
  static CameraInfo? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get devPath => $_getSZ(1);
  @$pb.TagNumber(2)
  set devPath($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDevPath() => $_has(1);
  @$pb.TagNumber(2)
  void clearDevPath() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get connected => $_getBF(2);
  @$pb.TagNumber(3)
  set connected($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasConnected() => $_has(2);
  @$pb.TagNumber(3)
  void clearConnected() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get configured => $_getBF(3);
  @$pb.TagNumber(4)
  set configured($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasConfigured() => $_has(3);
  @$pb.TagNumber(4)
  void clearConfigured() => $_clearField(4);
}

class ListCamerasResponse extends $pb.GeneratedMessage {
  factory ListCamerasResponse({
    $core.Iterable<CameraInfo>? cameras,
  }) {
    final result = ListCamerasResponse._();
    if (cameras != null) result.cameras.addAll(cameras);
    return result;
  }

  ListCamerasResponse._();

  factory ListCamerasResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCamerasResponse()..mergeFromBuffer(data, registry);
  factory ListCamerasResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListCamerasResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListCamerasResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ListCamerasResponse.$_createMessage)
    ..pPM<CameraInfo>(1, _omitFieldNames ? '' : 'cameras',
        subBuilder: CameraInfo.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCamerasResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListCamerasResponse copyWith(void Function(ListCamerasResponse) updates) =>
      super.copyWith((message) => updates(message as ListCamerasResponse))
          as ListCamerasResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ListCamerasResponse() / ListCamerasResponse.new instead')
  static ListCamerasResponse create() => ListCamerasResponse._();
  static $pb.GeneratedMessage $_createMessage() => ListCamerasResponse._();
  @$core.override
  ListCamerasResponse createEmptyInstance() => ListCamerasResponse._();
  @$core.pragma('dart2js:noInline')
  static ListCamerasResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListCamerasResponse>(
          ListCamerasResponse.$_createMessage);
  static ListCamerasResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<CameraInfo> get cameras => $_getList(0);
}

class CalibrationWireframe extends $pb.GeneratedMessage {
  factory CalibrationWireframe({
    $core.bool? valid,
    $core.Iterable<Line>? radialLines,
    $core.Iterable<Coordinate>? outerRing,
    $core.Iterable<Coordinate>? trebleOuterRing,
    $core.Iterable<Coordinate>? trebleInnerRing,
    $core.String? errorMessage,
  }) {
    final result = CalibrationWireframe._();
    if (valid != null) result.valid = valid;
    if (radialLines != null) result.radialLines.addAll(radialLines);
    if (outerRing != null) result.outerRing.addAll(outerRing);
    if (trebleOuterRing != null) result.trebleOuterRing.addAll(trebleOuterRing);
    if (trebleInnerRing != null) result.trebleInnerRing.addAll(trebleInnerRing);
    if (errorMessage != null) result.errorMessage = errorMessage;
    return result;
  }

  CalibrationWireframe._();

  factory CalibrationWireframe.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CalibrationWireframe()..mergeFromBuffer(data, registry);
  factory CalibrationWireframe.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CalibrationWireframe()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CalibrationWireframe',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: CalibrationWireframe.$_createMessage)
    ..aOB(1, _omitFieldNames ? '' : 'valid')
    ..pPM<Line>(2, _omitFieldNames ? '' : 'radialLines',
        subBuilder: Line.$_createMessage)
    ..pPM<Coordinate>(3, _omitFieldNames ? '' : 'outerRing',
        subBuilder: Coordinate.$_createMessage)
    ..pPM<Coordinate>(4, _omitFieldNames ? '' : 'trebleOuterRing',
        subBuilder: Coordinate.$_createMessage)
    ..pPM<Coordinate>(5, _omitFieldNames ? '' : 'trebleInnerRing',
        subBuilder: Coordinate.$_createMessage)
    ..aOS(6, _omitFieldNames ? '' : 'errorMessage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CalibrationWireframe clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CalibrationWireframe copyWith(void Function(CalibrationWireframe) updates) =>
      super.copyWith((message) => updates(message as CalibrationWireframe))
          as CalibrationWireframe;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use CalibrationWireframe() / CalibrationWireframe.new instead')
  static CalibrationWireframe create() => CalibrationWireframe._();
  static $pb.GeneratedMessage $_createMessage() => CalibrationWireframe._();
  @$core.override
  CalibrationWireframe createEmptyInstance() => CalibrationWireframe._();
  @$core.pragma('dart2js:noInline')
  static CalibrationWireframe getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CalibrationWireframe>(
          CalibrationWireframe.$_createMessage);
  static CalibrationWireframe? _defaultInstance;

  @$pb.TagNumber(1)
  $core.bool get valid => $_getBF(0);
  @$pb.TagNumber(1)
  set valid($core.bool value) => $_setBool(0, value);
  @$pb.TagNumber(1)
  $core.bool hasValid() => $_has(0);
  @$pb.TagNumber(1)
  void clearValid() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<Line> get radialLines => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<Coordinate> get outerRing => $_getList(2);

  @$pb.TagNumber(4)
  $pb.PbList<Coordinate> get trebleOuterRing => $_getList(3);

  @$pb.TagNumber(5)
  $pb.PbList<Coordinate> get trebleInnerRing => $_getList(4);

  @$pb.TagNumber(6)
  $core.String get errorMessage => $_getSZ(5);
  @$pb.TagNumber(6)
  set errorMessage($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasErrorMessage() => $_has(5);
  @$pb.TagNumber(6)
  void clearErrorMessage() => $_clearField(6);
}

class DatasetLabel extends $pb.GeneratedMessage {
  factory DatasetLabel({
    $core.String? status,
    Multiplicity? multiplicity,
    Field? section,
    Coordinate? coords,
    $core.bool? verified,
    $core.String? notes,
    $core.String? feedbackSource,
  }) {
    final result = DatasetLabel._();
    if (status != null) result.status = status;
    if (multiplicity != null) result.multiplicity = multiplicity;
    if (section != null) result.section = section;
    if (coords != null) result.coords = coords;
    if (verified != null) result.verified = verified;
    if (notes != null) result.notes = notes;
    if (feedbackSource != null) result.feedbackSource = feedbackSource;
    return result;
  }

  DatasetLabel._();

  factory DatasetLabel.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DatasetLabel()..mergeFromBuffer(data, registry);
  factory DatasetLabel.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DatasetLabel()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DatasetLabel',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: DatasetLabel.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'status')
    ..aE<Multiplicity>(2, _omitFieldNames ? '' : 'multiplicity',
        enumValues: Multiplicity.values)
    ..aE<Field>(3, _omitFieldNames ? '' : 'section', enumValues: Field.values)
    ..aOM<Coordinate>(4, _omitFieldNames ? '' : 'coords',
        subBuilder: Coordinate.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'verified')
    ..aOS(6, _omitFieldNames ? '' : 'notes')
    ..aOS(7, _omitFieldNames ? '' : 'feedbackSource')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DatasetLabel clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DatasetLabel copyWith(void Function(DatasetLabel) updates) =>
      super.copyWith((message) => updates(message as DatasetLabel))
          as DatasetLabel;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DatasetLabel() / DatasetLabel.new instead')
  static DatasetLabel create() => DatasetLabel._();
  static $pb.GeneratedMessage $_createMessage() => DatasetLabel._();
  @$core.override
  DatasetLabel createEmptyInstance() => DatasetLabel._();
  @$core.pragma('dart2js:noInline')
  static DatasetLabel getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DatasetLabel>(
          DatasetLabel.$_createMessage);
  static DatasetLabel? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get status => $_getSZ(0);
  @$pb.TagNumber(1)
  set status($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStatus() => $_has(0);
  @$pb.TagNumber(1)
  void clearStatus() => $_clearField(1);

  @$pb.TagNumber(2)
  Multiplicity get multiplicity => $_getN(1);
  @$pb.TagNumber(2)
  set multiplicity(Multiplicity value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasMultiplicity() => $_has(1);
  @$pb.TagNumber(2)
  void clearMultiplicity() => $_clearField(2);

  @$pb.TagNumber(3)
  Field get section => $_getN(2);
  @$pb.TagNumber(3)
  set section(Field value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasSection() => $_has(2);
  @$pb.TagNumber(3)
  void clearSection() => $_clearField(3);

  @$pb.TagNumber(4)
  Coordinate get coords => $_getN(3);
  @$pb.TagNumber(4)
  set coords(Coordinate value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasCoords() => $_has(3);
  @$pb.TagNumber(4)
  void clearCoords() => $_clearField(4);
  @$pb.TagNumber(4)
  Coordinate ensureCoords() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.bool get verified => $_getBF(4);
  @$pb.TagNumber(5)
  set verified($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasVerified() => $_has(4);
  @$pb.TagNumber(5)
  void clearVerified() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get notes => $_getSZ(5);
  @$pb.TagNumber(6)
  set notes($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasNotes() => $_has(5);
  @$pb.TagNumber(6)
  void clearNotes() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get feedbackSource => $_getSZ(6);
  @$pb.TagNumber(7)
  set feedbackSource($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasFeedbackSource() => $_has(6);
  @$pb.TagNumber(7)
  void clearFeedbackSource() => $_clearField(7);
}

class DatasetSampleSummary extends $pb.GeneratedMessage {
  factory DatasetSampleSummary({
    $core.String? eventId,
    $fixnum.Int64? timestampMs,
    DatasetLabel? storedLabel,
    DatasetLabel? rerunPrediction,
    $core.bool? isMismatch,
    $core.String? rerunStageName,
    $core.Iterable<$core.String>? camIds,
    $core.bool? hasRerun,
  }) {
    final result = DatasetSampleSummary._();
    if (eventId != null) result.eventId = eventId;
    if (timestampMs != null) result.timestampMs = timestampMs;
    if (storedLabel != null) result.storedLabel = storedLabel;
    if (rerunPrediction != null) result.rerunPrediction = rerunPrediction;
    if (isMismatch != null) result.isMismatch = isMismatch;
    if (rerunStageName != null) result.rerunStageName = rerunStageName;
    if (camIds != null) result.camIds.addAll(camIds);
    if (hasRerun != null) result.hasRerun = hasRerun;
    return result;
  }

  DatasetSampleSummary._();

  factory DatasetSampleSummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DatasetSampleSummary()..mergeFromBuffer(data, registry);
  factory DatasetSampleSummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DatasetSampleSummary()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DatasetSampleSummary',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: DatasetSampleSummary.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aInt64(2, _omitFieldNames ? '' : 'timestampMs')
    ..aOM<DatasetLabel>(3, _omitFieldNames ? '' : 'storedLabel',
        subBuilder: DatasetLabel.$_createMessage)
    ..aOM<DatasetLabel>(4, _omitFieldNames ? '' : 'rerunPrediction',
        subBuilder: DatasetLabel.$_createMessage)
    ..aOB(5, _omitFieldNames ? '' : 'isMismatch')
    ..aOS(6, _omitFieldNames ? '' : 'rerunStageName')
    ..pPS(7, _omitFieldNames ? '' : 'camIds')
    ..aOB(8, _omitFieldNames ? '' : 'hasRerun')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DatasetSampleSummary clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DatasetSampleSummary copyWith(void Function(DatasetSampleSummary) updates) =>
      super.copyWith((message) => updates(message as DatasetSampleSummary))
          as DatasetSampleSummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use DatasetSampleSummary() / DatasetSampleSummary.new instead')
  static DatasetSampleSummary create() => DatasetSampleSummary._();
  static $pb.GeneratedMessage $_createMessage() => DatasetSampleSummary._();
  @$core.override
  DatasetSampleSummary createEmptyInstance() => DatasetSampleSummary._();
  @$core.pragma('dart2js:noInline')
  static DatasetSampleSummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DatasetSampleSummary>(
          DatasetSampleSummary.$_createMessage);
  static DatasetSampleSummary? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get timestampMs => $_getI64(1);
  @$pb.TagNumber(2)
  set timestampMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTimestampMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearTimestampMs() => $_clearField(2);

  @$pb.TagNumber(3)
  DatasetLabel get storedLabel => $_getN(2);
  @$pb.TagNumber(3)
  set storedLabel(DatasetLabel value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStoredLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearStoredLabel() => $_clearField(3);
  @$pb.TagNumber(3)
  DatasetLabel ensureStoredLabel() => $_ensure(2);

  @$pb.TagNumber(4)
  DatasetLabel get rerunPrediction => $_getN(3);
  @$pb.TagNumber(4)
  set rerunPrediction(DatasetLabel value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasRerunPrediction() => $_has(3);
  @$pb.TagNumber(4)
  void clearRerunPrediction() => $_clearField(4);
  @$pb.TagNumber(4)
  DatasetLabel ensureRerunPrediction() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.bool get isMismatch => $_getBF(4);
  @$pb.TagNumber(5)
  set isMismatch($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsMismatch() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsMismatch() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get rerunStageName => $_getSZ(5);
  @$pb.TagNumber(6)
  set rerunStageName($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasRerunStageName() => $_has(5);
  @$pb.TagNumber(6)
  void clearRerunStageName() => $_clearField(6);

  @$pb.TagNumber(7)
  $pb.PbList<$core.String> get camIds => $_getList(6);

  @$pb.TagNumber(8)
  $core.bool get hasRerun => $_getBF(7);
  @$pb.TagNumber(8)
  set hasRerun($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasHasRerun() => $_has(7);
  @$pb.TagNumber(8)
  void clearHasRerun() => $_clearField(8);
}

class ListDatasetSamplesRequest extends $pb.GeneratedMessage {
  factory ListDatasetSamplesRequest({
    DatasetFilter? filter,
  }) {
    final result = ListDatasetSamplesRequest._();
    if (filter != null) result.filter = filter;
    return result;
  }

  ListDatasetSamplesRequest._();

  factory ListDatasetSamplesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDatasetSamplesRequest()..mergeFromBuffer(data, registry);
  factory ListDatasetSamplesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDatasetSamplesRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDatasetSamplesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ListDatasetSamplesRequest.$_createMessage)
    ..aE<DatasetFilter>(1, _omitFieldNames ? '' : 'filter',
        enumValues: DatasetFilter.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDatasetSamplesRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDatasetSamplesRequest copyWith(
          void Function(ListDatasetSamplesRequest) updates) =>
      super.copyWith((message) => updates(message as ListDatasetSamplesRequest))
          as ListDatasetSamplesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDatasetSamplesRequest() / ListDatasetSamplesRequest.new instead')
  static ListDatasetSamplesRequest create() => ListDatasetSamplesRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListDatasetSamplesRequest._();
  @$core.override
  ListDatasetSamplesRequest createEmptyInstance() =>
      ListDatasetSamplesRequest._();
  @$core.pragma('dart2js:noInline')
  static ListDatasetSamplesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDatasetSamplesRequest>(
          ListDatasetSamplesRequest.$_createMessage);
  static ListDatasetSamplesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  DatasetFilter get filter => $_getN(0);
  @$pb.TagNumber(1)
  set filter(DatasetFilter value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasFilter() => $_has(0);
  @$pb.TagNumber(1)
  void clearFilter() => $_clearField(1);
}

class ListDatasetSamplesResponse extends $pb.GeneratedMessage {
  factory ListDatasetSamplesResponse({
    $core.Iterable<DatasetSampleSummary>? samples,
    $core.int? totalSamples,
    $core.int? totalMismatches,
    $core.int? unverifiedMismatches,
  }) {
    final result = ListDatasetSamplesResponse._();
    if (samples != null) result.samples.addAll(samples);
    if (totalSamples != null) result.totalSamples = totalSamples;
    if (totalMismatches != null) result.totalMismatches = totalMismatches;
    if (unverifiedMismatches != null)
      result.unverifiedMismatches = unverifiedMismatches;
    return result;
  }

  ListDatasetSamplesResponse._();

  factory ListDatasetSamplesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDatasetSamplesResponse()..mergeFromBuffer(data, registry);
  factory ListDatasetSamplesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ListDatasetSamplesResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListDatasetSamplesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: ListDatasetSamplesResponse.$_createMessage)
    ..pPM<DatasetSampleSummary>(1, _omitFieldNames ? '' : 'samples',
        subBuilder: DatasetSampleSummary.$_createMessage)
    ..aI(2, _omitFieldNames ? '' : 'totalSamples')
    ..aI(3, _omitFieldNames ? '' : 'totalMismatches')
    ..aI(4, _omitFieldNames ? '' : 'unverifiedMismatches')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDatasetSamplesResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListDatasetSamplesResponse copyWith(
          void Function(ListDatasetSamplesResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListDatasetSamplesResponse))
          as ListDatasetSamplesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use ListDatasetSamplesResponse() / ListDatasetSamplesResponse.new instead')
  static ListDatasetSamplesResponse create() => ListDatasetSamplesResponse._();
  static $pb.GeneratedMessage $_createMessage() =>
      ListDatasetSamplesResponse._();
  @$core.override
  ListDatasetSamplesResponse createEmptyInstance() =>
      ListDatasetSamplesResponse._();
  @$core.pragma('dart2js:noInline')
  static ListDatasetSamplesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListDatasetSamplesResponse>(
          ListDatasetSamplesResponse.$_createMessage);
  static ListDatasetSamplesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<DatasetSampleSummary> get samples => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get totalSamples => $_getIZ(1);
  @$pb.TagNumber(2)
  set totalSamples($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasTotalSamples() => $_has(1);
  @$pb.TagNumber(2)
  void clearTotalSamples() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get totalMismatches => $_getIZ(2);
  @$pb.TagNumber(3)
  set totalMismatches($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasTotalMismatches() => $_has(2);
  @$pb.TagNumber(3)
  void clearTotalMismatches() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get unverifiedMismatches => $_getIZ(3);
  @$pb.TagNumber(4)
  set unverifiedMismatches($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasUnverifiedMismatches() => $_has(3);
  @$pb.TagNumber(4)
  void clearUnverifiedMismatches() => $_clearField(4);
}

class GetDatasetSampleRequest extends $pb.GeneratedMessage {
  factory GetDatasetSampleRequest({
    $core.String? eventId,
    $core.bool? includeImages,
  }) {
    final result = GetDatasetSampleRequest._();
    if (eventId != null) result.eventId = eventId;
    if (includeImages != null) result.includeImages = includeImages;
    return result;
  }

  GetDatasetSampleRequest._();

  factory GetDatasetSampleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDatasetSampleRequest()..mergeFromBuffer(data, registry);
  factory GetDatasetSampleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDatasetSampleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDatasetSampleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: GetDatasetSampleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOB(2, _omitFieldNames ? '' : 'includeImages')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDatasetSampleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDatasetSampleRequest copyWith(
          void Function(GetDatasetSampleRequest) updates) =>
      super.copyWith((message) => updates(message as GetDatasetSampleRequest))
          as GetDatasetSampleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDatasetSampleRequest() / GetDatasetSampleRequest.new instead')
  static GetDatasetSampleRequest create() => GetDatasetSampleRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetDatasetSampleRequest._();
  @$core.override
  GetDatasetSampleRequest createEmptyInstance() => GetDatasetSampleRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDatasetSampleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDatasetSampleRequest>(
          GetDatasetSampleRequest.$_createMessage);
  static GetDatasetSampleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get includeImages => $_getBF(1);
  @$pb.TagNumber(2)
  set includeImages($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIncludeImages() => $_has(1);
  @$pb.TagNumber(2)
  void clearIncludeImages() => $_clearField(2);
}

class RerunDatasetSampleRequest extends $pb.GeneratedMessage {
  factory RerunDatasetSampleRequest({
    $core.String? eventId,
  }) {
    final result = RerunDatasetSampleRequest._();
    if (eventId != null) result.eventId = eventId;
    return result;
  }

  RerunDatasetSampleRequest._();

  factory RerunDatasetSampleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RerunDatasetSampleRequest()..mergeFromBuffer(data, registry);
  factory RerunDatasetSampleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RerunDatasetSampleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RerunDatasetSampleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: RerunDatasetSampleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RerunDatasetSampleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RerunDatasetSampleRequest copyWith(
          void Function(RerunDatasetSampleRequest) updates) =>
      super.copyWith((message) => updates(message as RerunDatasetSampleRequest))
          as RerunDatasetSampleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use RerunDatasetSampleRequest() / RerunDatasetSampleRequest.new instead')
  static RerunDatasetSampleRequest create() => RerunDatasetSampleRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      RerunDatasetSampleRequest._();
  @$core.override
  RerunDatasetSampleRequest createEmptyInstance() =>
      RerunDatasetSampleRequest._();
  @$core.pragma('dart2js:noInline')
  static RerunDatasetSampleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RerunDatasetSampleRequest>(
          RerunDatasetSampleRequest.$_createMessage);
  static RerunDatasetSampleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);
}

class GetDatasetSampleImageRequest extends $pb.GeneratedMessage {
  factory GetDatasetSampleImageRequest({
    $core.String? eventId,
    $core.String? camId,
    DatasetFrameType? frameType,
  }) {
    final result = GetDatasetSampleImageRequest._();
    if (eventId != null) result.eventId = eventId;
    if (camId != null) result.camId = camId;
    if (frameType != null) result.frameType = frameType;
    return result;
  }

  GetDatasetSampleImageRequest._();

  factory GetDatasetSampleImageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDatasetSampleImageRequest()..mergeFromBuffer(data, registry);
  factory GetDatasetSampleImageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDatasetSampleImageRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDatasetSampleImageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: GetDatasetSampleImageRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOS(2, _omitFieldNames ? '' : 'camId')
    ..aE<DatasetFrameType>(3, _omitFieldNames ? '' : 'frameType',
        enumValues: DatasetFrameType.values)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDatasetSampleImageRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDatasetSampleImageRequest copyWith(
          void Function(GetDatasetSampleImageRequest) updates) =>
      super.copyWith(
              (message) => updates(message as GetDatasetSampleImageRequest))
          as GetDatasetSampleImageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDatasetSampleImageRequest() / GetDatasetSampleImageRequest.new instead')
  static GetDatasetSampleImageRequest create() =>
      GetDatasetSampleImageRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      GetDatasetSampleImageRequest._();
  @$core.override
  GetDatasetSampleImageRequest createEmptyInstance() =>
      GetDatasetSampleImageRequest._();
  @$core.pragma('dart2js:noInline')
  static GetDatasetSampleImageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDatasetSampleImageRequest>(
          GetDatasetSampleImageRequest.$_createMessage);
  static GetDatasetSampleImageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get camId => $_getSZ(1);
  @$pb.TagNumber(2)
  set camId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCamId() => $_has(1);
  @$pb.TagNumber(2)
  void clearCamId() => $_clearField(2);

  @$pb.TagNumber(3)
  DatasetFrameType get frameType => $_getN(2);
  @$pb.TagNumber(3)
  set frameType(DatasetFrameType value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasFrameType() => $_has(2);
  @$pb.TagNumber(3)
  void clearFrameType() => $_clearField(3);
}

class DatasetCameraFrame extends $pb.GeneratedMessage {
  factory DatasetCameraFrame({
    $core.String? camId,
    Picture? beforeImage,
    Picture? currentImage,
  }) {
    final result = DatasetCameraFrame._();
    if (camId != null) result.camId = camId;
    if (beforeImage != null) result.beforeImage = beforeImage;
    if (currentImage != null) result.currentImage = currentImage;
    return result;
  }

  DatasetCameraFrame._();

  factory DatasetCameraFrame.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DatasetCameraFrame()..mergeFromBuffer(data, registry);
  factory DatasetCameraFrame.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DatasetCameraFrame()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DatasetCameraFrame',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: DatasetCameraFrame.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'camId')
    ..aOM<Picture>(2, _omitFieldNames ? '' : 'beforeImage',
        subBuilder: Picture.$_createMessage)
    ..aOM<Picture>(3, _omitFieldNames ? '' : 'currentImage',
        subBuilder: Picture.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DatasetCameraFrame clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DatasetCameraFrame copyWith(void Function(DatasetCameraFrame) updates) =>
      super.copyWith((message) => updates(message as DatasetCameraFrame))
          as DatasetCameraFrame;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DatasetCameraFrame() / DatasetCameraFrame.new instead')
  static DatasetCameraFrame create() => DatasetCameraFrame._();
  static $pb.GeneratedMessage $_createMessage() => DatasetCameraFrame._();
  @$core.override
  DatasetCameraFrame createEmptyInstance() => DatasetCameraFrame._();
  @$core.pragma('dart2js:noInline')
  static DatasetCameraFrame getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DatasetCameraFrame>(
          DatasetCameraFrame.$_createMessage);
  static DatasetCameraFrame? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get camId => $_getSZ(0);
  @$pb.TagNumber(1)
  set camId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasCamId() => $_has(0);
  @$pb.TagNumber(1)
  void clearCamId() => $_clearField(1);

  @$pb.TagNumber(2)
  Picture get beforeImage => $_getN(1);
  @$pb.TagNumber(2)
  set beforeImage(Picture value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasBeforeImage() => $_has(1);
  @$pb.TagNumber(2)
  void clearBeforeImage() => $_clearField(2);
  @$pb.TagNumber(2)
  Picture ensureBeforeImage() => $_ensure(1);

  @$pb.TagNumber(3)
  Picture get currentImage => $_getN(2);
  @$pb.TagNumber(3)
  set currentImage(Picture value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCurrentImage() => $_has(2);
  @$pb.TagNumber(3)
  void clearCurrentImage() => $_clearField(3);
  @$pb.TagNumber(3)
  Picture ensureCurrentImage() => $_ensure(2);
}

class GetDatasetSampleResponse extends $pb.GeneratedMessage {
  factory GetDatasetSampleResponse({
    DatasetSampleSummary? summary,
    CvDebugEvent? recordedEvent,
    $core.Iterable<DatasetCameraFrame>? cameraFrames,
  }) {
    final result = GetDatasetSampleResponse._();
    if (summary != null) result.summary = summary;
    if (recordedEvent != null) result.recordedEvent = recordedEvent;
    if (cameraFrames != null) result.cameraFrames.addAll(cameraFrames);
    return result;
  }

  GetDatasetSampleResponse._();

  factory GetDatasetSampleResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDatasetSampleResponse()..mergeFromBuffer(data, registry);
  factory GetDatasetSampleResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetDatasetSampleResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetDatasetSampleResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: GetDatasetSampleResponse.$_createMessage)
    ..aOM<DatasetSampleSummary>(1, _omitFieldNames ? '' : 'summary',
        subBuilder: DatasetSampleSummary.$_createMessage)
    ..aOM<CvDebugEvent>(2, _omitFieldNames ? '' : 'recordedEvent',
        subBuilder: CvDebugEvent.$_createMessage)
    ..pPM<DatasetCameraFrame>(3, _omitFieldNames ? '' : 'cameraFrames',
        subBuilder: DatasetCameraFrame.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDatasetSampleResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetDatasetSampleResponse copyWith(
          void Function(GetDatasetSampleResponse) updates) =>
      super.copyWith((message) => updates(message as GetDatasetSampleResponse))
          as GetDatasetSampleResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use GetDatasetSampleResponse() / GetDatasetSampleResponse.new instead')
  static GetDatasetSampleResponse create() => GetDatasetSampleResponse._();
  static $pb.GeneratedMessage $_createMessage() => GetDatasetSampleResponse._();
  @$core.override
  GetDatasetSampleResponse createEmptyInstance() =>
      GetDatasetSampleResponse._();
  @$core.pragma('dart2js:noInline')
  static GetDatasetSampleResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetDatasetSampleResponse>(
          GetDatasetSampleResponse.$_createMessage);
  static GetDatasetSampleResponse? _defaultInstance;

  @$pb.TagNumber(1)
  DatasetSampleSummary get summary => $_getN(0);
  @$pb.TagNumber(1)
  set summary(DatasetSampleSummary value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSummary() => $_has(0);
  @$pb.TagNumber(1)
  void clearSummary() => $_clearField(1);
  @$pb.TagNumber(1)
  DatasetSampleSummary ensureSummary() => $_ensure(0);

  @$pb.TagNumber(2)
  CvDebugEvent get recordedEvent => $_getN(1);
  @$pb.TagNumber(2)
  set recordedEvent(CvDebugEvent value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasRecordedEvent() => $_has(1);
  @$pb.TagNumber(2)
  void clearRecordedEvent() => $_clearField(2);
  @$pb.TagNumber(2)
  CvDebugEvent ensureRecordedEvent() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<DatasetCameraFrame> get cameraFrames => $_getList(2);
}

class VerifyDatasetSampleRequest extends $pb.GeneratedMessage {
  factory VerifyDatasetSampleRequest({
    $core.String? eventId,
    $core.bool? deleteSample,
    DatasetLabel? updatedLabel,
  }) {
    final result = VerifyDatasetSampleRequest._();
    if (eventId != null) result.eventId = eventId;
    if (deleteSample != null) result.deleteSample = deleteSample;
    if (updatedLabel != null) result.updatedLabel = updatedLabel;
    return result;
  }

  VerifyDatasetSampleRequest._();

  factory VerifyDatasetSampleRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyDatasetSampleRequest()..mergeFromBuffer(data, registry);
  factory VerifyDatasetSampleRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      VerifyDatasetSampleRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'VerifyDatasetSampleRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.server'),
      createEmptyInstance: VerifyDatasetSampleRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'eventId')
    ..aOB(2, _omitFieldNames ? '' : 'deleteSample')
    ..aOM<DatasetLabel>(3, _omitFieldNames ? '' : 'updatedLabel',
        subBuilder: DatasetLabel.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyDatasetSampleRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  VerifyDatasetSampleRequest copyWith(
          void Function(VerifyDatasetSampleRequest) updates) =>
      super.copyWith(
              (message) => updates(message as VerifyDatasetSampleRequest))
          as VerifyDatasetSampleRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use VerifyDatasetSampleRequest() / VerifyDatasetSampleRequest.new instead')
  static VerifyDatasetSampleRequest create() => VerifyDatasetSampleRequest._();
  static $pb.GeneratedMessage $_createMessage() =>
      VerifyDatasetSampleRequest._();
  @$core.override
  VerifyDatasetSampleRequest createEmptyInstance() =>
      VerifyDatasetSampleRequest._();
  @$core.pragma('dart2js:noInline')
  static VerifyDatasetSampleRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<VerifyDatasetSampleRequest>(
          VerifyDatasetSampleRequest.$_createMessage);
  static VerifyDatasetSampleRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get eventId => $_getSZ(0);
  @$pb.TagNumber(1)
  set eventId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasEventId() => $_has(0);
  @$pb.TagNumber(1)
  void clearEventId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.bool get deleteSample => $_getBF(1);
  @$pb.TagNumber(2)
  set deleteSample($core.bool value) => $_setBool(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDeleteSample() => $_has(1);
  @$pb.TagNumber(2)
  void clearDeleteSample() => $_clearField(2);

  @$pb.TagNumber(3)
  DatasetLabel get updatedLabel => $_getN(2);
  @$pb.TagNumber(3)
  set updatedLabel(DatasetLabel value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdatedLabel() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdatedLabel() => $_clearField(3);
  @$pb.TagNumber(3)
  DatasetLabel ensureUpdatedLabel() => $_ensure(2);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
