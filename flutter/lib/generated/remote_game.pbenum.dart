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

import 'package:protobuf/protobuf.dart' as $pb;

class FederatedLoginRequest_Provider extends $pb.ProtobufEnum {
  static const FederatedLoginRequest_Provider GOOGLE =
      FederatedLoginRequest_Provider._(0, _omitEnumNames ? '' : 'GOOGLE');
  static const FederatedLoginRequest_Provider APPLE =
      FederatedLoginRequest_Provider._(1, _omitEnumNames ? '' : 'APPLE');
  static const FederatedLoginRequest_Provider CUSTOM =
      FederatedLoginRequest_Provider._(2, _omitEnumNames ? '' : 'CUSTOM');

  static const $core.List<FederatedLoginRequest_Provider> values =
      <FederatedLoginRequest_Provider>[
    GOOGLE,
    APPLE,
    CUSTOM,
  ];

  static final $core.List<FederatedLoginRequest_Provider?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static FederatedLoginRequest_Provider? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const FederatedLoginRequest_Provider._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
