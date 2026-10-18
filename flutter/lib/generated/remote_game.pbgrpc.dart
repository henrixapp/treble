// This is a generated file - do not edit.
//
// Generated from remote_game.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:grpc/service_api.dart' as $grpc;
import 'package:protobuf/protobuf.dart' as $pb;

import 'remote_game.pb.dart' as $0;

export 'remote_game.pb.dart';

@$pb.GrpcServiceName('app.henrix.treble.remote.RemoteGameService')
class RemoteGameServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  RemoteGameServiceClient(super.channel, {super.options, super.interceptors});

  /// Authentication & Profile
  $grpc.ResponseFuture<$0.AuthResponse> register(
    $0.RegisterRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$register, request, options: options);
  }

  $grpc.ResponseFuture<$0.AuthResponse> login(
    $0.LoginRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$login, request, options: options);
  }

  $grpc.ResponseFuture<$0.AuthResponse> federatedLogin(
    $0.FederatedLoginRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$federatedLogin, request, options: options);
  }

  $grpc.ResponseFuture<$0.PlayerProfile> getProfile(
    $0.GetProfileRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getProfile, request, options: options);
  }

  /// Lobby Management & Streaming
  $grpc.ResponseFuture<$0.LobbyState> createLobby(
    $0.CreateLobbyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$createLobby, request, options: options);
  }

  $grpc.ResponseFuture<$0.LobbyState> joinLobby(
    $0.JoinLobbyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$joinLobby, request, options: options);
  }

  $grpc.ResponseStream<$0.LobbyState> watchLobby(
    $0.JoinLobbyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$watchLobby, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseFuture<$0.LobbyState> startLobbyMatch(
    $0.JoinLobbyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$startLobbyMatch, request, options: options);
  }

  $grpc.ResponseFuture<$0.LobbyState> leaveLobby(
    $0.JoinLobbyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$leaveLobby, request, options: options);
  }

  $grpc.ResponseFuture<$0.LobbyState> rematchLobby(
    $0.JoinLobbyRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$rematchLobby, request, options: options);
  }

  /// Real-time Match Stream (Bidirectional)
  $grpc.ResponseStream<$0.ServerMatchEvent> streamMatch(
    $async.Stream<$0.ClientMatchEvent> request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(_$streamMatch, request, options: options);
  }

  // method descriptors

  static final _$register =
      $grpc.ClientMethod<$0.RegisterRequest, $0.AuthResponse>(
          '/app.henrix.treble.remote.RemoteGameService/Register',
          ($0.RegisterRequest value) => value.writeToBuffer(),
          $0.AuthResponse.fromBuffer);
  static final _$login = $grpc.ClientMethod<$0.LoginRequest, $0.AuthResponse>(
      '/app.henrix.treble.remote.RemoteGameService/Login',
      ($0.LoginRequest value) => value.writeToBuffer(),
      $0.AuthResponse.fromBuffer);
  static final _$federatedLogin =
      $grpc.ClientMethod<$0.FederatedLoginRequest, $0.AuthResponse>(
          '/app.henrix.treble.remote.RemoteGameService/FederatedLogin',
          ($0.FederatedLoginRequest value) => value.writeToBuffer(),
          $0.AuthResponse.fromBuffer);
  static final _$getProfile =
      $grpc.ClientMethod<$0.GetProfileRequest, $0.PlayerProfile>(
          '/app.henrix.treble.remote.RemoteGameService/GetProfile',
          ($0.GetProfileRequest value) => value.writeToBuffer(),
          $0.PlayerProfile.fromBuffer);
  static final _$createLobby =
      $grpc.ClientMethod<$0.CreateLobbyRequest, $0.LobbyState>(
          '/app.henrix.treble.remote.RemoteGameService/CreateLobby',
          ($0.CreateLobbyRequest value) => value.writeToBuffer(),
          $0.LobbyState.fromBuffer);
  static final _$joinLobby =
      $grpc.ClientMethod<$0.JoinLobbyRequest, $0.LobbyState>(
          '/app.henrix.treble.remote.RemoteGameService/JoinLobby',
          ($0.JoinLobbyRequest value) => value.writeToBuffer(),
          $0.LobbyState.fromBuffer);
  static final _$watchLobby =
      $grpc.ClientMethod<$0.JoinLobbyRequest, $0.LobbyState>(
          '/app.henrix.treble.remote.RemoteGameService/WatchLobby',
          ($0.JoinLobbyRequest value) => value.writeToBuffer(),
          $0.LobbyState.fromBuffer);
  static final _$startLobbyMatch =
      $grpc.ClientMethod<$0.JoinLobbyRequest, $0.LobbyState>(
          '/app.henrix.treble.remote.RemoteGameService/StartLobbyMatch',
          ($0.JoinLobbyRequest value) => value.writeToBuffer(),
          $0.LobbyState.fromBuffer);
  static final _$leaveLobby =
      $grpc.ClientMethod<$0.JoinLobbyRequest, $0.LobbyState>(
          '/app.henrix.treble.remote.RemoteGameService/LeaveLobby',
          ($0.JoinLobbyRequest value) => value.writeToBuffer(),
          $0.LobbyState.fromBuffer);
  static final _$rematchLobby =
      $grpc.ClientMethod<$0.JoinLobbyRequest, $0.LobbyState>(
          '/app.henrix.treble.remote.RemoteGameService/RematchLobby',
          ($0.JoinLobbyRequest value) => value.writeToBuffer(),
          $0.LobbyState.fromBuffer);
  static final _$streamMatch =
      $grpc.ClientMethod<$0.ClientMatchEvent, $0.ServerMatchEvent>(
          '/app.henrix.treble.remote.RemoteGameService/StreamMatch',
          ($0.ClientMatchEvent value) => value.writeToBuffer(),
          $0.ServerMatchEvent.fromBuffer);
}

