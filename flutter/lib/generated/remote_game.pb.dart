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
    final result = RegisterRequest._();
    if (username != null) result.username = username;
    if (email != null) result.email = email;
    if (password != null) result.password = password;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  RegisterRequest._();

  factory RegisterRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterRequest()..mergeFromBuffer(data, registry);
  factory RegisterRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      RegisterRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'RegisterRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: RegisterRequest.$_createMessage)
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
  @$core.Deprecated('Use RegisterRequest() / RegisterRequest.new instead')
  static RegisterRequest create() => RegisterRequest._();
  static $pb.GeneratedMessage $_createMessage() => RegisterRequest._();
  @$core.override
  RegisterRequest createEmptyInstance() => RegisterRequest._();
  @$core.pragma('dart2js:noInline')
  static RegisterRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<RegisterRequest>(
          RegisterRequest.$_createMessage);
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
    final result = LoginRequest._();
    if (usernameOrEmail != null) result.usernameOrEmail = usernameOrEmail;
    if (password != null) result.password = password;
    return result;
  }

  LoginRequest._();

  factory LoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoginRequest()..mergeFromBuffer(data, registry);
  factory LoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LoginRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LoginRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: LoginRequest.$_createMessage)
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
  @$core.Deprecated('Use LoginRequest() / LoginRequest.new instead')
  static LoginRequest create() => LoginRequest._();
  static $pb.GeneratedMessage $_createMessage() => LoginRequest._();
  @$core.override
  LoginRequest createEmptyInstance() => LoginRequest._();
  @$core.pragma('dart2js:noInline')
  static LoginRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LoginRequest>(
          LoginRequest.$_createMessage);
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
    final result = FederatedLoginRequest._();
    if (provider != null) result.provider = provider;
    if (idToken != null) result.idToken = idToken;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  FederatedLoginRequest._();

  factory FederatedLoginRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FederatedLoginRequest()..mergeFromBuffer(data, registry);
  factory FederatedLoginRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FederatedLoginRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FederatedLoginRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: FederatedLoginRequest.$_createMessage)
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
  @$core.Deprecated(
      'Use FederatedLoginRequest() / FederatedLoginRequest.new instead')
  static FederatedLoginRequest create() => FederatedLoginRequest._();
  static $pb.GeneratedMessage $_createMessage() => FederatedLoginRequest._();
  @$core.override
  FederatedLoginRequest createEmptyInstance() => FederatedLoginRequest._();
  @$core.pragma('dart2js:noInline')
  static FederatedLoginRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FederatedLoginRequest>(
          FederatedLoginRequest.$_createMessage);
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
    final result = AuthResponse._();
    if (token != null) result.token = token;
    if (profile != null) result.profile = profile;
    return result;
  }

  AuthResponse._();

  factory AuthResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthResponse()..mergeFromBuffer(data, registry);
  factory AuthResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      AuthResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'AuthResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: AuthResponse.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'token')
    ..aOM<PlayerProfile>(2, _omitFieldNames ? '' : 'profile',
        subBuilder: PlayerProfile.$_createMessage)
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
  @$core.Deprecated('Use AuthResponse() / AuthResponse.new instead')
  static AuthResponse create() => AuthResponse._();
  static $pb.GeneratedMessage $_createMessage() => AuthResponse._();
  @$core.override
  AuthResponse createEmptyInstance() => AuthResponse._();
  @$core.pragma('dart2js:noInline')
  static AuthResponse getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<AuthResponse>(
          AuthResponse.$_createMessage);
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
    final result = PlayerProfile._();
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
      PlayerProfile()..mergeFromBuffer(data, registry);
  factory PlayerProfile.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PlayerProfile()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlayerProfile',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: PlayerProfile.$_createMessage)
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
  @$core.Deprecated('Use PlayerProfile() / PlayerProfile.new instead')
  static PlayerProfile create() => PlayerProfile._();
  static $pb.GeneratedMessage $_createMessage() => PlayerProfile._();
  @$core.override
  PlayerProfile createEmptyInstance() => PlayerProfile._();
  @$core.pragma('dart2js:noInline')
  static PlayerProfile getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PlayerProfile>(
          PlayerProfile.$_createMessage);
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
    final result = GetProfileRequest._();
    if (playerId != null) result.playerId = playerId;
    return result;
  }

  GetProfileRequest._();

  factory GetProfileRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileRequest()..mergeFromBuffer(data, registry);
  factory GetProfileRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GetProfileRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GetProfileRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: GetProfileRequest.$_createMessage)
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
  @$core.Deprecated('Use GetProfileRequest() / GetProfileRequest.new instead')
  static GetProfileRequest create() => GetProfileRequest._();
  static $pb.GeneratedMessage $_createMessage() => GetProfileRequest._();
  @$core.override
  GetProfileRequest createEmptyInstance() => GetProfileRequest._();
  @$core.pragma('dart2js:noInline')
  static GetProfileRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<GetProfileRequest>(
          GetProfileRequest.$_createMessage);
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

class GameConfig extends $pb.GeneratedMessage {
  factory GameConfig({
    $core.String? gameMode,
    $core.String? rulesetVersion,
    $core.String? settingsJson,
    $core.String? displayName,
  }) {
    final result = GameConfig._();
    if (gameMode != null) result.gameMode = gameMode;
    if (rulesetVersion != null) result.rulesetVersion = rulesetVersion;
    if (settingsJson != null) result.settingsJson = settingsJson;
    if (displayName != null) result.displayName = displayName;
    return result;
  }

  GameConfig._();

