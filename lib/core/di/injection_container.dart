import 'package:get_it/get_it.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

// Navigation
import '../../navigation/bloc/nav_cubit.dart';

// Auth feature imports
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/login_usecase.dart';
import '../../features/auth/domain/usecases/signup_usecase.dart';
import '../../features/auth/domain/usecases/logout_usecase.dart';
import '../../features/auth/domain/usecases/get_current_user_usecase.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

// Home feature imports
import '../../features/home/data/datasources/home_remote_datasource.dart';
import '../../features/home/data/repositories/home_repository_impl.dart';
import '../../features/home/domain/repositories/home_repository.dart';
import '../../features/home/presentation/bloc/home_bloc.dart';

// Explore feature imports
import '../../features/explore/data/datasources/explore_remote_datasource.dart';
import '../../features/explore/data/repositories/explore_repository_impl.dart';
import '../../features/explore/domain/repositories/explore_repository.dart';
import '../../features/explore/presentation/bloc/explore_bloc.dart';

// Discussions feature imports
import '../../features/discussions/data/datasources/discussion_remote_datasource.dart';
import '../../features/discussions/data/repositories/discussion_repository_impl.dart';
import '../../features/discussions/domain/repositories/discussion_repository.dart';
import '../../features/discussions/presentation/bloc/discussion_bloc.dart';
import '../../features/discussions/presentation/bloc/comment_bloc.dart';

// Chat feature imports
import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';

// Profile & Saved Books feature imports
import '../../features/profile/data/datasources/saved_books_remote_datasource.dart';
import '../../features/profile/data/repositories/saved_books_repository_impl.dart';
import '../../features/profile/domain/repositories/saved_books_repository.dart';
import '../../features/profile/presentation/bloc/saved_books_bloc.dart';

// Utils
import '../services/malayalam_book_seeder.dart';

/// Service Locator — registers all dependencies in bottom-up order.
final sl = GetIt.instance;

Future<void> init() async {
  // ══════════════════════════════════════
  // External dependencies
  // ══════════════════════════════════════
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);
  sl.registerLazySingleton(() => http.Client());

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);

  // ══════════════════════════════════════
  // Navigation
  // ══════════════════════════════════════
  sl.registerFactory(() => NavCubit());

  // ══════════════════════════════════════
  // Feature: Auth
  // ══════════════════════════════════════

  // DataSource
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(auth: sl(), firestore: sl()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // UseCases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignupUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  // BLoC
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      signupUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
      repository: sl(),
    ),
  );

  // ══════════════════════════════════════
  // Feature: Home
  // ══════════════════════════════════════

  // DataSource
  sl.registerLazySingleton<HomeRemoteDataSource>(
    () => HomeRemoteDataSourceImpl(client: sl(), firestore: sl()),
  );

  // Repository
  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(remoteDataSource: sl()),
  );

  // BLoC
  sl.registerFactory(() => HomeBloc(repository: sl()));

  // ══════════════════════════════════════
  // Feature: Explore
  // ══════════════════════════════════════

  // DataSource
  sl.registerLazySingleton<ExploreRemoteDataSource>(
    () => ExploreRemoteDataSourceImpl(client: sl(), firestore: sl()),
  );

  // Repository
  sl.registerLazySingleton<ExploreRepository>(
    () => ExploreRepositoryImpl(remoteDataSource: sl()),
  );

  // BLoC
  sl.registerFactory(() => ExploreBloc(repository: sl()));

  // ══════════════════════════════════════
  // Feature: Discussions
  // ══════════════════════════════════════

  // DataSource
  sl.registerLazySingleton<DiscussionRemoteDataSource>(
    () => DiscussionRemoteDataSourceImpl(firestore: sl()),
  );

  // Repository
  sl.registerLazySingleton<DiscussionRepository>(
    () => DiscussionRepositoryImpl(remoteDataSource: sl()),
  );

  // BLoC
  sl.registerFactory(
    () => DiscussionBloc(
      repository: sl(),
      authRepository: sl(),
    ),
  );

  sl.registerFactory(() => CommentBloc(repository: sl()));

  // ══════════════════════════════════════
  // Feature: Chat
  // ══════════════════════════════════════

  // DataSource
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(firestore: sl()),
  );

  // Repository
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remoteDataSource: sl()),
  );

  // BLoC
  sl.registerFactory(
    () => ChatBloc(
      repository: sl(),
      authRepository: sl(),
    ),
  );

  // ══════════════════════════════════════
  // Feature: Profile & Saved Books
  // ══════════════════════════════════════
  
  // DataSource
  sl.registerLazySingleton<SavedBooksRemoteDataSource>(
    () => SavedBooksRemoteDataSourceImpl(firestore: sl()),
  );

  // Repository
  sl.registerLazySingleton<SavedBooksRepository>(
    () => SavedBooksRepositoryImpl(remoteDataSource: sl(), auth: sl()),
  );

  // BLoC
  sl.registerLazySingleton(() => SavedBooksBloc(repository: sl()));

  // ══════════════════════════════════════
  // Utils & Seeding
  // ══════════════════════════════════════
  sl.registerLazySingleton(() => MalayalamBookSeeder(firestore: sl()));
}