@$pb.GrpcServiceName('app.henrix.treble.remote.RemoteGameService')
abstract class RemoteGameServiceBase extends $grpc.Service {
  $core.String get $name => 'app.henrix.treble.remote.RemoteGameService';

  RemoteGameServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.RegisterRequest, $0.AuthResponse>(
        'Register',
        register_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.RegisterRequest.fromBuffer(value),
        ($0.AuthResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.LoginRequest, $0.AuthResponse>(
        'Login',
        login_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.LoginRequest.fromBuffer(value),
        ($0.AuthResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.FederatedLoginRequest, $0.AuthResponse>(
        'FederatedLogin',
        federatedLogin_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.FederatedLoginRequest.fromBuffer(value),
        ($0.AuthResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetProfileRequest, $0.PlayerProfile>(
        'GetProfile',
        getProfile_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.GetProfileRequest.fromBuffer(value),
        ($0.PlayerProfile value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CreateLobbyRequest, $0.LobbyState>(
        'CreateLobby',
        createLobby_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CreateLobbyRequest.fromBuffer(value),
        ($0.LobbyState value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.JoinLobbyRequest, $0.LobbyState>(
        'JoinLobby',
        joinLobby_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.JoinLobbyRequest.fromBuffer(value),
        ($0.LobbyState value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.JoinLobbyRequest, $0.LobbyState>(
        'WatchLobby',
        watchLobby_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.JoinLobbyRequest.fromBuffer(value),
        ($0.LobbyState value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.JoinLobbyRequest, $0.LobbyState>(
        'StartLobbyMatch',
        startLobbyMatch_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.JoinLobbyRequest.fromBuffer(value),
        ($0.LobbyState value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.JoinLobbyRequest, $0.LobbyState>(
        'LeaveLobby',
        leaveLobby_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.JoinLobbyRequest.fromBuffer(value),
        ($0.LobbyState value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.JoinLobbyRequest, $0.LobbyState>(
        'RematchLobby',
        rematchLobby_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.JoinLobbyRequest.fromBuffer(value),
        ($0.LobbyState value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ClientMatchEvent, $0.ServerMatchEvent>(
        'StreamMatch',
        streamMatch,
        true,
        true,
        ($core.List<$core.int> value) => $0.ClientMatchEvent.fromBuffer(value),
        ($0.ServerMatchEvent value) => value.writeToBuffer()));
  }

  $async.Future<$0.AuthResponse> register_Pre($grpc.ServiceCall $call,
      $async.Future<$0.RegisterRequest> $request) async {
    return register($call, await $request);
  }

  $async.Future<$0.AuthResponse> register(
      $grpc.ServiceCall call, $0.RegisterRequest request);

  $async.Future<$0.AuthResponse> login_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.LoginRequest> $request) async {
    return login($call, await $request);
  }

  $async.Future<$0.AuthResponse> login(
      $grpc.ServiceCall call, $0.LoginRequest request);

  $async.Future<$0.AuthResponse> federatedLogin_Pre($grpc.ServiceCall $call,
      $async.Future<$0.FederatedLoginRequest> $request) async {
    return federatedLogin($call, await $request);
  }

  $async.Future<$0.AuthResponse> federatedLogin(
      $grpc.ServiceCall call, $0.FederatedLoginRequest request);

  $async.Future<$0.PlayerProfile> getProfile_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetProfileRequest> $request) async {
    return getProfile($call, await $request);
  }

  $async.Future<$0.PlayerProfile> getProfile(
      $grpc.ServiceCall call, $0.GetProfileRequest request);

  $async.Future<$0.LobbyState> createLobby_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CreateLobbyRequest> $request) async {
    return createLobby($call, await $request);
  }

  $async.Future<$0.LobbyState> createLobby(
      $grpc.ServiceCall call, $0.CreateLobbyRequest request);

  $async.Future<$0.LobbyState> joinLobby_Pre($grpc.ServiceCall $call,
      $async.Future<$0.JoinLobbyRequest> $request) async {
    return joinLobby($call, await $request);
  }

  $async.Future<$0.LobbyState> joinLobby(
      $grpc.ServiceCall call, $0.JoinLobbyRequest request);

  $async.Stream<$0.LobbyState> watchLobby_Pre($grpc.ServiceCall $call,
      $async.Future<$0.JoinLobbyRequest> $request) async* {
    yield* watchLobby($call, await $request);
  }

  $async.Stream<$0.LobbyState> watchLobby(
      $grpc.ServiceCall call, $0.JoinLobbyRequest request);

  $async.Future<$0.LobbyState> startLobbyMatch_Pre($grpc.ServiceCall $call,
      $async.Future<$0.JoinLobbyRequest> $request) async {
    return startLobbyMatch($call, await $request);
  }

  $async.Future<$0.LobbyState> startLobbyMatch(
      $grpc.ServiceCall call, $0.JoinLobbyRequest request);

  $async.Future<$0.LobbyState> leaveLobby_Pre($grpc.ServiceCall $call,
      $async.Future<$0.JoinLobbyRequest> $request) async {
    return leaveLobby($call, await $request);
  }

  $async.Future<$0.LobbyState> leaveLobby(
      $grpc.ServiceCall call, $0.JoinLobbyRequest request);

  $async.Future<$0.LobbyState> rematchLobby_Pre($grpc.ServiceCall $call,
      $async.Future<$0.JoinLobbyRequest> $request) async {
    return rematchLobby($call, await $request);
  }

  $async.Future<$0.LobbyState> rematchLobby(
      $grpc.ServiceCall call, $0.JoinLobbyRequest request);

  $async.Stream<$0.ServerMatchEvent> streamMatch(
      $grpc.ServiceCall call, $async.Stream<$0.ClientMatchEvent> request);
}