  factory GameConfig.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameConfig()..mergeFromBuffer(data, registry);
  factory GameConfig.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      GameConfig()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'GameConfig',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: GameConfig.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'gameMode')
    ..aOS(2, _omitFieldNames ? '' : 'rulesetVersion')
    ..aOS(3, _omitFieldNames ? '' : 'settingsJson')
    ..aOS(4, _omitFieldNames ? '' : 'displayName')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameConfig clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  GameConfig copyWith(void Function(GameConfig) updates) =>
      super.copyWith((message) => updates(message as GameConfig)) as GameConfig;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use GameConfig() / GameConfig.new instead')
  static GameConfig create() => GameConfig._();
  static $pb.GeneratedMessage $_createMessage() => GameConfig._();
  @$core.override
  GameConfig createEmptyInstance() => GameConfig._();
  @$core.pragma('dart2js:noInline')
  static GameConfig getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<GameConfig>(GameConfig.$_createMessage);
  static GameConfig? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get gameMode => $_getSZ(0);
  @$pb.TagNumber(1)
  set gameMode($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasGameMode() => $_has(0);
  @$pb.TagNumber(1)
  void clearGameMode() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get rulesetVersion => $_getSZ(1);
  @$pb.TagNumber(2)
  set rulesetVersion($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasRulesetVersion() => $_has(1);
  @$pb.TagNumber(2)
  void clearRulesetVersion() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get settingsJson => $_getSZ(2);
  @$pb.TagNumber(3)
  set settingsJson($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSettingsJson() => $_has(2);
  @$pb.TagNumber(3)
  void clearSettingsJson() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get displayName => $_getSZ(3);
  @$pb.TagNumber(4)
  set displayName($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasDisplayName() => $_has(3);
  @$pb.TagNumber(4)
  void clearDisplayName() => $_clearField(4);
}

class CreateLobbyRequest extends $pb.GeneratedMessage {
  factory CreateLobbyRequest({
    GameConfig? config,
  }) {
    final result = CreateLobbyRequest._();
    if (config != null) result.config = config;
    return result;
  }

  CreateLobbyRequest._();

  factory CreateLobbyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLobbyRequest()..mergeFromBuffer(data, registry);
  factory CreateLobbyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      CreateLobbyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'CreateLobbyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: CreateLobbyRequest.$_createMessage)
    ..aOM<GameConfig>(1, _omitFieldNames ? '' : 'config',
        subBuilder: GameConfig.$_createMessage)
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
  @$core.Deprecated('Use CreateLobbyRequest() / CreateLobbyRequest.new instead')
  static CreateLobbyRequest create() => CreateLobbyRequest._();
  static $pb.GeneratedMessage $_createMessage() => CreateLobbyRequest._();
  @$core.override
  CreateLobbyRequest createEmptyInstance() => CreateLobbyRequest._();
  @$core.pragma('dart2js:noInline')
  static CreateLobbyRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<CreateLobbyRequest>(
          CreateLobbyRequest.$_createMessage);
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
    final result = JoinLobbyRequest._();
    if (matchCode != null) result.matchCode = matchCode;
    return result;
  }

  JoinLobbyRequest._();

  factory JoinLobbyRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JoinLobbyRequest()..mergeFromBuffer(data, registry);
  factory JoinLobbyRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      JoinLobbyRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'JoinLobbyRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: JoinLobbyRequest.$_createMessage)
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
  @$core.Deprecated('Use JoinLobbyRequest() / JoinLobbyRequest.new instead')
  static JoinLobbyRequest create() => JoinLobbyRequest._();
  static $pb.GeneratedMessage $_createMessage() => JoinLobbyRequest._();
  @$core.override
  JoinLobbyRequest createEmptyInstance() => JoinLobbyRequest._();
  @$core.pragma('dart2js:noInline')
  static JoinLobbyRequest getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<JoinLobbyRequest>(
          JoinLobbyRequest.$_createMessage);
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
    final result = LobbyParticipant._();
    if (playerId != null) result.playerId = playerId;
    if (displayName != null) result.displayName = displayName;
    if (isReady != null) result.isReady = isReady;
    if (isHost != null) result.isHost = isHost;
    return result;
  }

  LobbyParticipant._();

  factory LobbyParticipant.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LobbyParticipant()..mergeFromBuffer(data, registry);
  factory LobbyParticipant.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LobbyParticipant()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LobbyParticipant',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: LobbyParticipant.$_createMessage)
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
  @$core.Deprecated('Use LobbyParticipant() / LobbyParticipant.new instead')
  static LobbyParticipant create() => LobbyParticipant._();
  static $pb.GeneratedMessage $_createMessage() => LobbyParticipant._();
  @$core.override
  LobbyParticipant createEmptyInstance() => LobbyParticipant._();
  @$core.pragma('dart2js:noInline')
  static LobbyParticipant getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<LobbyParticipant>(
          LobbyParticipant.$_createMessage);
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
    final result = LobbyState._();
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
      LobbyState()..mergeFromBuffer(data, registry);
  factory LobbyState.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      LobbyState()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'LobbyState',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: LobbyState.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'matchCode')
    ..aOM<GameConfig>(2, _omitFieldNames ? '' : 'config',
        subBuilder: GameConfig.$_createMessage)
    ..pPM<LobbyParticipant>(3, _omitFieldNames ? '' : 'participants',
        subBuilder: LobbyParticipant.$_createMessage)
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
  @$core.Deprecated('Use LobbyState() / LobbyState.new instead')
  static LobbyState create() => LobbyState._();
  static $pb.GeneratedMessage $_createMessage() => LobbyState._();
  @$core.override
  LobbyState createEmptyInstance() => LobbyState._();
  @$core.pragma('dart2js:noInline')
  static LobbyState getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<LobbyState>(LobbyState.$_createMessage);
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
    $core.int? scoreValue,
  }) {
    final result = DartThrow._();
    if (slotIndex != null) result.slotIndex = slotIndex;
    if (sector != null) result.sector = sector;
    if (multiplier != null) result.multiplier = multiplier;
    if (coordX != null) result.coordX = coordX;
    if (coordY != null) result.coordY = coordY;
    if (scoreValue != null) result.scoreValue = scoreValue;
    return result;
  }

  DartThrow._();

  factory DartThrow.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DartThrow()..mergeFromBuffer(data, registry);
  factory DartThrow.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      DartThrow()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'DartThrow',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: DartThrow.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'slotIndex')
    ..aI(2, _omitFieldNames ? '' : 'sector')
    ..aI(3, _omitFieldNames ? '' : 'multiplier')
    ..aD(4, _omitFieldNames ? '' : 'coordX')
    ..aD(5, _omitFieldNames ? '' : 'coordY')
    ..aI(6, _omitFieldNames ? '' : 'scoreValue')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DartThrow clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  DartThrow copyWith(void Function(DartThrow) updates) =>
      super.copyWith((message) => updates(message as DartThrow)) as DartThrow;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use DartThrow() / DartThrow.new instead')
  static DartThrow create() => DartThrow._();
  static $pb.GeneratedMessage $_createMessage() => DartThrow._();
  @$core.override
  DartThrow createEmptyInstance() => DartThrow._();
  @$core.pragma('dart2js:noInline')
  static DartThrow getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<DartThrow>(DartThrow.$_createMessage);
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

  @$pb.TagNumber(6)
  $core.int get scoreValue => $_getIZ(5);
  @$pb.TagNumber(6)
  set scoreValue($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasScoreValue() => $_has(5);
  @$pb.TagNumber(6)
  void clearScoreValue() => $_clearField(6);
}

