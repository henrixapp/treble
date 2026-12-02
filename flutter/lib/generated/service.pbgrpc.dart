// This is a generated file - do not edit.
//
// Generated from service.proto.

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

import 'service.pb.dart' as $0;

export 'service.pb.dart';

@$pb.GrpcServiceName('app.henrix.treble.server.TrebleService')
class TrebleServiceClient extends $grpc.Client {
  /// The hostname for this service.
  static const $core.String defaultHost = '';

  /// OAuth scopes needed for the client.
  static const $core.List<$core.String> oauthScopes = [
    '',
  ];

  TrebleServiceClient(super.channel, {super.options, super.interceptors});

  $grpc.ResponseFuture<$0.BoardConfig> getBoardConfig(
    $0.GetBoardConfigMessage request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getBoardConfig, request, options: options);
  }

  $grpc.ResponseFuture<$0.ConfigStatus> setBoardConfig(
    $0.BoardConfig request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$setBoardConfig, request, options: options);
  }

  $grpc.ResponseStream<$0.SingleDartScore> streamScores(
    $0.ConnectRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$streamScores, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseStream<$0.SystemStatus> streamSystemStatus(
    $0.ConnectRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$streamSystemStatus, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseStream<$0.CvDebugEvent> streamCvDebug(
    $0.StreamCvDebugRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createStreamingCall(
        _$streamCvDebug, $async.Stream.fromIterable([request]),
        options: options);
  }

  $grpc.ResponseFuture<$0.CameraImage> getCameraPicture(
    $0.CameraImageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getCameraPicture, request, options: options);
  }

  $grpc.ResponseFuture<$0.CameraImage> getDebugImage(
    $0.DebugImageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getDebugImage, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListCamerasResponse> listCameras(
    $0.ListCamerasRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listCameras, request, options: options);
  }

  $grpc.ResponseFuture<$0.CalibrationWireframe> getCalibrationWireframe(
    $0.CameraConfig request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getCalibrationWireframe, request,
        options: options);
  }

  $grpc.ResponseFuture<$0.CameraConfig> autoDetectCorners(
    $0.CameraImageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$autoDetectCorners, request, options: options);
  }

  $grpc.ResponseFuture<$0.ConfigStatus> submitTurnFeedback(
    $0.SubmitTurnFeedbackRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$submitTurnFeedback, request, options: options);
  }

  $grpc.ResponseFuture<$0.ListDatasetSamplesResponse> listDatasetSamples(
    $0.ListDatasetSamplesRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$listDatasetSamples, request, options: options);
  }

  $grpc.ResponseFuture<$0.GetDatasetSampleResponse> getDatasetSample(
    $0.GetDatasetSampleRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getDatasetSample, request, options: options);
  }

  $grpc.ResponseFuture<$0.DatasetSampleSummary> rerunDatasetSample(
    $0.RerunDatasetSampleRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$rerunDatasetSample, request, options: options);
  }

  $grpc.ResponseFuture<$0.Picture> getDatasetSampleImage(
    $0.GetDatasetSampleImageRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$getDatasetSampleImage, request, options: options);
  }

  $grpc.ResponseFuture<$0.ConfigStatus> verifyDatasetSample(
    $0.VerifyDatasetSampleRequest request, {
    $grpc.CallOptions? options,
  }) {
    return $createUnaryCall(_$verifyDatasetSample, request, options: options);
  }

  // method descriptors

  static final _$getBoardConfig =
      $grpc.ClientMethod<$0.GetBoardConfigMessage, $0.BoardConfig>(
          '/app.henrix.treble.server.TrebleService/GetBoardConfig',
          ($0.GetBoardConfigMessage value) => value.writeToBuffer(),
          $0.BoardConfig.fromBuffer);
  static final _$setBoardConfig =
      $grpc.ClientMethod<$0.BoardConfig, $0.ConfigStatus>(
          '/app.henrix.treble.server.TrebleService/SetBoardConfig',
          ($0.BoardConfig value) => value.writeToBuffer(),
          $0.ConfigStatus.fromBuffer);
  static final _$streamScores =
      $grpc.ClientMethod<$0.ConnectRequest, $0.SingleDartScore>(
          '/app.henrix.treble.server.TrebleService/StreamScores',
          ($0.ConnectRequest value) => value.writeToBuffer(),
          $0.SingleDartScore.fromBuffer);
  static final _$streamSystemStatus =
      $grpc.ClientMethod<$0.ConnectRequest, $0.SystemStatus>(
          '/app.henrix.treble.server.TrebleService/StreamSystemStatus',
          ($0.ConnectRequest value) => value.writeToBuffer(),
          $0.SystemStatus.fromBuffer);
  static final _$streamCvDebug =
      $grpc.ClientMethod<$0.StreamCvDebugRequest, $0.CvDebugEvent>(
          '/app.henrix.treble.server.TrebleService/StreamCvDebug',
          ($0.StreamCvDebugRequest value) => value.writeToBuffer(),
          $0.CvDebugEvent.fromBuffer);
  static final _$getCameraPicture =
      $grpc.ClientMethod<$0.CameraImageRequest, $0.CameraImage>(
          '/app.henrix.treble.server.TrebleService/GetCameraPicture',
          ($0.CameraImageRequest value) => value.writeToBuffer(),
          $0.CameraImage.fromBuffer);
  static final _$getDebugImage =
      $grpc.ClientMethod<$0.DebugImageRequest, $0.CameraImage>(
          '/app.henrix.treble.server.TrebleService/GetDebugImage',
          ($0.DebugImageRequest value) => value.writeToBuffer(),
          $0.CameraImage.fromBuffer);
  static final _$listCameras =
      $grpc.ClientMethod<$0.ListCamerasRequest, $0.ListCamerasResponse>(
          '/app.henrix.treble.server.TrebleService/ListCameras',
          ($0.ListCamerasRequest value) => value.writeToBuffer(),
          $0.ListCamerasResponse.fromBuffer);
  static final _$getCalibrationWireframe =
      $grpc.ClientMethod<$0.CameraConfig, $0.CalibrationWireframe>(
          '/app.henrix.treble.server.TrebleService/GetCalibrationWireframe',
          ($0.CameraConfig value) => value.writeToBuffer(),
          $0.CalibrationWireframe.fromBuffer);
  static final _$autoDetectCorners =
      $grpc.ClientMethod<$0.CameraImageRequest, $0.CameraConfig>(
          '/app.henrix.treble.server.TrebleService/AutoDetectCorners',
          ($0.CameraImageRequest value) => value.writeToBuffer(),
          $0.CameraConfig.fromBuffer);
  static final _$submitTurnFeedback =
      $grpc.ClientMethod<$0.SubmitTurnFeedbackRequest, $0.ConfigStatus>(
          '/app.henrix.treble.server.TrebleService/SubmitTurnFeedback',
          ($0.SubmitTurnFeedbackRequest value) => value.writeToBuffer(),
          $0.ConfigStatus.fromBuffer);
  static final _$listDatasetSamples = $grpc.ClientMethod<
          $0.ListDatasetSamplesRequest, $0.ListDatasetSamplesResponse>(
      '/app.henrix.treble.server.TrebleService/ListDatasetSamples',
      ($0.ListDatasetSamplesRequest value) => value.writeToBuffer(),
      $0.ListDatasetSamplesResponse.fromBuffer);
  static final _$getDatasetSample = $grpc.ClientMethod<
          $0.GetDatasetSampleRequest, $0.GetDatasetSampleResponse>(
      '/app.henrix.treble.server.TrebleService/GetDatasetSample',
      ($0.GetDatasetSampleRequest value) => value.writeToBuffer(),
      $0.GetDatasetSampleResponse.fromBuffer);
  static final _$rerunDatasetSample =
      $grpc.ClientMethod<$0.RerunDatasetSampleRequest, $0.DatasetSampleSummary>(
          '/app.henrix.treble.server.TrebleService/RerunDatasetSample',
          ($0.RerunDatasetSampleRequest value) => value.writeToBuffer(),
          $0.DatasetSampleSummary.fromBuffer);
  static final _$getDatasetSampleImage =
      $grpc.ClientMethod<$0.GetDatasetSampleImageRequest, $0.Picture>(
          '/app.henrix.treble.server.TrebleService/GetDatasetSampleImage',
          ($0.GetDatasetSampleImageRequest value) => value.writeToBuffer(),
          $0.Picture.fromBuffer);
  static final _$verifyDatasetSample =
      $grpc.ClientMethod<$0.VerifyDatasetSampleRequest, $0.ConfigStatus>(
          '/app.henrix.treble.server.TrebleService/VerifyDatasetSample',
          ($0.VerifyDatasetSampleRequest value) => value.writeToBuffer(),
          $0.ConfigStatus.fromBuffer);
}

