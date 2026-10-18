import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

abstract class RemoteAuthEvent extends Equatable {
  const RemoteAuthEvent();
  @override
  List<Object?> get props => [];
}

class RemoteAuthCheckRequested extends RemoteAuthEvent {
  const RemoteAuthCheckRequested();
}

class RemoteLoginSubmitted extends RemoteAuthEvent {
  final String usernameOrEmail;
  final String password;
  const RemoteLoginSubmitted({required this.usernameOrEmail, required this.password});
  @override
  List<Object?> get props => [usernameOrEmail, password];
}

class RemoteRegisterSubmitted extends RemoteAuthEvent {
  final String username;
  final String email;
  final String password;
  final String displayName;
  const RemoteRegisterSubmitted({
    required this.username,
    required this.email,
    required this.password,
    required this.displayName,
  });
  @override
  List<Object?> get props => [username, email, password, displayName];
}

class RemoteFederatedLoginSubmitted extends RemoteAuthEvent {
  final FederatedLoginRequest_Provider provider;
  final String idToken;
  final String displayName;
  const RemoteFederatedLoginSubmitted({
    required this.provider,
    required this.idToken,
    required this.displayName,
  });
  @override
  List<Object?> get props => [provider, idToken, displayName];
}

class RemoteLogoutRequested extends RemoteAuthEvent {
  const RemoteLogoutRequested();
}