class TurnCommit extends $pb.GeneratedMessage {
  factory TurnCommit({
    $core.int? turnIndex,
    $core.String? playerId,
    $core.Iterable<DartThrow>? throws,
    $core.String? stateHash,
    $core.int? legIndex,
  }) {
    final result = TurnCommit._();
    if (turnIndex != null) result.turnIndex = turnIndex;
    if (playerId != null) result.playerId = playerId;
    if (throws != null) result.throws.addAll(throws);
    if (stateHash != null) result.stateHash = stateHash;
    if (legIndex != null) result.legIndex = legIndex;
    return result;
  }

  TurnCommit._();

  factory TurnCommit.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TurnCommit()..mergeFromBuffer(data, registry);
  factory TurnCommit.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TurnCommit()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TurnCommit',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: TurnCommit.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'turnIndex')
    ..aOS(2, _omitFieldNames ? '' : 'playerId')
    ..pPM<DartThrow>(3, _omitFieldNames ? '' : 'throws',
        subBuilder: DartThrow.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'stateHash')
    ..aI(5, _omitFieldNames ? '' : 'legIndex')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TurnCommit clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TurnCommit copyWith(void Function(TurnCommit) updates) =>
      super.copyWith((message) => updates(message as TurnCommit)) as TurnCommit;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TurnCommit() / TurnCommit.new instead')
  static TurnCommit create() => TurnCommit._();
  static $pb.GeneratedMessage $_createMessage() => TurnCommit._();
  @$core.override
  TurnCommit createEmptyInstance() => TurnCommit._();
  @$core.pragma('dart2js:noInline')
  static TurnCommit getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<TurnCommit>(TurnCommit.$_createMessage);
  static TurnCommit? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get turnIndex => $_getIZ(0);
  @$pb.TagNumber(1)
  set turnIndex($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTurnIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearTurnIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get playerId => $_getSZ(1);
  @$pb.TagNumber(2)
  set playerId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlayerId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlayerId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<DartThrow> get throws => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get stateHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set stateHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStateHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearStateHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get legIndex => $_getIZ(4);
  @$pb.TagNumber(5)
  set legIndex($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLegIndex() => $_has(4);
  @$pb.TagNumber(5)
  void clearLegIndex() => $_clearField(5);
}

class TurnBroadcast extends $pb.GeneratedMessage {
  factory TurnBroadcast({
    $core.int? turnIndex,
    $core.String? playerId,
    $core.Iterable<DartThrow>? throws,
    $core.String? stateHash,
    $core.int? legIndex,
    $fixnum.Int64? timestampMs,
  }) {
    final result = TurnBroadcast._();
    if (turnIndex != null) result.turnIndex = turnIndex;
    if (playerId != null) result.playerId = playerId;
    if (throws != null) result.throws.addAll(throws);
    if (stateHash != null) result.stateHash = stateHash;
    if (legIndex != null) result.legIndex = legIndex;
    if (timestampMs != null) result.timestampMs = timestampMs;
    return result;
  }

  TurnBroadcast._();

  factory TurnBroadcast.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TurnBroadcast()..mergeFromBuffer(data, registry);
  factory TurnBroadcast.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      TurnBroadcast()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'TurnBroadcast',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: TurnBroadcast.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'turnIndex')
    ..aOS(2, _omitFieldNames ? '' : 'playerId')
    ..pPM<DartThrow>(3, _omitFieldNames ? '' : 'throws',
        subBuilder: DartThrow.$_createMessage)
    ..aOS(4, _omitFieldNames ? '' : 'stateHash')
    ..aI(5, _omitFieldNames ? '' : 'legIndex')
    ..aInt64(6, _omitFieldNames ? '' : 'timestampMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TurnBroadcast clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  TurnBroadcast copyWith(void Function(TurnBroadcast) updates) =>
      super.copyWith((message) => updates(message as TurnBroadcast))
          as TurnBroadcast;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use TurnBroadcast() / TurnBroadcast.new instead')
  static TurnBroadcast create() => TurnBroadcast._();
  static $pb.GeneratedMessage $_createMessage() => TurnBroadcast._();
  @$core.override
  TurnBroadcast createEmptyInstance() => TurnBroadcast._();
  @$core.pragma('dart2js:noInline')
  static TurnBroadcast getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<TurnBroadcast>(
          TurnBroadcast.$_createMessage);
  static TurnBroadcast? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get turnIndex => $_getIZ(0);
  @$pb.TagNumber(1)
  set turnIndex($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTurnIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearTurnIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get playerId => $_getSZ(1);
  @$pb.TagNumber(2)
  set playerId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPlayerId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPlayerId() => $_clearField(2);

  @$pb.TagNumber(3)
  $pb.PbList<DartThrow> get throws => $_getList(2);

  @$pb.TagNumber(4)
  $core.String get stateHash => $_getSZ(3);
  @$pb.TagNumber(4)
  set stateHash($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasStateHash() => $_has(3);
  @$pb.TagNumber(4)
  void clearStateHash() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get legIndex => $_getIZ(4);
  @$pb.TagNumber(5)
  set legIndex($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasLegIndex() => $_has(4);
  @$pb.TagNumber(5)
  void clearLegIndex() => $_clearField(5);

  @$pb.TagNumber(6)
  $fixnum.Int64 get timestampMs => $_getI64(5);
  @$pb.TagNumber(6)
  set timestampMs($fixnum.Int64 value) => $_setInt64(5, value);
  @$pb.TagNumber(6)
  $core.bool hasTimestampMs() => $_has(5);
  @$pb.TagNumber(6)
  void clearTimestampMs() => $_clearField(6);
}

class HostRecoverySnapshot extends $pb.GeneratedMessage {
  factory HostRecoverySnapshot({
    $core.int? turnIndex,
    $core.String? stateJson,
    $core.String? stateHash,
  }) {
    final result = HostRecoverySnapshot._();
    if (turnIndex != null) result.turnIndex = turnIndex;
    if (stateJson != null) result.stateJson = stateJson;
    if (stateHash != null) result.stateHash = stateHash;
    return result;
  }

  HostRecoverySnapshot._();

  factory HostRecoverySnapshot.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostRecoverySnapshot()..mergeFromBuffer(data, registry);
  factory HostRecoverySnapshot.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HostRecoverySnapshot()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HostRecoverySnapshot',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: HostRecoverySnapshot.$_createMessage)
    ..aI(1, _omitFieldNames ? '' : 'turnIndex')
    ..aOS(2, _omitFieldNames ? '' : 'stateJson')
    ..aOS(3, _omitFieldNames ? '' : 'stateHash')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostRecoverySnapshot clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  HostRecoverySnapshot copyWith(void Function(HostRecoverySnapshot) updates) =>
      super.copyWith((message) => updates(message as HostRecoverySnapshot))
          as HostRecoverySnapshot;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated(
      'Use HostRecoverySnapshot() / HostRecoverySnapshot.new instead')
  static HostRecoverySnapshot create() => HostRecoverySnapshot._();
  static $pb.GeneratedMessage $_createMessage() => HostRecoverySnapshot._();
  @$core.override
  HostRecoverySnapshot createEmptyInstance() => HostRecoverySnapshot._();
  @$core.pragma('dart2js:noInline')
  static HostRecoverySnapshot getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<HostRecoverySnapshot>(
          HostRecoverySnapshot.$_createMessage);
  static HostRecoverySnapshot? _defaultInstance;

  @$pb.TagNumber(1)
  $core.int get turnIndex => $_getIZ(0);
  @$pb.TagNumber(1)
  set turnIndex($core.int value) => $_setSignedInt32(0, value);
  @$pb.TagNumber(1)
  $core.bool hasTurnIndex() => $_has(0);
  @$pb.TagNumber(1)
  void clearTurnIndex() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get stateJson => $_getSZ(1);
  @$pb.TagNumber(2)
  set stateJson($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasStateJson() => $_has(1);
  @$pb.TagNumber(2)
  void clearStateJson() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get stateHash => $_getSZ(2);
  @$pb.TagNumber(3)
  set stateHash($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasStateHash() => $_has(2);
  @$pb.TagNumber(3)
  void clearStateHash() => $_clearField(3);
}

class PlayerMatchStats extends $pb.GeneratedMessage {
  factory PlayerMatchStats({
    $core.String? playerId,
    $core.double? average,
    $core.double? firstNineAverage,
    $core.double? checkoutPercentage,
    $core.int? plus60,
    $core.int? plus80,
    $core.int? plus100,
    $core.int? plus140,
    $core.int? plus180,
    $fixnum.Int64? totalPoints,
    $core.int? totalThrows,
    $core.String? statsJson,
  }) {
    final result = PlayerMatchStats._();
    if (playerId != null) result.playerId = playerId;
    if (average != null) result.average = average;
    if (firstNineAverage != null) result.firstNineAverage = firstNineAverage;
    if (checkoutPercentage != null)
      result.checkoutPercentage = checkoutPercentage;
    if (plus60 != null) result.plus60 = plus60;
    if (plus80 != null) result.plus80 = plus80;
    if (plus100 != null) result.plus100 = plus100;
    if (plus140 != null) result.plus140 = plus140;
    if (plus180 != null) result.plus180 = plus180;
    if (totalPoints != null) result.totalPoints = totalPoints;
    if (totalThrows != null) result.totalThrows = totalThrows;
    if (statsJson != null) result.statsJson = statsJson;
    return result;
  }

  PlayerMatchStats._();

  factory PlayerMatchStats.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PlayerMatchStats()..mergeFromBuffer(data, registry);
  factory PlayerMatchStats.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      PlayerMatchStats()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PlayerMatchStats',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: PlayerMatchStats.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'playerId')
    ..aD(2, _omitFieldNames ? '' : 'average', fieldType: $pb.PbFieldType.OF)
    ..aD(3, _omitFieldNames ? '' : 'firstNineAverage',
        fieldType: $pb.PbFieldType.OF)
    ..aD(4, _omitFieldNames ? '' : 'checkoutPercentage',
        fieldType: $pb.PbFieldType.OF)
    ..aI(5, _omitFieldNames ? '' : 'plus60', protoName: 'plus_60')
    ..aI(6, _omitFieldNames ? '' : 'plus80', protoName: 'plus_80')
    ..aI(7, _omitFieldNames ? '' : 'plus100', protoName: 'plus_100')
    ..aI(8, _omitFieldNames ? '' : 'plus140', protoName: 'plus_140')
    ..aI(9, _omitFieldNames ? '' : 'plus180', protoName: 'plus_180')
    ..aInt64(10, _omitFieldNames ? '' : 'totalPoints')
    ..aI(11, _omitFieldNames ? '' : 'totalThrows')
    ..aOS(12, _omitFieldNames ? '' : 'statsJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayerMatchStats clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PlayerMatchStats copyWith(void Function(PlayerMatchStats) updates) =>
      super.copyWith((message) => updates(message as PlayerMatchStats))
          as PlayerMatchStats;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use PlayerMatchStats() / PlayerMatchStats.new instead')
  static PlayerMatchStats create() => PlayerMatchStats._();
  static $pb.GeneratedMessage $_createMessage() => PlayerMatchStats._();
  @$core.override
  PlayerMatchStats createEmptyInstance() => PlayerMatchStats._();
  @$core.pragma('dart2js:noInline')
  static PlayerMatchStats getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<PlayerMatchStats>(
          PlayerMatchStats.$_createMessage);
  static PlayerMatchStats? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get playerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set playerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.double get average => $_getN(1);
  @$pb.TagNumber(2)
  set average($core.double value) => $_setFloat(1, value);
  @$pb.TagNumber(2)
  $core.bool hasAverage() => $_has(1);
  @$pb.TagNumber(2)
  void clearAverage() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.double get firstNineAverage => $_getN(2);
  @$pb.TagNumber(3)
  set firstNineAverage($core.double value) => $_setFloat(2, value);
  @$pb.TagNumber(3)
  $core.bool hasFirstNineAverage() => $_has(2);
  @$pb.TagNumber(3)
  void clearFirstNineAverage() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.double get checkoutPercentage => $_getN(3);
  @$pb.TagNumber(4)
  set checkoutPercentage($core.double value) => $_setFloat(3, value);
  @$pb.TagNumber(4)
  $core.bool hasCheckoutPercentage() => $_has(3);
  @$pb.TagNumber(4)
  void clearCheckoutPercentage() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.int get plus60 => $_getIZ(4);
  @$pb.TagNumber(5)
  set plus60($core.int value) => $_setSignedInt32(4, value);
  @$pb.TagNumber(5)
  $core.bool hasPlus60() => $_has(4);
  @$pb.TagNumber(5)
  void clearPlus60() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.int get plus80 => $_getIZ(5);
  @$pb.TagNumber(6)
  set plus80($core.int value) => $_setSignedInt32(5, value);
  @$pb.TagNumber(6)
  $core.bool hasPlus80() => $_has(5);
  @$pb.TagNumber(6)
  void clearPlus80() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.int get plus100 => $_getIZ(6);
  @$pb.TagNumber(7)
  set plus100($core.int value) => $_setSignedInt32(6, value);
  @$pb.TagNumber(7)
  $core.bool hasPlus100() => $_has(6);
  @$pb.TagNumber(7)
  void clearPlus100() => $_clearField(7);

  @$pb.TagNumber(8)
  $core.int get plus140 => $_getIZ(7);
  @$pb.TagNumber(8)
  set plus140($core.int value) => $_setSignedInt32(7, value);
  @$pb.TagNumber(8)
  $core.bool hasPlus140() => $_has(7);
  @$pb.TagNumber(8)
  void clearPlus140() => $_clearField(8);

  @$pb.TagNumber(9)
  $core.int get plus180 => $_getIZ(8);
  @$pb.TagNumber(9)
  set plus180($core.int value) => $_setSignedInt32(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPlus180() => $_has(8);
  @$pb.TagNumber(9)
  void clearPlus180() => $_clearField(9);

  @$pb.TagNumber(10)
  $fixnum.Int64 get totalPoints => $_getI64(9);
  @$pb.TagNumber(10)
  set totalPoints($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasTotalPoints() => $_has(9);
  @$pb.TagNumber(10)
  void clearTotalPoints() => $_clearField(10);

  @$pb.TagNumber(11)
  $core.int get totalThrows => $_getIZ(10);
  @$pb.TagNumber(11)
  set totalThrows($core.int value) => $_setSignedInt32(10, value);
  @$pb.TagNumber(11)
  $core.bool hasTotalThrows() => $_has(10);
  @$pb.TagNumber(11)
  void clearTotalThrows() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get statsJson => $_getSZ(11);
  @$pb.TagNumber(12)
  set statsJson($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasStatsJson() => $_has(11);
  @$pb.TagNumber(12)
  void clearStatsJson() => $_clearField(12);
}

class FinishMatchRequest extends $pb.GeneratedMessage {
  factory FinishMatchRequest({
    $core.String? winnerPlayerId,
    $core.Iterable<PlayerMatchStats>? playerStats,
    $core.String? matchSummaryJson,
  }) {
    final result = FinishMatchRequest._();
    if (winnerPlayerId != null) result.winnerPlayerId = winnerPlayerId;
    if (playerStats != null) result.playerStats.addAll(playerStats);
    if (matchSummaryJson != null) result.matchSummaryJson = matchSummaryJson;
    return result;
  }

  FinishMatchRequest._();

  factory FinishMatchRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FinishMatchRequest()..mergeFromBuffer(data, registry);
  factory FinishMatchRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      FinishMatchRequest()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'FinishMatchRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: FinishMatchRequest.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'winnerPlayerId')
    ..pPM<PlayerMatchStats>(2, _omitFieldNames ? '' : 'playerStats',
        subBuilder: PlayerMatchStats.$_createMessage)
    ..aOS(3, _omitFieldNames ? '' : 'matchSummaryJson')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinishMatchRequest clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  FinishMatchRequest copyWith(void Function(FinishMatchRequest) updates) =>
      super.copyWith((message) => updates(message as FinishMatchRequest))
          as FinishMatchRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use FinishMatchRequest() / FinishMatchRequest.new instead')
  static FinishMatchRequest create() => FinishMatchRequest._();
  static $pb.GeneratedMessage $_createMessage() => FinishMatchRequest._();
  @$core.override
  FinishMatchRequest createEmptyInstance() => FinishMatchRequest._();
  @$core.pragma('dart2js:noInline')
  static FinishMatchRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<FinishMatchRequest>(
          FinishMatchRequest.$_createMessage);
  static FinishMatchRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get winnerPlayerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set winnerPlayerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWinnerPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearWinnerPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<PlayerMatchStats> get playerStats => $_getList(1);

  @$pb.TagNumber(3)
  $core.String get matchSummaryJson => $_getSZ(2);
  @$pb.TagNumber(3)
  set matchSummaryJson($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasMatchSummaryJson() => $_has(2);
  @$pb.TagNumber(3)
  void clearMatchSummaryJson() => $_clearField(3);
}

class MatchFinishedEvent extends $pb.GeneratedMessage {
  factory MatchFinishedEvent({
    $core.String? winnerPlayerId,
    $core.Iterable<PlayerMatchStats>? playerStats,
  }) {
    final result = MatchFinishedEvent._();
    if (winnerPlayerId != null) result.winnerPlayerId = winnerPlayerId;
    if (playerStats != null) result.playerStats.addAll(playerStats);
    return result;
  }

  MatchFinishedEvent._();

  factory MatchFinishedEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MatchFinishedEvent()..mergeFromBuffer(data, registry);
  factory MatchFinishedEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      MatchFinishedEvent()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'MatchFinishedEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: MatchFinishedEvent.$_createMessage)
    ..aOS(1, _omitFieldNames ? '' : 'winnerPlayerId')
    ..pPM<PlayerMatchStats>(2, _omitFieldNames ? '' : 'playerStats',
        subBuilder: PlayerMatchStats.$_createMessage)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchFinishedEvent clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  MatchFinishedEvent copyWith(void Function(MatchFinishedEvent) updates) =>
      super.copyWith((message) => updates(message as MatchFinishedEvent))
          as MatchFinishedEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core.Deprecated('Use MatchFinishedEvent() / MatchFinishedEvent.new instead')
  static MatchFinishedEvent create() => MatchFinishedEvent._();
  static $pb.GeneratedMessage $_createMessage() => MatchFinishedEvent._();
  @$core.override
  MatchFinishedEvent createEmptyInstance() => MatchFinishedEvent._();
  @$core.pragma('dart2js:noInline')
  static MatchFinishedEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<MatchFinishedEvent>(
          MatchFinishedEvent.$_createMessage);
  static MatchFinishedEvent? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get winnerPlayerId => $_getSZ(0);
  @$pb.TagNumber(1)
  set winnerPlayerId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasWinnerPlayerId() => $_has(0);
  @$pb.TagNumber(1)
  void clearWinnerPlayerId() => $_clearField(1);

  @$pb.TagNumber(2)
  $pb.PbList<PlayerMatchStats> get playerStats => $_getList(1);
}

class ReplayTurnsResponse extends $pb.GeneratedMessage {
  factory ReplayTurnsResponse({
    GameConfig? config,
    $core.Iterable<TurnBroadcast>? turns,
    $core.Iterable<$core.String>? playerIds,
  }) {
    final result = ReplayTurnsResponse._();
    if (config != null) result.config = config;
    if (turns != null) result.turns.addAll(turns);
    if (playerIds != null) result.playerIds.addAll(playerIds);
    return result;
  }

  ReplayTurnsResponse._();

  factory ReplayTurnsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReplayTurnsResponse()..mergeFromBuffer(data, registry);
  factory ReplayTurnsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ReplayTurnsResponse()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ReplayTurnsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: ReplayTurnsResponse.$_createMessage)
    ..aOM<GameConfig>(1, _omitFieldNames ? '' : 'config',
        subBuilder: GameConfig.$_createMessage)
    ..pPM<TurnBroadcast>(2, _omitFieldNames ? '' : 'turns',
        subBuilder: TurnBroadcast.$_createMessage)
    ..pPS(3, _omitFieldNames ? '' : 'playerIds')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplayTurnsResponse clone() => deepCopy();
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ReplayTurnsResponse copyWith(void Function(ReplayTurnsResponse) updates) =>
      super.copyWith((message) => updates(message as ReplayTurnsResponse))
          as ReplayTurnsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  @$core
      .Deprecated('Use ReplayTurnsResponse() / ReplayTurnsResponse.new instead')
  static ReplayTurnsResponse create() => ReplayTurnsResponse._();
  static $pb.GeneratedMessage $_createMessage() => ReplayTurnsResponse._();
  @$core.override
  ReplayTurnsResponse createEmptyInstance() => ReplayTurnsResponse._();
  @$core.pragma('dart2js:noInline')
  static ReplayTurnsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ReplayTurnsResponse>(
          ReplayTurnsResponse.$_createMessage);
  static ReplayTurnsResponse? _defaultInstance;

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

  @$pb.TagNumber(2)
  $pb.PbList<TurnBroadcast> get turns => $_getList(1);

  @$pb.TagNumber(3)
  $pb.PbList<$core.String> get playerIds => $_getList(2);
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
    final result = WebRtcSignal._();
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
      WebRtcSignal()..mergeFromBuffer(data, registry);
  factory WebRtcSignal.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      WebRtcSignal()..mergeFromJson(json, registry);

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
      createEmptyInstance: WebRtcSignal.$_createMessage)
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
  @$core.Deprecated('Use WebRtcSignal() / WebRtcSignal.new instead')
  static WebRtcSignal create() => WebRtcSignal._();
  static $pb.GeneratedMessage $_createMessage() => WebRtcSignal._();
  @$core.override
  WebRtcSignal createEmptyInstance() => WebRtcSignal._();
  @$core.pragma('dart2js:noInline')
  static WebRtcSignal getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<WebRtcSignal>(
          WebRtcSignal.$_createMessage);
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
    final result = HitZoomData._();
    if (sector != null) result.sector = sector;
    if (slotIndex != null) result.slotIndex = slotIndex;
    if (imageJpeg != null) result.imageJpeg = imageJpeg;
    return result;
  }

  HitZoomData._();

  factory HitZoomData.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HitZoomData()..mergeFromBuffer(data, registry);
  factory HitZoomData.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      HitZoomData()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'HitZoomData',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: HitZoomData.$_createMessage)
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
  @$core.Deprecated('Use HitZoomData() / HitZoomData.new instead')
  static HitZoomData create() => HitZoomData._();
  static $pb.GeneratedMessage $_createMessage() => HitZoomData._();
  @$core.override
  HitZoomData createEmptyInstance() => HitZoomData._();
  @$core.pragma('dart2js:noInline')
  static HitZoomData getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<HitZoomData>(
          HitZoomData.$_createMessage);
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
  recoverySnapshot,
  finishMatch,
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
    TurnCommit? commitTurn,
    HostRecoverySnapshot? recoverySnapshot,
    FinishMatchRequest? finishMatch,
    WebRtcSignal? webrtcSignal,
    HitZoomData? hitZoom,
    $fixnum.Int64? pingTimestampMs,
  }) {
    final result = ClientMatchEvent._();
    if (matchId != null) result.matchId = matchId;
    if (joinToken != null) result.joinToken = joinToken;
    if (stageThrow != null) result.stageThrow = stageThrow;
    if (clearSlot != null) result.clearSlot = clearSlot;
    if (commitTurn != null) result.commitTurn = commitTurn;
    if (recoverySnapshot != null) result.recoverySnapshot = recoverySnapshot;
    if (finishMatch != null) result.finishMatch = finishMatch;
    if (webrtcSignal != null) result.webrtcSignal = webrtcSignal;
    if (hitZoom != null) result.hitZoom = hitZoom;
    if (pingTimestampMs != null) result.pingTimestampMs = pingTimestampMs;
    return result;
  }

  ClientMatchEvent._();

  factory ClientMatchEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClientMatchEvent()..mergeFromBuffer(data, registry);
  factory ClientMatchEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ClientMatchEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ClientMatchEvent_Event>
      _ClientMatchEvent_EventByTag = {
    2: ClientMatchEvent_Event.joinToken,
    3: ClientMatchEvent_Event.stageThrow,
    4: ClientMatchEvent_Event.clearSlot,
    5: ClientMatchEvent_Event.commitTurn,
    6: ClientMatchEvent_Event.recoverySnapshot,
    7: ClientMatchEvent_Event.finishMatch,
    8: ClientMatchEvent_Event.webrtcSignal,
    9: ClientMatchEvent_Event.hitZoom,
    10: ClientMatchEvent_Event.pingTimestampMs,
    0: ClientMatchEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ClientMatchEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: ClientMatchEvent.$_createMessage)
    ..oo(0, [2, 3, 4, 5, 6, 7, 8, 9, 10])
    ..aOS(1, _omitFieldNames ? '' : 'matchId')
    ..aOS(2, _omitFieldNames ? '' : 'joinToken')
    ..aOM<DartThrow>(3, _omitFieldNames ? '' : 'stageThrow',
        subBuilder: DartThrow.$_createMessage)
    ..aI(4, _omitFieldNames ? '' : 'clearSlot')
    ..aOM<TurnCommit>(5, _omitFieldNames ? '' : 'commitTurn',
        subBuilder: TurnCommit.$_createMessage)
    ..aOM<HostRecoverySnapshot>(6, _omitFieldNames ? '' : 'recoverySnapshot',
        subBuilder: HostRecoverySnapshot.$_createMessage)
    ..aOM<FinishMatchRequest>(7, _omitFieldNames ? '' : 'finishMatch',
        subBuilder: FinishMatchRequest.$_createMessage)
    ..aOM<WebRtcSignal>(8, _omitFieldNames ? '' : 'webrtcSignal',
        subBuilder: WebRtcSignal.$_createMessage)
    ..aOM<HitZoomData>(9, _omitFieldNames ? '' : 'hitZoom',
        subBuilder: HitZoomData.$_createMessage)
    ..aInt64(10, _omitFieldNames ? '' : 'pingTimestampMs')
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
  @$core.Deprecated('Use ClientMatchEvent() / ClientMatchEvent.new instead')
  static ClientMatchEvent create() => ClientMatchEvent._();
  static $pb.GeneratedMessage $_createMessage() => ClientMatchEvent._();
  @$core.override
  ClientMatchEvent createEmptyInstance() => ClientMatchEvent._();
  @$core.pragma('dart2js:noInline')
  static ClientMatchEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ClientMatchEvent>(
          ClientMatchEvent.$_createMessage);
  static ClientMatchEvent? _defaultInstance;

  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
  ClientMatchEvent_Event whichEvent() =>
      _ClientMatchEvent_EventByTag[$_whichOneof(0)]!;
  @$pb.TagNumber(2)
  @$pb.TagNumber(3)
  @$pb.TagNumber(4)
  @$pb.TagNumber(5)
  @$pb.TagNumber(6)
  @$pb.TagNumber(7)
  @$pb.TagNumber(8)
  @$pb.TagNumber(9)
  @$pb.TagNumber(10)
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
  TurnCommit get commitTurn => $_getN(4);
  @$pb.TagNumber(5)
  set commitTurn(TurnCommit value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasCommitTurn() => $_has(4);
  @$pb.TagNumber(5)
  void clearCommitTurn() => $_clearField(5);
  @$pb.TagNumber(5)
  TurnCommit ensureCommitTurn() => $_ensure(4);

  @$pb.TagNumber(6)
  HostRecoverySnapshot get recoverySnapshot => $_getN(5);
  @$pb.TagNumber(6)
  set recoverySnapshot(HostRecoverySnapshot value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasRecoverySnapshot() => $_has(5);
  @$pb.TagNumber(6)
  void clearRecoverySnapshot() => $_clearField(6);
  @$pb.TagNumber(6)
  HostRecoverySnapshot ensureRecoverySnapshot() => $_ensure(5);

  @$pb.TagNumber(7)
  FinishMatchRequest get finishMatch => $_getN(6);
  @$pb.TagNumber(7)
  set finishMatch(FinishMatchRequest value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasFinishMatch() => $_has(6);
  @$pb.TagNumber(7)
  void clearFinishMatch() => $_clearField(7);
  @$pb.TagNumber(7)
  FinishMatchRequest ensureFinishMatch() => $_ensure(6);

  /// P2P Signaling & Media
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

  /// Keep-alive
  @$pb.TagNumber(10)
  $fixnum.Int64 get pingTimestampMs => $_getI64(9);
  @$pb.TagNumber(10)
  set pingTimestampMs($fixnum.Int64 value) => $_setInt64(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPingTimestampMs() => $_has(9);
  @$pb.TagNumber(10)
  void clearPingTimestampMs() => $_clearField(10);
}

enum ServerMatchEvent_Event {
  replayTurns,
  throwStaged,
  slotCleared,
  turnCommitted,
  recoverySnapshot,
  matchFinished,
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
    ReplayTurnsResponse? replayTurns,
    DartThrow? throwStaged,
    $core.int? slotCleared,
    TurnBroadcast? turnCommitted,
    HostRecoverySnapshot? recoverySnapshot,
    MatchFinishedEvent? matchFinished,
    WebRtcSignal? webrtcSignal,
    HitZoomData? hitZoom,
    $core.String? playerDisconnected,
    $core.String? playerReconnected,
    $fixnum.Int64? pongTimestampMs,
    $core.String? errorMessage,
  }) {
    final result = ServerMatchEvent._();
    if (replayTurns != null) result.replayTurns = replayTurns;
    if (throwStaged != null) result.throwStaged = throwStaged;
    if (slotCleared != null) result.slotCleared = slotCleared;
    if (turnCommitted != null) result.turnCommitted = turnCommitted;
    if (recoverySnapshot != null) result.recoverySnapshot = recoverySnapshot;
    if (matchFinished != null) result.matchFinished = matchFinished;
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
      ServerMatchEvent()..mergeFromBuffer(data, registry);
  factory ServerMatchEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      ServerMatchEvent()..mergeFromJson(json, registry);

  static const $core.Map<$core.int, ServerMatchEvent_Event>
      _ServerMatchEvent_EventByTag = {
    1: ServerMatchEvent_Event.replayTurns,
    2: ServerMatchEvent_Event.throwStaged,
    3: ServerMatchEvent_Event.slotCleared,
    4: ServerMatchEvent_Event.turnCommitted,
    5: ServerMatchEvent_Event.recoverySnapshot,
    6: ServerMatchEvent_Event.matchFinished,
    7: ServerMatchEvent_Event.webrtcSignal,
    8: ServerMatchEvent_Event.hitZoom,
    9: ServerMatchEvent_Event.playerDisconnected,
    10: ServerMatchEvent_Event.playerReconnected,
    11: ServerMatchEvent_Event.pongTimestampMs,
    12: ServerMatchEvent_Event.errorMessage,
    0: ServerMatchEvent_Event.notSet
  };
  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ServerMatchEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'app.henrix.treble.remote'),
      createEmptyInstance: ServerMatchEvent.$_createMessage)
    ..oo(0, [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
    ..aOM<ReplayTurnsResponse>(1, _omitFieldNames ? '' : 'replayTurns',
        subBuilder: ReplayTurnsResponse.$_createMessage)
    ..aOM<DartThrow>(2, _omitFieldNames ? '' : 'throwStaged',
        subBuilder: DartThrow.$_createMessage)
    ..aI(3, _omitFieldNames ? '' : 'slotCleared')
    ..aOM<TurnBroadcast>(4, _omitFieldNames ? '' : 'turnCommitted',
        subBuilder: TurnBroadcast.$_createMessage)
    ..aOM<HostRecoverySnapshot>(5, _omitFieldNames ? '' : 'recoverySnapshot',
        subBuilder: HostRecoverySnapshot.$_createMessage)
    ..aOM<MatchFinishedEvent>(6, _omitFieldNames ? '' : 'matchFinished',
        subBuilder: MatchFinishedEvent.$_createMessage)
    ..aOM<WebRtcSignal>(7, _omitFieldNames ? '' : 'webrtcSignal',
        subBuilder: WebRtcSignal.$_createMessage)
    ..aOM<HitZoomData>(8, _omitFieldNames ? '' : 'hitZoom',
        subBuilder: HitZoomData.$_createMessage)
    ..aOS(9, _omitFieldNames ? '' : 'playerDisconnected')
    ..aOS(10, _omitFieldNames ? '' : 'playerReconnected')
    ..aInt64(11, _omitFieldNames ? '' : 'pongTimestampMs')
    ..aOS(12, _omitFieldNames ? '' : 'errorMessage')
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
  @$core.Deprecated('Use ServerMatchEvent() / ServerMatchEvent.new instead')
  static ServerMatchEvent create() => ServerMatchEvent._();
  static $pb.GeneratedMessage $_createMessage() => ServerMatchEvent._();
  @$core.override
  ServerMatchEvent createEmptyInstance() => ServerMatchEvent._();
  @$core.pragma('dart2js:noInline')
  static ServerMatchEvent getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<ServerMatchEvent>(
          ServerMatchEvent.$_createMessage);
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
  void clearEvent() => $_clearField($_whichOneof(0));

  @$pb.TagNumber(1)
  ReplayTurnsResponse get replayTurns => $_getN(0);
  @$pb.TagNumber(1)
  set replayTurns(ReplayTurnsResponse value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasReplayTurns() => $_has(0);
  @$pb.TagNumber(1)
  void clearReplayTurns() => $_clearField(1);
  @$pb.TagNumber(1)
  ReplayTurnsResponse ensureReplayTurns() => $_ensure(0);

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
  TurnBroadcast get turnCommitted => $_getN(3);
  @$pb.TagNumber(4)
  set turnCommitted(TurnBroadcast value) => $_setField(4, value);
  @$pb.TagNumber(4)
  $core.bool hasTurnCommitted() => $_has(3);
  @$pb.TagNumber(4)
  void clearTurnCommitted() => $_clearField(4);
  @$pb.TagNumber(4)
  TurnBroadcast ensureTurnCommitted() => $_ensure(3);

  @$pb.TagNumber(5)
  HostRecoverySnapshot get recoverySnapshot => $_getN(4);
  @$pb.TagNumber(5)
  set recoverySnapshot(HostRecoverySnapshot value) => $_setField(5, value);
  @$pb.TagNumber(5)
  $core.bool hasRecoverySnapshot() => $_has(4);
  @$pb.TagNumber(5)
  void clearRecoverySnapshot() => $_clearField(5);
  @$pb.TagNumber(5)
  HostRecoverySnapshot ensureRecoverySnapshot() => $_ensure(4);

  @$pb.TagNumber(6)
  MatchFinishedEvent get matchFinished => $_getN(5);
  @$pb.TagNumber(6)
  set matchFinished(MatchFinishedEvent value) => $_setField(6, value);
  @$pb.TagNumber(6)
  $core.bool hasMatchFinished() => $_has(5);
  @$pb.TagNumber(6)
  void clearMatchFinished() => $_clearField(6);
  @$pb.TagNumber(6)
  MatchFinishedEvent ensureMatchFinished() => $_ensure(5);

  @$pb.TagNumber(7)
  WebRtcSignal get webrtcSignal => $_getN(6);
  @$pb.TagNumber(7)
  set webrtcSignal(WebRtcSignal value) => $_setField(7, value);
  @$pb.TagNumber(7)
  $core.bool hasWebrtcSignal() => $_has(6);
  @$pb.TagNumber(7)
  void clearWebrtcSignal() => $_clearField(7);
  @$pb.TagNumber(7)
  WebRtcSignal ensureWebrtcSignal() => $_ensure(6);

  @$pb.TagNumber(8)
  HitZoomData get hitZoom => $_getN(7);
  @$pb.TagNumber(8)
  set hitZoom(HitZoomData value) => $_setField(8, value);
  @$pb.TagNumber(8)
  $core.bool hasHitZoom() => $_has(7);
  @$pb.TagNumber(8)
  void clearHitZoom() => $_clearField(8);
  @$pb.TagNumber(8)
  HitZoomData ensureHitZoom() => $_ensure(7);

  @$pb.TagNumber(9)
  $core.String get playerDisconnected => $_getSZ(8);
  @$pb.TagNumber(9)
  set playerDisconnected($core.String value) => $_setString(8, value);
  @$pb.TagNumber(9)
  $core.bool hasPlayerDisconnected() => $_has(8);
  @$pb.TagNumber(9)
  void clearPlayerDisconnected() => $_clearField(9);

  @$pb.TagNumber(10)
  $core.String get playerReconnected => $_getSZ(9);
  @$pb.TagNumber(10)
  set playerReconnected($core.String value) => $_setString(9, value);
  @$pb.TagNumber(10)
  $core.bool hasPlayerReconnected() => $_has(9);
  @$pb.TagNumber(10)
  void clearPlayerReconnected() => $_clearField(10);

  @$pb.TagNumber(11)
  $fixnum.Int64 get pongTimestampMs => $_getI64(10);
  @$pb.TagNumber(11)
  set pongTimestampMs($fixnum.Int64 value) => $_setInt64(10, value);
  @$pb.TagNumber(11)
  $core.bool hasPongTimestampMs() => $_has(10);
  @$pb.TagNumber(11)
  void clearPongTimestampMs() => $_clearField(11);

  @$pb.TagNumber(12)
  $core.String get errorMessage => $_getSZ(11);
  @$pb.TagNumber(12)
  set errorMessage($core.String value) => $_setString(11, value);
  @$pb.TagNumber(12)
  $core.bool hasErrorMessage() => $_has(11);
  @$pb.TagNumber(12)
  void clearErrorMessage() => $_clearField(12);
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
