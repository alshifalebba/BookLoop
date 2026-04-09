import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';

/// States that the AuthBloc emits to the UI.
///
/// The UI uses BlocBuilder/BlocListener to react to these states:
/// - AuthInitial → show splash
/// - AuthLoading → show spinner
/// - Authenticated → navigate to home
/// - Unauthenticated → navigate to login
/// - AuthError → show error message
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any auth check has been performed.
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// An auth operation is in progress (login, signup, or auth check).
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// User is authenticated. Contains the user's profile data.
class Authenticated extends AuthState {
  final UserEntity user;

  const Authenticated(this.user);

  @override
  List<Object?> get props => [user];
}

/// No user is signed in.
class Unauthenticated extends AuthState {
  const Unauthenticated();
}

/// An auth operation failed. Contains the error message.
class AuthError extends AuthState {
  final String message;

  const AuthError(this.message);

  @override
  List<Object?> get props => [message];
}
