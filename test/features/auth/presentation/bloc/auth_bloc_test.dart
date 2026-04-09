import 'package:bloc_test/bloc_test.dart';
import 'package:bookloop/core/error/failures.dart';
import 'package:bookloop/features/auth/domain/entities/user_entity.dart';
import 'package:bookloop/features/auth/domain/usecases/login_usecase.dart';
import 'package:bookloop/features/auth/domain/usecases/logout_usecase.dart';
import 'package:bookloop/features/auth/domain/usecases/signup_usecase.dart';
import 'package:bookloop/features/auth/domain/usecases/get_current_user_usecase.dart';
import 'package:bookloop/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:bookloop/features/auth/presentation/bloc/auth_event.dart';
import 'package:bookloop/features/auth/presentation/bloc/auth_state.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockLoginUseCase extends Mock implements LoginUseCase {}
class MockSignupUseCase extends Mock implements SignupUseCase {}
class MockLogoutUseCase extends Mock implements LogoutUseCase {}
class MockGetCurrentUserUseCase extends Mock implements GetCurrentUserUseCase {}

class MockServerFailure extends ServerFailure {
  const MockServerFailure(super.message);
}

void main() {
  late AuthBloc authBloc;
  late MockLoginUseCase mockLoginUseCase;
  late MockSignupUseCase mockSignupUseCase;
  late MockLogoutUseCase mockLogoutUseCase;
  late MockGetCurrentUserUseCase mockGetCurrentUserUseCase;

  setUp(() {
    mockLoginUseCase = MockLoginUseCase();
    mockSignupUseCase = MockSignupUseCase();
    mockLogoutUseCase = MockLogoutUseCase();
    mockGetCurrentUserUseCase = MockGetCurrentUserUseCase();
    authBloc = AuthBloc(
      loginUseCase: mockLoginUseCase,
      signupUseCase: mockSignupUseCase,
      logoutUseCase: mockLogoutUseCase,
      getCurrentUserUseCase: mockGetCurrentUserUseCase,
    );
  });

  tearDown(() {
    authBloc.close();
  });

  final tUser = UserEntity(
    uid: '123',
    email: 'test@example.com',
    name: 'Test Artist',
    photoUrl: '',
    createdAt: DateTime.now(),
  );

  test('initial state should be AuthInitial', () {
    expect(authBloc.state, equals(AuthInitial()));
  });

  group('LoginRequested', () {
    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, Authenticated] when login is successful',
      build: () {
        when(() => mockLoginUseCase(
              email: any(named: 'email'),
              password: any(named: 'password'),
            )).thenAnswer((_) async => Right(tUser));
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginRequested(email: 'test@test.com', password: 'password')),
      expect: () => [
        AuthLoading(),
        Authenticated(tUser),
      ],
      verify: (_) {
        verify(() => mockLoginUseCase(
              email: any(named: 'email'),
              password: any(named: 'password'),
            )).called(1);
      },
    );

    blocTest<AuthBloc, AuthState>(
      'emits [AuthLoading, AuthError] when login fails',
      build: () {
        when(() => mockLoginUseCase(
              email: any(named: 'email'),
              password: any(named: 'password'),
            )).thenAnswer((_) async => const Left(ServerFailure('Invalid credentials')));
        return authBloc;
      },
      act: (bloc) => bloc.add(const LoginRequested(email: 'test@test.com', password: 'password')),
      expect: () => [
        AuthLoading(),
        const AuthError('Invalid credentials'),
      ],
    );
  });
}