@$pb.GrpcServiceName('app.henrix.treble.server.TrebleService')
abstract class TrebleServiceBase extends $grpc.Service {
  $core.String get $name => 'app.henrix.treble.server.TrebleService';

  TrebleServiceBase() {
    $addMethod($grpc.ServiceMethod<$0.GetBoardConfigMessage, $0.BoardConfig>(
        'GetBoardConfig',
        getBoardConfig_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetBoardConfigMessage.fromBuffer(value),
        ($0.BoardConfig value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.BoardConfig, $0.ConfigStatus>(
        'SetBoardConfig',
        setBoardConfig_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.BoardConfig.fromBuffer(value),
        ($0.ConfigStatus value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ConnectRequest, $0.SingleDartScore>(
        'StreamScores',
        streamScores_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.ConnectRequest.fromBuffer(value),
        ($0.SingleDartScore value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ConnectRequest, $0.SystemStatus>(
        'StreamSystemStatus',
        streamSystemStatus_Pre,
        false,
        true,
        ($core.List<$core.int> value) => $0.ConnectRequest.fromBuffer(value),
        ($0.SystemStatus value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.StreamCvDebugRequest, $0.CvDebugEvent>(
        'StreamCvDebug',
        streamCvDebug_Pre,
        false,
        true,
        ($core.List<$core.int> value) =>
            $0.StreamCvDebugRequest.fromBuffer(value),
        ($0.CvDebugEvent value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CameraImageRequest, $0.CameraImage>(
        'GetCameraPicture',
        getCameraPicture_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CameraImageRequest.fromBuffer(value),
        ($0.CameraImage value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.DebugImageRequest, $0.CameraImage>(
        'GetDebugImage',
        getDebugImage_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.DebugImageRequest.fromBuffer(value),
        ($0.CameraImage value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.ListCamerasRequest, $0.ListCamerasResponse>(
            'ListCameras',
            listCameras_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.ListCamerasRequest.fromBuffer(value),
            ($0.ListCamerasResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CameraConfig, $0.CalibrationWireframe>(
        'GetCalibrationWireframe',
        getCalibrationWireframe_Pre,
        false,
        false,
        ($core.List<$core.int> value) => $0.CameraConfig.fromBuffer(value),
        ($0.CalibrationWireframe value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.CameraImageRequest, $0.CameraConfig>(
        'AutoDetectCorners',
        autoDetectCorners_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.CameraImageRequest.fromBuffer(value),
        ($0.CameraConfig value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.SubmitTurnFeedbackRequest, $0.ConfigStatus>(
            'SubmitTurnFeedback',
            submitTurnFeedback_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.SubmitTurnFeedbackRequest.fromBuffer(value),
            ($0.ConfigStatus value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.ListDatasetSamplesRequest,
            $0.ListDatasetSamplesResponse>(
        'ListDatasetSamples',
        listDatasetSamples_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.ListDatasetSamplesRequest.fromBuffer(value),
        ($0.ListDatasetSamplesResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetDatasetSampleRequest,
            $0.GetDatasetSampleResponse>(
        'GetDatasetSample',
        getDatasetSample_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetDatasetSampleRequest.fromBuffer(value),
        ($0.GetDatasetSampleResponse value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.RerunDatasetSampleRequest,
            $0.DatasetSampleSummary>(
        'RerunDatasetSample',
        rerunDatasetSample_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.RerunDatasetSampleRequest.fromBuffer(value),
        ($0.DatasetSampleSummary value) => value.writeToBuffer()));
    $addMethod($grpc.ServiceMethod<$0.GetDatasetSampleImageRequest, $0.Picture>(
        'GetDatasetSampleImage',
        getDatasetSampleImage_Pre,
        false,
        false,
        ($core.List<$core.int> value) =>
            $0.GetDatasetSampleImageRequest.fromBuffer(value),
        ($0.Picture value) => value.writeToBuffer()));
    $addMethod(
        $grpc.ServiceMethod<$0.VerifyDatasetSampleRequest, $0.ConfigStatus>(
            'VerifyDatasetSample',
            verifyDatasetSample_Pre,
            false,
            false,
            ($core.List<$core.int> value) =>
                $0.VerifyDatasetSampleRequest.fromBuffer(value),
            ($0.ConfigStatus value) => value.writeToBuffer()));
  }

  $async.Future<$0.BoardConfig> getBoardConfig_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetBoardConfigMessage> $request) async {
    return getBoardConfig($call, await $request);
  }

  $async.Future<$0.BoardConfig> getBoardConfig(
      $grpc.ServiceCall call, $0.GetBoardConfigMessage request);

  $async.Future<$0.ConfigStatus> setBoardConfig_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.BoardConfig> $request) async {
    return setBoardConfig($call, await $request);
  }

  $async.Future<$0.ConfigStatus> setBoardConfig(
      $grpc.ServiceCall call, $0.BoardConfig request);

  $async.Stream<$0.SingleDartScore> streamScores_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ConnectRequest> $request) async* {
    yield* streamScores($call, await $request);
  }

  $async.Stream<$0.SingleDartScore> streamScores(
      $grpc.ServiceCall call, $0.ConnectRequest request);

  $async.Stream<$0.SystemStatus> streamSystemStatus_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ConnectRequest> $request) async* {
    yield* streamSystemStatus($call, await $request);
  }

  $async.Stream<$0.SystemStatus> streamSystemStatus(
      $grpc.ServiceCall call, $0.ConnectRequest request);

  $async.Stream<$0.CvDebugEvent> streamCvDebug_Pre($grpc.ServiceCall $call,
      $async.Future<$0.StreamCvDebugRequest> $request) async* {
    yield* streamCvDebug($call, await $request);
  }

  $async.Stream<$0.CvDebugEvent> streamCvDebug(
      $grpc.ServiceCall call, $0.StreamCvDebugRequest request);

  $async.Future<$0.CameraImage> getCameraPicture_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CameraImageRequest> $request) async {
    return getCameraPicture($call, await $request);
  }

  $async.Future<$0.CameraImage> getCameraPicture(
      $grpc.ServiceCall call, $0.CameraImageRequest request);

  $async.Future<$0.CameraImage> getDebugImage_Pre($grpc.ServiceCall $call,
      $async.Future<$0.DebugImageRequest> $request) async {
    return getDebugImage($call, await $request);
  }

  $async.Future<$0.CameraImage> getDebugImage(
      $grpc.ServiceCall call, $0.DebugImageRequest request);

  $async.Future<$0.ListCamerasResponse> listCameras_Pre($grpc.ServiceCall $call,
      $async.Future<$0.ListCamerasRequest> $request) async {
    return listCameras($call, await $request);
  }

  $async.Future<$0.ListCamerasResponse> listCameras(
      $grpc.ServiceCall call, $0.ListCamerasRequest request);

  $async.Future<$0.CalibrationWireframe> getCalibrationWireframe_Pre(
      $grpc.ServiceCall $call, $async.Future<$0.CameraConfig> $request) async {
    return getCalibrationWireframe($call, await $request);
  }

  $async.Future<$0.CalibrationWireframe> getCalibrationWireframe(
      $grpc.ServiceCall call, $0.CameraConfig request);

  $async.Future<$0.CameraConfig> autoDetectCorners_Pre($grpc.ServiceCall $call,
      $async.Future<$0.CameraImageRequest> $request) async {
    return autoDetectCorners($call, await $request);
  }

  $async.Future<$0.CameraConfig> autoDetectCorners(
      $grpc.ServiceCall call, $0.CameraImageRequest request);

  $async.Future<$0.ConfigStatus> submitTurnFeedback_Pre($grpc.ServiceCall $call,
      $async.Future<$0.SubmitTurnFeedbackRequest> $request) async {
    return submitTurnFeedback($call, await $request);
  }

  $async.Future<$0.ConfigStatus> submitTurnFeedback(
      $grpc.ServiceCall call, $0.SubmitTurnFeedbackRequest request);

  $async.Future<$0.ListDatasetSamplesResponse> listDatasetSamples_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.ListDatasetSamplesRequest> $request) async {
    return listDatasetSamples($call, await $request);
  }

  $async.Future<$0.ListDatasetSamplesResponse> listDatasetSamples(
      $grpc.ServiceCall call, $0.ListDatasetSamplesRequest request);

  $async.Future<$0.GetDatasetSampleResponse> getDatasetSample_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.GetDatasetSampleRequest> $request) async {
    return getDatasetSample($call, await $request);
  }

  $async.Future<$0.GetDatasetSampleResponse> getDatasetSample(
      $grpc.ServiceCall call, $0.GetDatasetSampleRequest request);

  $async.Future<$0.DatasetSampleSummary> rerunDatasetSample_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.RerunDatasetSampleRequest> $request) async {
    return rerunDatasetSample($call, await $request);
  }

  $async.Future<$0.DatasetSampleSummary> rerunDatasetSample(
      $grpc.ServiceCall call, $0.RerunDatasetSampleRequest request);

  $async.Future<$0.Picture> getDatasetSampleImage_Pre($grpc.ServiceCall $call,
      $async.Future<$0.GetDatasetSampleImageRequest> $request) async {
    return getDatasetSampleImage($call, await $request);
  }

  $async.Future<$0.Picture> getDatasetSampleImage(
      $grpc.ServiceCall call, $0.GetDatasetSampleImageRequest request);

  $async.Future<$0.ConfigStatus> verifyDatasetSample_Pre(
      $grpc.ServiceCall $call,
      $async.Future<$0.VerifyDatasetSampleRequest> $request) async {
    return verifyDatasetSample($call, await $request);
  }

  $async.Future<$0.ConfigStatus> verifyDatasetSample(
      $grpc.ServiceCall call, $0.VerifyDatasetSampleRequest request);
}
