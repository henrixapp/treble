import 'package:equatable/equatable.dart';
import '../../generated/remote_game.pb.dart';

abstract class RemoteAuthState extends Equatable {
  const RemoteAuthState();
  @override
  List<Object?> get props => [];
}

class RemoteAuthInitial extends RemoteAuthState {
  const RemoteAuthInitial();
}

class RemoteAuthLoading extends RemoteAuthState {
  const RemoteAuthLoading();
}

class RemoteAuthenticated extends RemoteAuthState {
  final PlayerProfile profile;
  final String token;
  const RemoteAuthenticated({required this.profile, required this.token});
  @override
  List<Object?> get props => [profile, token];
}

class RemoteUnauthenticated extends RemoteAuthState {
  const RemoteUnauthenticated();
}

class RemoteAuthError extends RemoteAuthState {
  final String message;
  const RemoteAuthError(this.message);
  @override
  List<Object?> get props => [message];
}
