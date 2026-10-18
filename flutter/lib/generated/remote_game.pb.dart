// This is a generated file - do not edit.
//
// Generated from remote_game.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

import 'remote_game.pbenum.dart';

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

export 'remote_game.pbenum.dart';

class RegisterRequest extends $pb.GeneratedMessage {
  factory RegisterRequest({
    $core.String? username,
    $core.String? email,
    $core.String? password,
    $core.String? displayName,
  }) {
    final result = create();
    if (username != null) result.username = username;
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  RegisterRequest._();

  factory RegisterRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory RegisterRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'username')
    ..aOS(2, _omitFieldNames ? '' : 'email')
    ..aOS(3, _omitFieldNames ? '' : 'password')
    ..aOS(4, _omitFieldNames ? '' : 'displayName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  RegisterRequest copyWith(void Function(RegisterRequest) updates) =>
      super.copyWith((message) => updates(message as RegisterRequest))
          as RegisterRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static RegisterRequest create() => RegisterRequest._();
  @$core.override
  RegisterRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static RegisterRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<RegisterRequest>(create);
  static RegisterRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get username => $_getSZ(0);
  @$pb.TagNumber(1)
  set username($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsername() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsername() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get email => $_getSZ(1);
  @$pb.TagNumber(2)
  set email($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasEmail() => $_has(1);
  @$pb.TagNumber(2)
  void clearEmail() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get password => $_getSZ(2);
  @$pb.TagNumber(3)
  set password($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasPassword() => $_has(2);
  @$pb.TagNumber(3)
  void clearPassword() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get displayName => $_getSZ(3);
  @$pb.TagNumber(4)
  set displayName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDisplayName() => $_has(3);
  @$pb.TagNumber(4)
  void clearDisplayName() => $_clearField(4);
}

class LoginRequest extends $pb.GeneratedMessage {
  factory LoginRequest({
    $core.String? usernameOrEmail,
    $core.String? password,
  }) {
    final result = create();
    if (usernameOrEmail != null) result.usernameOrEmail = usernameOrEmail;
    if (password != null) result.password = password;
    return result;
  }

  LoginRequest._();

  factory LoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoginRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'usernameOrEmail')
    ..aOS(2, _omitFieldNames ? '' : 'password')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LoginRequest copyWith(void Function(LoginRequest) updates) =>
      super.copyWith((message) => updates(message as LoginRequest))
          as LoginRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LoginRequest create() => LoginRequest._();
  @$core.override
  LoginRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LoginRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LoginRequest>(create);
  static LoginRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get usernameOrEmail => $_getSZ(0);
  @$pb.TagNumber(1)
  set usernameOrEmail($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasUsernameOrEmail() => $_has(0);
  @$pb.TagNumber(1)
  void clearUsernameOrEmail() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get password => $_getSZ(1);
  @$pb.TagNumber(2)
  set password($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPassword() => $_has(1);
  @$pb.TagNumber(2)
  void clearPassword() => $_clearField(2);
}

class FederatedLoginRequest extends $pb.GeneratedMessage {
  factory FederatedLoginRequest({
    FederatedLoginRequest_Provider? provider,
    $core.String? idToken,
    $core.String? displayName,
  }) {
    final result = create();
    if (provider != null) result.provider = provider;
    if (idToken != null) result.idToken = idToken;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  FederatedLoginRequest._();

  factory FederatedLoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory FederatedLoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FederatedLoginRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aE<FederatedLoginRequest_Provider>(1, _omitFieldNames ? '' : 'provider',
        enumValues: FederatedLoginRequest_Provider.values)
    ..aOS(2, _omitFieldNames ? '' : 'idToken')
    ..aOS(3, _omitFieldNames ? '' : 'displayName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FederatedLoginRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FederatedLoginRequest copyWith(
          void Function(FederatedLoginRequest) updates) =>
      super.copyWith((message) => updates(message as FederatedLoginRequest))
          as FederatedLoginRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static FederatedLoginRequest create() => FederatedLoginRequest._();
  @$core.override
  FederatedLoginRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static FederatedLoginRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FederatedLoginRequest>(create);
  static FederatedLoginRequest? _defaultInstance;

  @$pb.TagNumber(1)
  FederatedLoginRequest_Provider get provider => $_getN(0);
  @$pb.TagNumber(1)
  set provider(FederatedLoginRequest_Provider value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasProvider() => $_has(0);
  @$pb.TagNumber(1)
  void clearProvider() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get idToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set idToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasIdToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearIdToken() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get displayName => $_getSZ(2);
  @$pb.TagNumber(3)
  set displayName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDisplayName() => $_has(2);
  @$pb.TagNumber(3)
  void clearDisplayName() => $_clearField(3);
}

class AuthResponse extends $pb.GeneratedMessage {
  factory AuthResponse({
    $core.String? token,
    PlayerProfile? profile,
  }) {
    final result = create();
    if (token != null) result.token = token;
    if (profile != null) result.profile = profile;
    return result;
  }

  AuthResponse._();

  factory AuthResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory AuthResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOM<PlayerProfile>(2, _omitFieldNames ? '' : 'profile',
        subBuilder: PlayerProfile.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  AuthResponse copyWith(void Function(AuthResponse) updates) =>
      super.copyWith((message) => updates(message as AuthResponse))
          as AuthResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static AuthResponse create() => AuthResponse._();
  @$core.override
  AuthResponse createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static AuthResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<AuthResponse>(create);
  static AuthResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get token => $_getSZ(0);
  @$pb.TagNumber(1)
  set token($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasToken() => $_has(0);
  @$pb.TagNumber(1)
  void clearToken() => $_clearField(1);

  @$pb.TagNumber(2)
  PlayerProfile get profile => $_getN(1);
  @$pb.TagNumber(2)
  set profile(PlayerProfile value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasProfile() => $_has(1);
  @$pb.TagNumber(2)
  void clearProfile() => $_clearField(2);
  @$pb.TagNumber(2)
  PlayerProfile ensureProfile() => $_ensure(1);
}

class PlayerProfile extends $pb.GeneratedMessage {
  factory PlayerProfile({
    $core.String? playerId,
    $core.String? username,
    $core.String? displayName,
    $core.double? average,
    $core.double? checkoutPercentage,
    $core.int? matchesPlayed,
    $core.int? matchesWon,
  }) {
    final result = create();
    if (playerId != null) result.playerId = playerId;
    if (username != null) result.username = username;
    if (displayName != null) result.displayName = displayName;
    if (average != null) result.average = average;
    if (checkoutPercentage != null)
      result.checkoutPercentage = checkoutPercentage;
    if (matchesPlayed != null) result.matchesPlayed = matchesPlayed;
    if (matchesWon != null) result.matchesWon = matchesWon;
    return result;
  }

  PlayerProfile._();

  factory PlayerProfile.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PlayerProfile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlayerProfile',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'playerId')
    ..aOS(2, _omitFieldNames ? '' : 'username')
    ..aOS(3, _omitFieldNames ? '' : 'displayName')
    ..aD(4, _omitFieldNames ? '' : 'average', fieldType: $pb.PbFieldType.OF)
    ..aD(5, _omitFieldNames ? '' : 'checkoutPercentage',
        fieldType: $pb.PbFieldType.OF)
    ..aI(6, _omitFieldNames ? '' : 'matchesPlayed')
    ..aI(7, _omitFieldNames ? '' : 'matchesWon')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayerProfile clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayerProfile copyWith(void Function(PlayerProfile) updates) =>
      super.copyWith((message) => updates(message as PlayerProfile))
          as PlayerProfile;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PlayerProfile create() => PlayerProfile._();
  @$core.override
  PlayerProfile createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PlayerProfile getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlayerProfile>(create);
  static PlayerProfile? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get playerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set playerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get username => $_getSZ(1);
  @$pb.TagNumber(2)
  set username($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasUsername() => $_has(1);
  @$pb.TagNumber(2)
  void clearUsername() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get displayName => $_getSZ(2);
  @$pb.TagNumber(3)
  set displayName($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasDisplayName() => $_has(2);
  @$pb.TagNumber(3)
  void clearDisplayName() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get average => $_getN(3);
  @$pb.TagNumber(4)
  set average($core.double value) => $_setFloat(3, value);
  @$pb.TagNumber(4)
  $core.bool hasAverage() => $_has(3);
  @$pb.TagNumber(4)
  void clearAverage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get checkoutPercentage => $_getN(4);
  @$pb.TagNumber(5)
  set checkoutPercentage($core.double value) => $_setFloat(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCheckoutPercentage() => $_has(4);
  @$pb.TagNumber(5)
  void clearCheckoutPercentage() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get matchesPlayed => $_getIZ(5);
  @$pb.TagNumber(6)
  set matchesPlayed($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasMatchesPlayed() => $_has(5);
  @$pb.TagNumber(6)
  void clearMatchesPlayed() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get matchesWon => $_getIZ(6);
  @$pb.TagNumber(7)
  set matchesWon($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMatchesWon() => $_has(6);
  @$pb.TagNumber(7)
  void clearMatchesWon() => $_clearField(7);
}

class GetProfileRequest extends $pb.GeneratedMessage {
  factory GetProfileRequest({
    $core.String? playerId,
  }) {
    final result = create();
    if (playerId != null) result.playerId = playerId;
    return result;
  }

  GetProfileRequest._();

  factory GetProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GetProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetProfileRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'playerId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GetProfileRequest copyWith(void Function(GetProfileRequest) updates) =>
      super.copyWith((message) => updates(message as GetProfileRequest))
          as GetProfileRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GetProfileRequest create() => GetProfileRequest._();
  @$core.override
  GetProfileRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GetProfileRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GetProfileRequest>(create);
  static GetProfileRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get playerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set playerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlayerId() => $_clearField(1);
}

class X01Config extends $pb.GeneratedMessage {
  factory X01Config({
    $core.int? startingScore,
    InOutRule? inRule,
    InOutRule? outRule,
    $core.int? legsToWin,
    $core.int? setsToWin,
  }) {
    final result = create();
    if (startingScore != null) result.startingScore = startingScore;
    if (inRule != null) result.inRule = inRule;
    if (outRule != null) result.outRule = outRule;
    if (legsToWin != null) result.legsToWin = legsToWin;
    if (setsToWin != null) result.setsToWin = setsToWin;
    return result;
  }

  X01Config._();

  factory X01Config.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory X01Config.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'X01Config',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'startingScore')
    ..aE<InOutRule>(2, _omitFieldNames ? '' : 'inRule',
        enumValues: InOutRule.values)
    ..aE<InOutRule>(3, _omitFieldNames ? '' : 'outRule',
        enumValues: InOutRule.values)
    ..aI(4, _omitFieldNames ? '' : 'legsToWin')
    ..aI(5, _omitFieldNames ? '' : 'setsToWin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  X01Config clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  X01Config copyWith(void Function(X01Config) updates) =>
      super.copyWith((message) => updates(message as X01Config)) as X01Config;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static X01Config create() => X01Config._();
  @$core.override
  X01Config createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static X01Config getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<X01Config>(create);
  static X01Config? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get startingScore => $_getIZ(0);
  @$pb.TagNumber(1)
  set startingScore($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasStartingScore() => $_has(0);
  @$pb.TagNumber(1)
  void clearStartingScore() => $_clearField(1);

  @$pb.TagNumber(2)
  InOutRule get inRule => $_getN(1);
  @$pb.TagNumber(2)
  set inRule(InOutRule value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasInRule() => $_has(1);
  @$pb.TagNumber(2)
  void clearInRule() => $_clearField(2);

  @$pb.TagNumber(3)
  InOutRule get outRule => $_getN(2);
  @$pb.TagNumber(3)
  set outRule(InOutRule value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasOutRule() => $_has(2);
  @$pb.TagNumber(3)
  void clearOutRule() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get legsToWin => $_getIZ(3);
  @$pb.TagNumber(4)
  set legsToWin($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLegsToWin() => $_has(3);
  @$pb.TagNumber(4)
  void clearLegsToWin() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get setsToWin => $_getIZ(4);
  @$pb.TagNumber(5)
  set setsToWin($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasSetsToWin() => $_has(4);
  @$pb.TagNumber(5)
  void clearSetsToWin() => $_clearField(5);
}

class CricketConfig extends $pb.GeneratedMessage {
  factory CricketConfig({
    $core.Iterable<$core.int>? targets,
    $core.int? neededToOpen,
    StartPlayerRule? startPlayer,
    $core.int? legsToWin,
  }) {
    final result = create();
    if (targets != null) result.targets.addAll(targets);
    if (neededToOpen != null) result.neededToOpen = neededToOpen;
    if (startPlayer != null) result.startPlayer = startPlayer;
    if (legsToWin != null) result.legsToWin = legsToWin;
    return result;
  }

  CricketConfig._();

  factory CricketConfig.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CricketConfig.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CricketConfig',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..p<$core.int>(1, _omitFieldNames ? '' : 'targets', $pb.PbFieldType.K3)
    ..aI(2, _omitFieldNames ? '' : 'neededToOpen')
    ..aE<StartPlayerRule>(3, _omitFieldNames ? '' : 'startPlayer',
        enumValues: StartPlayerRule.values)
    ..aI(4, _omitFieldNames ? '' : 'legsToWin')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CricketConfig clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CricketConfig copyWith(void Function(CricketConfig) updates) =>
      super.copyWith((message) => updates(message as CricketConfig))
          as CricketConfig;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CricketConfig create() => CricketConfig._();
  @$core.override
  CricketConfig createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CricketConfig getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CricketConfig>(create);
  static CricketConfig? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<$core.int> get targets => $_getList(0);

  @$pb.TagNumber(2)
  $core.int get neededToOpen => $_getIZ(1);
  @$pb.TagNumber(2)
  set neededToOpen($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasNeededToOpen() => $_has(1);
  @$pb.TagNumber(2)
  void clearNeededToOpen() => $_clearField(2);

  @$pb.TagNumber(3)
  StartPlayerRule get startPlayer => $_getN(2);
  @$pb.TagNumber(3)
  set startPlayer(StartPlayerRule value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStartPlayer() => $_has(2);
  @$pb.TagNumber(3)
  void clearStartPlayer() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get legsToWin => $_getIZ(3);
  @$pb.TagNumber(4)
  set legsToWin($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasLegsToWin() => $_has(3);
  @$pb.TagNumber(4)
  void clearLegsToWin() => $_clearField(4);
}

enum GameConfig_Config { x01, cricket, notSet }

class GameConfig extends $pb.GeneratedMessage {
  factory GameConfig({
    GameType? gameType,
    X01Config? x01,
    CricketConfig? cricket,
  }) {
    final result = create();
    if (gameType != null) result.gameType = gameType;
    if (x01 != null) result.x01 = x01;
    if (cricket != null) result.cricket = cricket;
    return result;
  }

  GameConfig._();

  factory GameConfig.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory GameConfig.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, GameConfig_Config> _GameConfig_ConfigByTag =
      {
    2: GameConfig_Config.x01,
    3: GameConfig_Config.cricket,
    0: GameConfig_Config.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GameConfig',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..oo(0, [2, 3])
    ..aE<GameType>(1, _omitFieldNames ? '' : 'gameType',
        enumValues: GameType.values)
    ..aOM<X01Config>(2, _omitFieldNames ? '' : 'x01',
        subBuilder: X01Config.create)
    ..aOM<CricketConfig>(3, _omitFieldNames ? '' : 'cricket',
        subBuilder: CricketConfig.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameConfig clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameConfig copyWith(void Function(GameConfig) updates) =>
      super.copyWith((message) => updates(message as GameConfig)) as GameConfig;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static GameConfig create() => GameConfig._();
  @$core.override
  GameConfig createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static GameConfig getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GameConfig>(create);
  static GameConfig? _defaultInstance;

  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  GameConfig_Config whichConfig() => _GameConfig_ConfigByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  void clearConfig() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  GameType get gameType => $_getN(0);
  @$pb.TagNumber(1)
  set gameType(GameType value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasGameType() => $_has(0);
  @$pb.TagNumber(1)
  void clearGameType() => $_clearField(1);

  @$pb.TagNumber(2)
  X01Config get x01 => $_getN(1);
  @$pb.TagNumber(2)
  set x01(X01Config value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasX01() => $_has(1);
  @$pb.TagNumber(2)
  void clearX01() => $_clearField(2);
  @$pb.TagNumber(2)
  X01Config ensureX01() => $_ensure(1);

  @$pb.TagNumber(3)
  CricketConfig get cricket => $_getN(2);
  @$pb.TagNumber(3)
  set cricket(CricketConfig value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasCricket() => $_has(2);
  @$pb.TagNumber(3)
  void clearCricket() => $_clearField(3);
  @$pb.TagNumber(3)
  CricketConfig ensureCricket() => $_ensure(2);
}

class CreateLobbyRequest extends $pb.GeneratedMessage {
  factory CreateLobbyRequest({
    GameConfig? config,
  }) {
    final result = create();
    if (config != null) result.config = config;
    return result;
  }

  CreateLobbyRequest._();

  factory CreateLobbyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory CreateLobbyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateLobbyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOM<GameConfig>(1, _omitFieldNames ? '' : 'config',
        subBuilder: GameConfig.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLobbyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  CreateLobbyRequest copyWith(void Function(CreateLobbyRequest) updates) =>
      super.copyWith((message) => updates(message as CreateLobbyRequest))
          as CreateLobbyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static CreateLobbyRequest create() => CreateLobbyRequest._();
  @$core.override
  CreateLobbyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static CreateLobbyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateLobbyRequest>(create);
  static CreateLobbyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  GameConfig get config => $_getN(0);
  @$pb.TagNumber(1)
  set config(GameConfig value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasConfig() => $_has(0);
  @$pb.TagNumber(1)
  void clearConfig() => $_clearField(1);
  @$pb.TagNumber(1)
  GameConfig ensureConfig() => $_ensure(0);
}

class JoinLobbyRequest extends $pb.GeneratedMessage {
  factory JoinLobbyRequest({
    $core.String? matchCode,
  }) {
    final result = create();
    if (matchCode != null) result.matchCode = matchCode;
    return result;
  }

  JoinLobbyRequest._();

  factory JoinLobbyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory JoinLobbyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'JoinLobbyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'matchCode')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JoinLobbyRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  JoinLobbyRequest copyWith(void Function(JoinLobbyRequest) updates) =>
      super.copyWith((message) => updates(message as JoinLobbyRequest))
          as JoinLobbyRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static JoinLobbyRequest create() => JoinLobbyRequest._();
  @$core.override
  JoinLobbyRequest createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static JoinLobbyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<JoinLobbyRequest>(create);
  static JoinLobbyRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get matchCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set matchCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMatchCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMatchCode() => $_clearField(1);
}

class LobbyParticipant extends $pb.GeneratedMessage {
  factory LobbyParticipant({
    $core.String? playerId,
    $core.String? displayName,
    $core.bool? isReady,
    $core.bool? isHost,
  }) {
    final result = create();
    if (playerId != null) result.playerId = playerId;
    if (displayName != null) result.displayName = displayName;
    if (isReady != null) result.isReady = isReady;
    if (isHost != null) result.isHost = isHost;
    return result;
  }

  LobbyParticipant._();

  factory LobbyParticipant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LobbyParticipant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LobbyParticipant',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'playerId')
    ..aOS(2, _omitFieldNames ? '' : 'displayName')
    ..aOB(3, _omitFieldNames ? '' : 'isReady')
    ..aOB(4, _omitFieldNames ? '' : 'isHost')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LobbyParticipant clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LobbyParticipant copyWith(void Function(LobbyParticipant) updates) =>
      super.copyWith((message) => updates(message as LobbyParticipant))
          as LobbyParticipant;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LobbyParticipant create() => LobbyParticipant._();
  @$core.override
  LobbyParticipant createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LobbyParticipant getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LobbyParticipant>(create);
  static LobbyParticipant? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get playerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set playerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get displayName => $_getSZ(1);
  @$pb.TagNumber(2)
  set displayName($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasDisplayName() => $_has(1);
  @$pb.TagNumber(2)
  void clearDisplayName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.bool get isReady => $_getBF(2);
  @$pb.TagNumber(3)
  set isReady($core.bool value) => $_setBool(2, value);
  @$pb.TagNumber(3)
  $core.bool hasIsReady() => $_has(2);
  @$pb.TagNumber(3)
  void clearIsReady() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.bool get isHost => $_getBF(3);
  @$pb.TagNumber(4)
  set isHost($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasIsHost() => $_has(3);
  @$pb.TagNumber(4)
  void clearIsHost() => $_clearField(4);
}

class LobbyState extends $pb.GeneratedMessage {
  factory LobbyState({
    $core.String? matchCode,
    GameConfig? config,
    $core.Iterable<LobbyParticipant>? participants,
    $core.bool? gameStarted,
    $core.String? matchId,
    $core.bool? isClosed,
  }) {
    final result = create();
    if (matchCode != null) result.matchCode = matchCode;
    if (config != null) result.config = config;
    if (participants != null) result.participants.addAll(participants);
    if (gameStarted != null) result.gameStarted = gameStarted;
    if (matchId != null) result.matchId = matchId;
    if (isClosed != null) result.isClosed = isClosed;
    return result;
  }

  LobbyState._();

  factory LobbyState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory LobbyState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LobbyState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'matchCode')
    ..aOM<GameConfig>(2, _omitFieldNames ? '' : 'config',
        subBuilder: GameConfig.create)
    ..pPM<LobbyParticipant>(3, _omitFieldNames ? '' : 'participants',
        subBuilder: LobbyParticipant.create)
    ..aOB(4, _omitFieldNames ? '' : 'gameStarted')
    ..aOS(5, _omitFieldNames ? '' : 'matchId')
    ..aOB(6, _omitFieldNames ? '' : 'isClosed')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LobbyState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  LobbyState copyWith(void Function(LobbyState) updates) =>
      super.copyWith((message) => updates(message as LobbyState)) as LobbyState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static LobbyState create() => LobbyState._();
  @$core.override
  LobbyState createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static LobbyState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LobbyState>(create);
  static LobbyState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get matchCode => $_getSZ(0);
  @$pb.TagNumber(1)
  set matchCode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMatchCode() => $_has(0);
  @$pb.TagNumber(1)
  void clearMatchCode() => $_clearField(1);

  @$pb.TagNumber(2)
  GameConfig get config => $_getN(1);
  @$pb.TagNumber(2)
  set config(GameConfig value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasConfig() => $_has(1);
  @$pb.TagNumber(2)
  void clearConfig() => $_clearField(2);
  @$pb.TagNumber(2)
  GameConfig ensureConfig() => $_ensure(1);

  @$pb.TagNumber(3)
  $pb.PbList<LobbyParticipant> get participants => $_getList(2);

  @$pb.TagNumber(4)
  $core.bool get gameStarted => $_getBF(3);
  @$pb.TagNumber(4)
  set gameStarted($core.bool value) => $_setBool(3, value);
  @$pb.TagNumber(4)
  $core.bool hasGameStarted() => $_has(3);
  @$pb.TagNumber(4)
  void clearGameStarted() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get matchId => $_getSZ(4);
  @$pb.TagNumber(5)
  set matchId($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasMatchId() => $_has(4);
  @$pb.TagNumber(5)
  void clearMatchId() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.bool get isClosed => $_getBF(5);
  @$pb.TagNumber(6)
  set isClosed($core.bool value) => $_setBool(5, value);
  @$pb.TagNumber(6)
  $core.bool hasIsClosed() => $_has(5);
  @$pb.TagNumber(6)
  void clearIsClosed() => $_clearField(6);
}

class DartThrow extends $pb.GeneratedMessage {
  factory DartThrow({
    $core.int? slotIndex,
    $core.int? sector,
    $core.int? multiplier,
    $core.double? coordX,
    $core.double? coordY,
  }) {
    final result = create();
    if (slotIndex != null) result.slotIndex = slotIndex;
    if (sector != null) result.sector = sector;
    if (multiplier != null) result.multiplier = multiplier;
    if (coordX != null) result.coordX = coordX;
    if (coordY != null) result.coordY = coordY;
    return result;
  }

  DartThrow._();

  factory DartThrow.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory DartThrow.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DartThrow',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'slotIndex')
    ..aI(2, _omitFieldNames ? '' : 'sector')
    ..aI(3, _omitFieldNames ? '' : 'multiplier')
    ..aD(4, _omitFieldNames ? '' : 'coordX')
    ..aD(5, _omitFieldNames ? '' : 'coordY')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DartThrow clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DartThrow copyWith(void Function(DartThrow) updates) =>
      super.copyWith((message) => updates(message as DartThrow)) as DartThrow;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static DartThrow create() => DartThrow._();
  @$core.override
  DartThrow createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static DartThrow getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<DartThrow>(create);
  static DartThrow? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get slotIndex => $_getIZ(0);
  @$pb.TagNumber(1)
  set slotIndex($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSlotIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearSlotIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get sector => $_getIZ(1);
  @$pb.TagNumber(2)
  set sector($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSector() => $_has(1);
  @$pb.TagNumber(2)
  void clearSector() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get multiplier => $_getIZ(2);
  @$pb.TagNumber(3)
  set multiplier($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMultiplier() => $_has(2);
  @$pb.TagNumber(3)
  void clearMultiplier() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get coordX => $_getN(3);
  @$pb.TagNumber(4)
  set coordX($core.double value) => $_setDouble(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCoordX() => $_has(3);
  @$pb.TagNumber(4)
  void clearCoordX() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.double get coordY => $_getN(4);
  @$pb.TagNumber(5)
  set coordY($core.double value) => $_setDouble(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCoordY() => $_has(4);
  @$pb.TagNumber(5)
  void clearCoordY() => $_clearField(5);
}

class PlayerScoreState extends $pb.GeneratedMessage {
  factory PlayerScoreState({
    $core.String? playerId,
    $core.int? currentScore,
    $core.int? legsWon,
    $core.int? setsWon,
    $core.Iterable<$core.MapEntry<$core.int, $core.int>>? cricketHits,
    $core.Iterable<DartThrow>? currentTurnThrows,
    $core.bool? isTurn,
    $core.String? displayName,
    $core.double? average,
    $core.double? firstNineAverage,
    $core.double? checkoutPercentage,
    $core.int? plus60,
    $core.int? plus80,
    $core.int? plus100,
    $core.int? plus140,
    $core.int? plus180,
    $core.Iterable<DartThrow>? matchThrows,
  }) {
    final result = create();
    if (playerId != null) result.playerId = playerId;
    if (currentScore != null) result.currentScore = currentScore;
    if (legsWon != null) result.legsWon = legsWon;
    if (setsWon != null) result.setsWon = setsWon;
    if (cricketHits != null) result.cricketHits.addEntries(cricketHits);
    if (currentTurnThrows != null)
      result.currentTurnThrows.addAll(currentTurnThrows);
    if (isTurn != null) result.isTurn = isTurn;
    if (displayName != null) result.displayName = displayName;
    if (average != null) result.average = average;
    if (firstNineAverage != null) result.firstNineAverage = firstNineAverage;
    if (checkoutPercentage != null)
      result.checkoutPercentage = checkoutPercentage;
    if (plus60 != null) result.plus60 = plus60;
    if (plus80 != null) result.plus80 = plus80;
    if (plus100 != null) result.plus100 = plus100;
    if (plus140 != null) result.plus140 = plus140;
    if (plus180 != null) result.plus180 = plus180;
    if (matchThrows != null) result.matchThrows.addAll(matchThrows);
    return result;
  }

  PlayerScoreState._();

  factory PlayerScoreState.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PlayerScoreState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlayerScoreState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'playerId')
    ..aI(2, _omitFieldNames ? '' : 'currentScore')
    ..aI(3, _omitFieldNames ? '' : 'legsWon')
    ..aI(4, _omitFieldNames ? '' : 'setsWon')
    ..m<$core.int, $core.int>(5, _omitFieldNames ? '' : 'cricketHits',
        entryClassName: 'PlayerScoreState.CricketHitsEntry',
        keyFieldType: $pb.PbFieldType.O3,
        valueFieldType: $pb.PbFieldType.O3,
        packageName: const $pb.PackageName('app.henrix.treble.remote'))
    ..pPM<DartThrow>(6, _omitFieldNames ? '' : 'currentTurnThrows',
        subBuilder: DartThrow.create)
    ..aOB(7, _omitFieldNames ? '' : 'isTurn')
    ..aOS(8, _omitFieldNames ? '' : 'displayName')
    ..aD(9, _omitFieldNames ? '' : 'average', fieldType: $pb.PbFieldType.OF)
    ..aD(10, _omitFieldNames ? '' : 'firstNineAverage',
        fieldType: $pb.PbFieldType.OF)
    ..aD(11, _omitFieldNames ? '' : 'checkoutPercentage',
        fieldType: $pb.PbFieldType.OF)
    ..aI(12, _omitFieldNames ? '' : 'plus60', protoName: 'plus_60')
    ..aI(13, _omitFieldNames ? '' : 'plus80', protoName: 'plus_80')
    ..aI(14, _omitFieldNames ? '' : 'plus100', protoName: 'plus_100')
    ..aI(15, _omitFieldNames ? '' : 'plus140', protoName: 'plus_140')
    ..aI(16, _omitFieldNames ? '' : 'plus180', protoName: 'plus_180')
    ..pPM<DartThrow>(17, _omitFieldNames ? '' : 'matchThrows',
        subBuilder: DartThrow.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayerScoreState clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayerScoreState copyWith(void Function(PlayerScoreState) updates) =>
      super.copyWith((message) => updates(message as PlayerScoreState))
          as PlayerScoreState;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PlayerScoreState create() => PlayerScoreState._();
  @$core.override
  PlayerScoreState createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static PlayerScoreState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PlayerScoreState>(create);
  static PlayerScoreState? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get playerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set playerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get currentScore => $_getIZ(1);
  @$pb.TagNumber(2)
  set currentScore($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCurrentScore() => $_has(1);
  @$pb.TagNumber(2)
  void clearCurrentScore() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.int get legsWon => $_getIZ(2);
  @$pb.TagNumber(3)
  set legsWon($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasLegsWon() => $_has(2);
  @$pb.TagNumber(3)
  void clearLegsWon() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.int get setsWon => $_getIZ(3);
  @$pb.TagNumber(4)
  set setsWon($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSetsWon() => $_has(3);
  @$pb.TagNumber(4)
  void clearSetsWon() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbMap<$core.int, $core.int> get cricketHits => $_getMap(4);

  @$pb.TagNumber(6)
  $pb.PbList<DartThrow> get currentTurnThrows => $_getList(5);

  @$pb.TagNumber(7)
  $core.bool get isTurn => $_getBF(6);
  @$pb.TagNumber(7)
  set isTurn($core.bool value) => $_setBool(6, value);
  @$pb.TagNumber(7)
  $core.bool hasIsTurn() => $_has(6);
  @$pb.TagNumber(7)
  void clearIsTurn() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.String get displayName => $_getSZ(7);
  @$pb.TagNumber(8)
  set displayName($core.String value) => $_setString(7, value);
  @$pb.TagNumber(8)
  $core.bool hasDisplayName() => $_has(7);
  @$pb.TagNumber(8)
  void clearDisplayName() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.double get average => $_getN(8);
  @$pb.TagNumber(9)
  set average($core.double value) => $_setFloat(8, value);
  @$pb.TagNumber(9)
  $core.bool hasAverage() => $_has(8);
  @$pb.TagNumber(9)
  void clearAverage() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.double get firstNineAverage => $_getN(9);
  @$pb.TagNumber(10)
  set firstNineAverage($core.double value) => $_setFloat(9, value);
  @$pb.TagNumber(10)
  $core.bool hasFirstNineAverage() => $_has(9);
  @$pb.TagNumber(10)
  void clearFirstNineAverage() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.double get checkoutPercentage => $_getN(10);
  @$pb.TagNumber(11)
  set checkoutPercentage($core.double value) => $_setFloat(10, value);
  @$pb.TagNumber(11)
  $core.bool hasCheckoutPercentage() => $_has(10);
  @$pb.TagNumber(11)
  void clearCheckoutPercentage() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.int get plus60 => $_getIZ(11);
  @$pb.TagNumber(12)
  set plus60($core.int value) => $_setSignedInt32(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPlus60() => $_has(11);
  @$pb.TagNumber(12)
  void clearPlus60() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.int get plus80 => $_getIZ(12);
  @$pb.TagNumber(13)
  set plus80($core.int value) => $_setSignedInt32(12, value);
  @$pb.TagNumber(13)
  $core.bool hasPlus80() => $_has(12);
  @$pb.TagNumber(13)
  void clearPlus80() => $_clearField(13);

  @$pb.TagNumber(14)
  $core.int get plus100 => $_getIZ(13);
  @$pb.TagNumber(14)
  set plus100($core.int value) => $_setSignedInt32(13, value);
  @$pb.TagNumber(14)
  $core.bool hasPlus100() => $_has(13);
  @$pb.TagNumber(14)
  void clearPlus100() => $_clearField(14);

  @$pb.TagNumber(15)
  $core.int get plus140 => $_getIZ(14);
  @$pb.TagNumber(15)
  set plus140($core.int value) => $_setSignedInt32(14, value);
  @$pb.TagNumber(15)
  $core.bool hasPlus140() => $_has(14);
  @$pb.TagNumber(15)
  void clearPlus140() => $_clearField(15);

  @$pb.TagNumber(16)
  $core.int get plus180 => $_getIZ(15);
  @$pb.TagNumber(16)
  set plus180($core.int value) => $_setSignedInt32(15, value);
  @$pb.TagNumber(16)
  $core.bool hasPlus180() => $_has(15);
  @$pb.TagNumber(16)
  void clearPlus180() => $_clearField(16);

  @$pb.TagNumber(17)
  $pb.PbList<DartThrow> get matchThrows => $_getList(16);
}

class MatchSnapshot extends $pb.GeneratedMessage {
  factory MatchSnapshot({
    $core.String? matchId,
    $core.String? matchCode,
    GameConfig? config,
    $core.String? activePlayerId,
    $core.Iterable<PlayerScoreState>? players,
    $core.int? currentLeg,
    $core.int? currentSet,
    $core.bool? isFinished,
    $core.String? winnerPlayerId,
  }) {
    final result = create();
    if (matchId != null) result.matchId = matchId;
    if (matchCode != null) result.matchCode = matchCode;
    if (config != null) result.config = config;
    if (activePlayerId != null) result.activePlayerId = activePlayerId;
    if (players != null) result.players.addAll(players);
    if (currentLeg != null) result.currentLeg = currentLeg;
    if (currentSet != null) result.currentSet = currentSet;
    if (isFinished != null) result.isFinished = isFinished;
    if (winnerPlayerId != null) result.winnerPlayerId = winnerPlayerId;
    return result;
  }

  MatchSnapshot._();

  factory MatchSnapshot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory MatchSnapshot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MatchSnapshot',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'matchId')
    ..aOS(2, _omitFieldNames ? '' : 'matchCode')
    ..aOM<GameConfig>(3, _omitFieldNames ? '' : 'config',
        subBuilder: GameConfig.create)
    ..aOS(4, _omitFieldNames ? '' : 'activePlayerId')
    ..pPM<PlayerScoreState>(5, _omitFieldNames ? '' : 'players',
        subBuilder: PlayerScoreState.create)
    ..aI(6, _omitFieldNames ? '' : 'currentLeg')
    ..aI(7, _omitFieldNames ? '' : 'currentSet')
    ..aOB(8, _omitFieldNames ? '' : 'isFinished')
    ..aOS(9, _omitFieldNames ? '' : 'winnerPlayerId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchSnapshot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchSnapshot copyWith(void Function(MatchSnapshot) updates) =>
      super.copyWith((message) => updates(message as MatchSnapshot))
          as MatchSnapshot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static MatchSnapshot create() => MatchSnapshot._();
  @$core.override
  MatchSnapshot createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static MatchSnapshot getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MatchSnapshot>(create);
  static MatchSnapshot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get matchId => $_getSZ(0);
  @$pb.TagNumber(1)
  set matchId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMatchId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMatchId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get matchCode => $_getSZ(1);
  @$pb.TagNumber(2)
  set matchCode($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasMatchCode() => $_has(1);
  @$pb.TagNumber(2)
  void clearMatchCode() => $_clearField(2);

  @$pb.TagNumber(3)
  GameConfig get config => $_getN(2);
  @$pb.TagNumber(3)
  set config(GameConfig value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasConfig() => $_has(2);
  @$pb.TagNumber(3)
  void clearConfig() => $_clearField(3);
  @$pb.TagNumber(3)
  GameConfig ensureConfig() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.String get activePlayerId => $_getSZ(3);
  @$pb.TagNumber(4)
  set activePlayerId($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasActivePlayerId() => $_has(3);
  @$pb.TagNumber(4)
  void clearActivePlayerId() => $_clearField(4);

  @$pb.TagNumber(5)
  $pb.PbList<PlayerScoreState> get players => $_getList(4);

  @$pb.TagNumber(6)
  $core.int get currentLeg => $_getIZ(5);
  @$pb.TagNumber(6)
  set currentLeg($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasCurrentLeg() => $_has(5);
  @$pb.TagNumber(6)
  void clearCurrentLeg() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get currentSet => $_getIZ(6);
  @$pb.TagNumber(7)
  set currentSet($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasCurrentSet() => $_has(6);
  @$pb.TagNumber(7)
  void clearCurrentSet() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.bool get isFinished => $_getBF(7);
  @$pb.TagNumber(8)
  set isFinished($core.bool value) => $_setBool(7, value);
  @$pb.TagNumber(8)
  $core.bool hasIsFinished() => $_has(7);
  @$pb.TagNumber(8)
  void clearIsFinished() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.String get winnerPlayerId => $_getSZ(8);
  @$pb.TagNumber(9)
  set winnerPlayerId($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasWinnerPlayerId() => $_has(8);
  @$pb.TagNumber(9)
  void clearWinnerPlayerId() => $_clearField(9);
}

enum WebRtcSignal_Signal { sdpOffer, sdpAnswer, iceCandidate, notSet }

/// WebRTC Signaling payload
class WebRtcSignal extends $pb.GeneratedMessage {
  factory WebRtcSignal({
    $core.String? fromPlayerId,
    $core.String? toPlayerId,
    $core.String? sdpOffer,
    $core.String? sdpAnswer,
    $core.String? iceCandidate,
  }) {
    final result = create();
    if (fromPlayerId != null) result.fromPlayerId = fromPlayerId;
    if (toPlayerId != null) result.toPlayerId = toPlayerId;
    if (sdpOffer != null) result.sdpOffer = sdpOffer;
    if (sdpAnswer != null) result.sdpAnswer = sdpAnswer;
    if (iceCandidate != null) result.iceCandidate = iceCandidate;
    return result;
  }

  WebRtcSignal._();

  factory WebRtcSignal.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory WebRtcSignal.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, WebRtcSignal_Signal>
      _WebRtcSignal_SignalByTag = {
    3: WebRtcSignal_Signal.sdpOffer,
    4: WebRtcSignal_Signal.sdpAnswer,
    5: WebRtcSignal_Signal.iceCandidate,
    0: WebRtcSignal_Signal.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'WebRtcSignal',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..oo(0, [3, 4, 5])
    ..aOS(1, _omitFieldNames ? '' : 'fromPlayerId')
    ..aOS(2, _omitFieldNames ? '' : 'toPlayerId')
    ..aOS(3, _omitFieldNames ? '' : 'sdpOffer')
    ..aOS(4, _omitFieldNames ? '' : 'sdpAnswer')
    ..aOS(5, _omitFieldNames ? '' : 'iceCandidate')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebRtcSignal clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  WebRtcSignal copyWith(void Function(WebRtcSignal) updates) =>
      super.copyWith((message) => updates(message as WebRtcSignal))
          as WebRtcSignal;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static WebRtcSignal create() => WebRtcSignal._();
  @$core.override
  WebRtcSignal createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static WebRtcSignal getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<WebRtcSignal>(create);
  static WebRtcSignal? _defaultInstance;

  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  WebRtcSignal_Signal whichSignal() =>
      _WebRtcSignal_SignalByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  void clearSignal() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get fromPlayerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set fromPlayerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasFromPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearFromPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get toPlayerId => $_getSZ(1);
  @$pb.TagNumber(2)
  set toPlayerId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasToPlayerId() => $_has(1);
  @$pb.TagNumber(2)
  void clearToPlayerId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get sdpOffer => $_getSZ(2);
  @$pb.TagNumber(3)
  set sdpOffer($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSdpOffer() => $_has(2);
  @$pb.TagNumber(3)
  void clearSdpOffer() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get sdpAnswer => $_getSZ(3);
  @$pb.TagNumber(4)
  set sdpAnswer($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasSdpAnswer() => $_has(3);
  @$pb.TagNumber(4)
  void clearSdpAnswer() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.String get iceCandidate => $_getSZ(4);
  @$pb.TagNumber(5)
  set iceCandidate($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIceCandidate() => $_has(4);
  @$pb.TagNumber(5)
  void clearIceCandidate() => $_clearField(5);
}

class HitZoomData extends $pb.GeneratedMessage {
  factory HitZoomData({
    $core.int? sector,
    $core.int? slotIndex,
    $core.List<$core.int>? imageJpeg,
  }) {
    final result = create();
    if (sector != null) result.sector = sector;
    if (slotIndex != null) result.slotIndex = slotIndex;
    if (imageJpeg != null) result.imageJpeg = imageJpeg;
    return result;
  }

  HitZoomData._();

  factory HitZoomData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory HitZoomData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HitZoomData',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..aI(1, _omitFieldNames ? '' : 'sector')
    ..aI(2, _omitFieldNames ? '' : 'slotIndex')
    ..a<$core.List<$core.int>>(
        3, _omitFieldNames ? '' : 'imageJpeg', $pb.PbFieldType.OY)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HitZoomData clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HitZoomData copyWith(void Function(HitZoomData) updates) =>
      super.copyWith((message) => updates(message as HitZoomData))
          as HitZoomData;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static HitZoomData create() => HitZoomData._();
  @$core.override
  HitZoomData createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static HitZoomData getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HitZoomData>(create);
  static HitZoomData? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get sector => $_getIZ(0);
  @$pb.TagNumber(1)
  set sector($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasSector() => $_has(0);
  @$pb.TagNumber(1)
  void clearSector() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get slotIndex => $_getIZ(1);
  @$pb.TagNumber(2)
  set slotIndex($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasSlotIndex() => $_has(1);
  @$pb.TagNumber(2)
  void clearSlotIndex() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.List<$core.int> get imageJpeg => $_getN(2);
  @$pb.TagNumber(3)
  set imageJpeg($core.List<$core.int> value) => $_setBytes(2, value);
  @$pb.TagNumber(3)
  $core.bool hasImageJpeg() => $_has(2);
  @$pb.TagNumber(3)
  void clearImageJpeg() => $_clearField(3);
}

enum ClientMatchEvent_Event {
  joinToken,
  stageThrow,
  clearSlot,
  commitTurn,
  webrtcSignal,
  hitZoom,
  pingTimestampMs,
  notSet
}

/// Bidirectional Streaming Envelope: Client -> Server
class ClientMatchEvent extends $pb.GeneratedMessage {
  factory ClientMatchEvent({
    $core.String? matchId,
    $core.String? joinToken,
    DartThrow? stageThrow,
    $core.int? clearSlot,
    $core.bool? commitTurn,
    WebRtcSignal? webrtcSignal,
    HitZoomData? hitZoom,
    $fixnum.Int64? pingTimestampMs,
  }) {
    final result = create();
    if (matchId != null) result.matchId = matchId;
    if (joinToken != null) result.joinToken = joinToken;
    if (stageThrow != null) result.stageThrow = stageThrow;
    if (clearSlot != null) result.clearSlot = clearSlot;
    if (commitTurn != null) result.commitTurn = commitTurn;
    if (webrtcSignal != null) result.webrtcSignal = webrtcSignal;
    if (hitZoom != null) result.hitZoom = hitZoom;
    if (pingTimestampMs != null) result.pingTimestampMs = pingTimestampMs;
    return result;
  }

  ClientMatchEvent._();

  factory ClientMatchEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ClientMatchEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ClientMatchEvent_Event>
      _ClientMatchEvent_EventByTag = {
    2: ClientMatchEvent_Event.joinToken,
    3: ClientMatchEvent_Event.stageThrow,
    4: ClientMatchEvent_Event.clearSlot,
    5: ClientMatchEvent_Event.commitTurn,
    6: ClientMatchEvent_Event.webrtcSignal,
    7: ClientMatchEvent_Event.hitZoom,
    8: ClientMatchEvent_Event.pingTimestampMs,
    0: ClientMatchEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClientMatchEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..oo(0, [2, 3, 4, 5, 6, 7, 8])
    ..aOS(1, _omitFieldNames ? '' : 'matchId')
    ..aOS(2, _omitFieldNames ? '' : 'joinToken')
    ..aOM<DartThrow>(3, _omitFieldNames ? '' : 'stageThrow',
        subBuilder: DartThrow.create)
    ..aI(4, _omitFieldNames ? '' : 'clearSlot')
    ..aOB(5, _omitFieldNames ? '' : 'commitTurn')
    ..aOM<WebRtcSignal>(6, _omitFieldNames ? '' : 'webrtcSignal',
        subBuilder: WebRtcSignal.create)
    ..aOM<HitZoomData>(7, _omitFieldNames ? '' : 'hitZoom',
        subBuilder: HitZoomData.create)
    ..aInt64(8, _omitFieldNames ? '' : 'pingTimestampMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClientMatchEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ClientMatchEvent copyWith(void Function(ClientMatchEvent) updates) =>
      super.copyWith((message) => updates(message as ClientMatchEvent))
          as ClientMatchEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ClientMatchEvent create() => ClientMatchEvent._();
  @$core.override
  ClientMatchEvent createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ClientMatchEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ClientMatchEvent>(create);
  static ClientMatchEvent? _defaultInstance;

  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  ClientMatchEvent_Event whichEvent() =>
      _ClientMatchEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  $core.String get matchId => $_getSZ(0);
  @$pb.TagNumber(1)
  set matchId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMatchId() => $_has(0);
  @$pb.TagNumber(1)
  void clearMatchId() => $_clearField(1);

  /// Join / authenticate session
  @$pb.TagNumber(2)
  $core.String get joinToken => $_getSZ(1);
  @$pb.TagNumber(2)
  set joinToken($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasJoinToken() => $_has(1);
  @$pb.TagNumber(2)
  void clearJoinToken() => $_clearField(2);

  /// In-match actions
  @$pb.TagNumber(3)
  DartThrow get stageThrow => $_getN(2);
  @$pb.TagNumber(3)
  set stageThrow(DartThrow value) => $_setField(3, value);
  @$pb.TagNumber(3)
  $core.bool hasStageThrow() => $_has(2);
  @$pb.TagNumber(3)
  void clearStageThrow() => $_clearField(3);
  @$pb.TagNumber(3)
  DartThrow ensureStageThrow() => $_ensure(2);

  @$pb.TagNumber(4)
  $core.int get clearSlot => $_getIZ(3);
  @$pb.TagNumber(4)
  set clearSlot($core.int value) => $_setSignedInt32(3, value);
  @$pb.TagNumber(4)
  $core.bool hasClearSlot() => $_has(3);
  @$pb.TagNumber(4)
  void clearClearSlot() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get commitTurn => $_getBF(4);
  @$pb.TagNumber(5)
  set commitTurn($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasCommitTurn() => $_has(4);
  @$pb.TagNumber(5)
  void clearCommitTurn() => $_clearField(5);

  /// P2P Signaling & Media
  @$pb.TagNumber(6)
  WebRtcSignal get webrtcSignal => $_getN(5);
  @$pb.TagNumber(6)
  set webrtcSignal(WebRtcSignal value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasWebrtcSignal() => $_has(5);
  @$pb.TagNumber(6)
  void clearWebrtcSignal() => $_clearField(6);
  @$pb.TagNumber(6)
  WebRtcSignal ensureWebrtcSignal() => $_ensure(5);

  @$pb.TagNumber(7)
  HitZoomData get hitZoom => $_getN(6);
  @$pb.TagNumber(7)
  set hitZoom(HitZoomData value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasHitZoom() => $_has(6);
  @$pb.TagNumber(7)
  void clearHitZoom() => $_clearField(7);
  @$pb.TagNumber(7)
  HitZoomData ensureHitZoom() => $_ensure(6);

  /// Keep-alive
  @$pb.TagNumber(8)
  $fixnum.Int64 get pingTimestampMs => $_getI64(7);
  @$pb.TagNumber(8)
  set pingTimestampMs($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPingTimestampMs() => $_has(7);
  @$pb.TagNumber(8)
  void clearPingTimestampMs() => $_clearField(8);
}

enum ServerMatchEvent_Event {
  snapshot,
  throwStaged,
  slotCleared,
  turnCommitted,
  bustOccurred,
  legWon,
  matchWon,
  webrtcSignal,
  hitZoom,
  playerDisconnected,
  playerReconnected,
  pongTimestampMs,
  errorMessage,
  notSet
}

/// Bidirectional Streaming Envelope: Server -> Client
class ServerMatchEvent extends $pb.GeneratedMessage {
  factory ServerMatchEvent({
    MatchSnapshot? snapshot,
    DartThrow? throwStaged,
    $core.int? slotCleared,
    MatchSnapshot? turnCommitted,
    $core.String? bustOccurred,
    $core.String? legWon,
    $core.String? matchWon,
    WebRtcSignal? webrtcSignal,
    HitZoomData? hitZoom,
    $core.String? playerDisconnected,
    $core.String? playerReconnected,
    $fixnum.Int64? pongTimestampMs,
    $core.String? errorMessage,
  }) {
    final result = create();
    if (snapshot != null) result.snapshot = snapshot;
    if (throwStaged != null) result.throwStaged = throwStaged;
    if (slotCleared != null) result.slotCleared = slotCleared;
    if (turnCommitted != null) result.turnCommitted = turnCommitted;
    if (bustOccurred != null) result.bustOccurred = bustOccurred;
    if (legWon != null) result.legWon = legWon;
    if (matchWon != null) result.matchWon = matchWon;
    if (webrtcSignal != null) result.webrtcSignal = webrtcSignal;
    if (hitZoom != null) result.hitZoom = hitZoom;
    if (playerDisconnected != null)
      result.playerDisconnected = playerDisconnected;
    if (playerReconnected != null) result.playerReconnected = playerReconnected;
    if (pongTimestampMs != null) result.pongTimestampMs = pongTimestampMs;
    if (errorMessage != null) result.errorMessage = errorMessage;
    return result;
  }

  ServerMatchEvent._();

  factory ServerMatchEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ServerMatchEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ServerMatchEvent_Event>
      _ServerMatchEvent_EventByTag = {
    1: ServerMatchEvent_Event.snapshot,
    2: ServerMatchEvent_Event.throwStaged,
    3: ServerMatchEvent_Event.slotCleared,
    4: ServerMatchEvent_Event.turnCommitted,
    5: ServerMatchEvent_Event.bustOccurred,
    6: ServerMatchEvent_Event.legWon,
    7: ServerMatchEvent_Event.matchWon,
    8: ServerMatchEvent_Event.webrtcSignal,
    9: ServerMatchEvent_Event.hitZoom,
    10: ServerMatchEvent_Event.playerDisconnected,
    11: ServerMatchEvent_Event.playerReconnected,
    12: ServerMatchEvent_Event.pongTimestampMs,
    13: ServerMatchEvent_Event.errorMessage,
    0: ServerMatchEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerMatchEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: create)
    ..oo(0, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13])
    ..aOM<MatchSnapshot>(1, _omitFieldNames ? '' : 'snapshot',
        subBuilder: MatchSnapshot.create)
    ..aOM<DartThrow>(2, _omitFieldNames ? '' : 'throwStaged',
        subBuilder: DartThrow.create)
    ..aI(3, _omitFieldNames ? '' : 'slotCleared')
    ..aOM<MatchSnapshot>(4, _omitFieldNames ? '' : 'turnCommitted',
        subBuilder: MatchSnapshot.create)
    ..aOS(5, _omitFieldNames ? '' : 'bustOccurred')
    ..aOS(6, _omitFieldNames ? '' : 'legWon')
    ..aOS(7, _omitFieldNames ? '' : 'matchWon')
    ..aOM<WebRtcSignal>(8, _omitFieldNames ? '' : 'webrtcSignal',
        subBuilder: WebRtcSignal.create)
    ..aOM<HitZoomData>(9, _omitFieldNames ? '' : 'hitZoom',
        subBuilder: HitZoomData.create)
    ..aOS(10, _omitFieldNames ? '' : 'playerDisconnected')
    ..aOS(11, _omitFieldNames ? '' : 'playerReconnected')
    ..aInt64(12, _omitFieldNames ? '' : 'pongTimestampMs')
    ..aOS(13, _omitFieldNames ? '' : 'errorMessage')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerMatchEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ServerMatchEvent copyWith(void Function(ServerMatchEvent) updates) =>
      super.copyWith((message) => updates(message as ServerMatchEvent))
          as ServerMatchEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ServerMatchEvent create() => ServerMatchEvent._();
  @$core.override
  ServerMatchEvent createEmptyInstance() => create();
  @$core.pragma('dart2js:noInline')
  static ServerMatchEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ServerMatchEvent>(create);
  static ServerMatchEvent? _defaultInstance;

  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  ServerMatchEvent_Event whichEvent() =>
      _ServerMatchEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(1)
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  @$pb.TagNumber(11)
  @$pb.TagNumber(12)
  @$pb.TagNumber(13)
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  MatchSnapshot get snapshot => $_getN(0);
  @$pb.TagNumber(1)
  set snapshot(MatchSnapshot value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasSnapshot() => $_has(0);
  @$pb.TagNumber(1)
  void clearSnapshot() => $_clearField(1);
  @$pb.TagNumber(1)
  MatchSnapshot ensureSnapshot() => $_ensure(0);

  @$pb.TagNumber(2)
  DartThrow get throwStaged => $_getN(1);
  @$pb.TagNumber(2)
  set throwStaged(DartThrow value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasThrowStaged() => $_has(1);
  @$pb.TagNumber(2)
  void clearThrowStaged() => $_clearField(2);
  @$pb.TagNumber(2)
  DartThrow ensureThrowStaged() => $_ensure(1);

  @$pb.TagNumber(3)
  $core.int get slotCleared => $_getIZ(2);
  @$pb.TagNumber(3)
  set slotCleared($core.int value) => $_setSignedInt32(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSlotCleared() => $_has(2);
  @$pb.TagNumber(3)
  void clearSlotCleared() => $_clearField(3);

  @$pb.TagNumber(4)
  MatchSnapshot get turnCommitted => $_getN(3);
  @$pb.TagNumber(4)
  set turnCommitted(MatchSnapshot value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasTurnCommitted() => $_has(3);
  @$pb.TagNumber(4)
  void clearTurnCommitted() => $_clearField(4);
  @$pb.TagNumber(4)
  MatchSnapshot ensureTurnCommitted() => $_ensure(3);

  @$pb.TagNumber(5)
  $core.String get bustOccurred => $_getSZ(4);
  @$pb.TagNumber(5)
  set bustOccurred($core.String value) => $_setString(4, value);
  @$pb.TagNumber(5)
  $core.bool hasBustOccurred() => $_has(4);
  @$pb.TagNumber(5)
  void clearBustOccurred() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get legWon => $_getSZ(5);
  @$pb.TagNumber(6)
  set legWon($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasLegWon() => $_has(5);
  @$pb.TagNumber(6)
  void clearLegWon() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get matchWon => $_getSZ(6);
  @$pb.TagNumber(7)
  set matchWon($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasMatchWon() => $_has(6);
  @$pb.TagNumber(7)
  void clearMatchWon() => $_clearField(7);

  @$pb.TagNumber(8)
  WebRtcSignal get webrtcSignal => $_getN(7);
  @$pb.TagNumber(8)
  set webrtcSignal(WebRtcSignal value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasWebrtcSignal() => $_has(7);
  @$pb.TagNumber(8)
  void clearWebrtcSignal() => $_clearField(8);
  @$pb.TagNumber(8)
  WebRtcSignal ensureWebrtcSignal() => $_ensure(7);

  @$pb.TagNumber(9)
  HitZoomData get hitZoom => $_getN(8);
  @$pb.TagNumber(9)
  set hitZoom(HitZoomData value) => $_setField(9, value);
  @$pb.TagNumber(9)
  $core.bool hasHitZoom() => $_has(8);
  @$pb.TagNumber(9)
  void clearHitZoom() => $_clearField(9);
  @$pb.TagNumber(9)
  HitZoomData ensureHitZoom() => $_ensure(8);

  @$pb.TagNumber(10)
  $core.String get playerDisconnected => $_getSZ(9);
  @$pb.TagNumber(10)
  set playerDisconnected($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPlayerDisconnected() => $_has(9);
  @$pb.TagNumber(10)
  void clearPlayerDisconnected() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.String get playerReconnected => $_getSZ(10);
  @$pb.TagNumber(11)
  set playerReconnected($core.String value) => $_setString(10, value);
  @$pb.TagNumber(11)
  $core.bool hasPlayerReconnected() => $_has(10);
  @$pb.TagNumber(11)
  void clearPlayerReconnected() => $_clearField(11);

  @$pb.TagNumber(12)
  $fixnum.Int64 get pongTimestampMs => $_getI64(11);
  @$pb.TagNumber(12)
  set pongTimestampMs($fixnum.Int64 value) => $_setInt64(11, value);
  @$pb.TagNumber(12)
  $core.bool hasPongTimestampMs() => $_has(11);
  @$pb.TagNumber(12)
  void clearPongTimestampMs() => $_clearField(12);

  @$pb.TagNumber(13)
  $core.String get errorMessage => $_getSZ(12);
  @$pb.TagNumber(13)
  set errorMessage($core.String value) => $_setString(12, value);
  @$pb.TagNumber(13)
  $core.bool hasErrorMessage() => $_has(12);
  @$pb.TagNumber(13)
  void clearErrorMessage() => $_clearField(13);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
