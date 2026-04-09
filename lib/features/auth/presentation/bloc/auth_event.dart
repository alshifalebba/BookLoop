import 'package:equatable/equatable.dart';

/// Events that the UI sends to the AuthBloc.
///
/// Each event represents a user action or system trigger:
/// - User taps "Login" → LoginRequested
/// - User taps "Sign Up" → SignupRequested
/// - User taps "Logout" → LogoutRequested
/// - App starts up → CheckAuthRequested (from splash screen)
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Sent when the user submits the login form.
class LoginRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

/// Sent when the user submits the signup form.
class SignupRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;

  const SignupRequested({
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [name, email, password];
}

/// Sent when the user taps logout.
class LogoutRequested extends AuthEvent {
  const LogoutRequested();
}

/// Sent on app startup to check if user is already signed in.
class CheckAuthRequested extends AuthEvent {
  const CheckAuthRequested();
}
/// Sent when user updates their profile info.
class UpdateProfileRequested extends AuthEvent {
  final String name;
  final String? email;
  final String? bio;
  final dynamic imageFile; // File or path

  const UpdateProfileRequested({
    required this.name,
    this.email,
    this.bio,
    this.imageFile,
  });

  @override
  List<Object?> get props => [name, email, bio, imageFile];
}
