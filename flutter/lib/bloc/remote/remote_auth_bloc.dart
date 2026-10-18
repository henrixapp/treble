import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/remote_game_repository.dart';
import 'remote_auth_event.dart';
import 'remote_auth_state.dart';

class RemoteAuthBloc extends Bloc<RemoteAuthEvent, RemoteAuthState> {
  final RemoteGameRepository repository;

  RemoteAuthBloc({required this.repository}) : super(const RemoteAuthInitial()) {
    on<RemoteAuthCheckRequested>(_onAuthCheckRequested);
    on<RemoteLoginSubmitted>(_onLoginSubmitted);
    on<RemoteRegisterSubmitted>(_onRegisterSubmitted);
    on<RemoteFederatedLoginSubmitted>(_onFederatedLoginSubmitted);
    on<RemoteLogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onAuthCheckRequested(
    RemoteAuthCheckRequested event,
    Emitter<RemoteAuthState> emit,
  ) async {
    await repository.init();
    if (repository.isAuthenticated && repository.currentProfile != null) {
      emit(RemoteAuthenticated(
        profile: repository.currentProfile!,
        token: repository.currentToken!,
      ));
    } else {
      emit(const RemoteUnauthenticated());
    }
  }

  Future<void> _onLoginSubmitted(
    RemoteLoginSubmitted event,
    Emitter<RemoteAuthState> emit,
  ) async {
    emit(const RemoteAuthLoading());
    try {
      final response = await repository.login(
        usernameOrEmail: event.usernameOrEmail,
        password: event.password,
      );
      emit(RemoteAuthenticated(
        profile: response.profile,
        token: response.token,
      ));
    } catch (e) {
      emit(RemoteAuthError(e.toString()));
    }
  }

  Future<void> _onRegisterSubmitted(
    RemoteRegisterSubmitted event,
    Emitter<RemoteAuthState> emit,
  ) async {
    emit(const RemoteAuthLoading());
    try {
      final response = await repository.register(
        username: event.username,
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      );
      emit(RemoteAuthenticated(
        profile: response.profile,
        token: response.token,
      ));
    } catch (e) {
      emit(RemoteAuthError(e.toString()));
    }
  }

  Future<void> _onFederatedLoginSubmitted(
    RemoteFederatedLoginSubmitted event,
    Emitter<RemoteAuthState> emit,
  ) async {
    emit(const RemoteAuthLoading());
    try {
      final response = await repository.federatedLogin(
        provider: event.provider,
        idToken: event.idToken,
        displayName: event.displayName,
      );
      emit(RemoteAuthenticated(
        profile: response.profile,
        token: response.token,
      ));
    } catch (e) {
      emit(RemoteAuthError(e.toString()));
    }
  }

  Future<void> _onLogoutRequested(
    RemoteLogoutRequested event,
    Emitter<RemoteAuthState> emit,
  ) async {
    await repository.logout();
    emit(const RemoteUnauthenticated());
  }
}
