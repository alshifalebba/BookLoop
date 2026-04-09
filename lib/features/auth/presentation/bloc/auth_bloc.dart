import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/signup_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUseCase loginUseCase;
  final SignupUseCase signupUseCase;
  final LogoutUseCase logoutUseCase;
  final GetCurrentUserUseCase getCurrentUserUseCase;
  final AuthRepository repository; // Added repository directly for simpler profile updates

  AuthBloc({
    required this.loginUseCase,
    required this.signupUseCase,
    required this.logoutUseCase,
    required this.getCurrentUserUseCase,
    required this.repository,
  }) : super(const AuthInitial()) {
    on<CheckAuthRequested>(_onCheckAuth);
    on<LoginRequested>(_onLogin);
    on<SignupRequested>(_onSignup);
    on<LogoutRequested>(_onLogout);
    on<UpdateProfileRequested>(_onUpdateProfile);
  }

  Future<void> _onCheckAuth(CheckAuthRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await getCurrentUserUseCase();
    result.fold(
      (failure) => emit(const Unauthenticated()),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogin(LoginRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await loginUseCase(email: event.email, password: event.password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onSignup(SignupRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await signupUseCase(name: event.name, email: event.email, password: event.password);
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (user) => emit(Authenticated(user)),
    );
  }

  Future<void> _onLogout(LogoutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    final result = await logoutUseCase();
    result.fold(
      (failure) => emit(AuthError(failure.message)),
      (_) => emit(const Unauthenticated()),
    );
  }

  Future<void> _onUpdateProfile(UpdateProfileRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    
    try {
      String? photoUrl;
      
      // 1. Upload image if present
      if (event.imageFile != null) {
        final uploadResult = await repository.uploadProfileImage(event.imageFile);
        uploadResult.fold(
          (failure) => throw failure.message,
          (url) => photoUrl = url,
        );
      }

      // 2. Update Email if changed
      if (event.email != null) {
        final emailResult = await repository.updateEmail(event.email!);
        emailResult.fold(
          (failure) => throw failure.message,
          (_) => null,
        );
      }

      // 3. Update Name & Bio & Photo
      final result = await repository.updateProfile(
        name: event.name,
        bio: event.bio,
        photoUrl: photoUrl,
      );
      
      await result.fold(
        (failure) async => emit(AuthError(failure.message)),
        (_) async {
          // Refresh user data after update
          final userResult = await repository.getCurrentUser();
          userResult.fold(
            (failure) => emit(const Unauthenticated()),
            (user) => emit(Authenticated(user)),
          );
        },
      );
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
