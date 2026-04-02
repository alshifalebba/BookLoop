import 'package:get_it/get_it.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme/cubit/theme_cubit.dart';
import 'core/utils/theme_storage.dart';

import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/domain/usecases/auth_usecases.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/data/datasources/auth_remote_data_source.dart';

import 'features/books/presentation/bloc/books_bloc.dart';
import 'features/books/domain/usecases/book_usecases.dart';
import 'features/books/domain/repositories/books_repository.dart';
import 'features/books/data/repositories/books_repository_impl.dart';
import 'features/books/data/datasources/books_remote_data_source.dart';
import 'features/books/data/datasources/books_api_remote_data_source.dart';

import 'features/reviews/presentation/bloc/reviews_bloc.dart';
import 'features/reviews/domain/usecases/review_usecases.dart';
import 'features/reviews/domain/repositories/reviews_repository.dart';
import 'features/reviews/data/repositories/reviews_repository_impl.dart';
import 'features/reviews/data/datasources/reviews_remote_data_source.dart';

import 'features/chat/presentation/bloc/chat_bloc.dart';
import 'features/chat/domain/usecases/chat_usecases.dart';
import 'features/chat/domain/repositories/chat_repository.dart';
import 'features/chat/data/repositories/chat_repository_impl.dart';
import 'features/chat/data/datasources/chat_remote_data_source.dart';

import 'features/profile/presentation/bloc/profile_bloc.dart';
import 'features/profile/domain/usecases/profile_usecases.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/data/datasources/profile_remote_data_source.dart';
import 'features/profile/domain/usecases/update_reading_progress.dart';
import 'features/community/domain/usecases/community_usecases.dart';
import 'features/community/domain/repositories/community_repository.dart';
import 'features/community/data/repositories/community_repository_impl.dart';
import 'features/community/data/datasources/community_remote_data_source.dart';
import 'features/community/presentation/bloc/community_bloc.dart';

final sl = GetIt.instance; // sl is short for Service Locator

Future<void> init() async {
  // Features - Auth
  // Bloc
  sl.registerFactory(
    () => AuthBloc(
      loginUseCase: sl(),
      signUpUseCase: sl(),
      logoutUseCase: sl(),
      getCurrentUserUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => LoginUseCase(sl()));
  sl.registerLazySingleton(() => SignUpUseCase(sl()));
  sl.registerLazySingleton(() => LogoutUseCase(sl()));
  sl.registerLazySingleton(() => GetCurrentUserUseCase(sl()));

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(auth: sl(), firestore: sl()),
  );

  // Features - Books
  // Bloc
  sl.registerFactory(
    () => BooksBloc(
      getMalayalamBooksUseCase: sl(),
      searchBooksUseCase: sl(),
      getBookByIdUseCase: sl(),
      getApiBooksUseCase: sl(), // NEW
      searchApiBooksUseCase: sl(), // NEW
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetMalayalamBooksUseCase(sl()));
  sl.registerLazySingleton(() => SearchBooksUseCase(sl()));
  sl.registerLazySingleton(() => GetBookByIdUseCase(sl()));
  sl.registerLazySingleton(() => GetApiBooksUseCase(sl()));
  sl.registerLazySingleton(() => SearchApiBooksUseCase(sl()));

  // Repository
  sl.registerLazySingleton<BooksRepository>(
    () => BooksRepositoryImpl(
      firestoreDataSource: sl(),
      apiDataSource: sl(),
    ),
  );

  // Data sources
  sl.registerLazySingleton<BooksRemoteDataSource>(
    () => BooksRemoteDataSourceImpl(firestore: sl()),
  );
  sl.registerLazySingleton<BooksApiRemoteDataSource>(
    () => BooksApiRemoteDataSourceImpl(client: sl()),
  );

  // Features - Reviews
  // Bloc
  sl.registerFactory(
    () => ReviewsBloc(
      getReviewsUseCase: sl(),
      addReviewUseCase: sl(),
      logActivityUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetReviewsUseCase(sl()));
  sl.registerLazySingleton(() => AddReviewUseCase(sl()));
  sl.registerLazySingleton(() => GetUserReviewsUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ReviewsRepository>(
    () => ReviewsRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ReviewsRemoteDataSource>(
    () => ReviewsRemoteDataSourceImpl(firestore: sl()),
  );

  // Features - Chat
  // Bloc
  sl.registerFactory(
    () => ChatBloc(
      getMessagesUseCase: sl(),
      sendMessageUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetMessagesUseCase(sl()));
  sl.registerLazySingleton(() => SendMessageUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(firestore: sl()),
  );

  // Features - Profile
  // Bloc
  sl.registerFactory(
    () => ProfileBloc(
      getSavedBooksUseCase: sl(),
      saveBookUseCase: sl(),
      unsaveBookUseCase: sl(),
      getUserReviewsUseCase: sl(),
      updateReadingProgressUseCase: sl(),
      updateProfileUseCase: sl(),
      uploadProfileImageUseCase: sl(),
      logActivityUseCase: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetSavedBooksUseCase(sl()));
  sl.registerLazySingleton(() => SaveBookUseCase(sl()));
  sl.registerLazySingleton(() => UnsaveBookUseCase(sl()));
  sl.registerLazySingleton(() => UpdateReadingProgressUseCase(sl()));
  sl.registerLazySingleton(() => UpdateProfileUseCase(sl()));
  sl.registerLazySingleton(() => UploadProfileImageUseCase(sl()));

  // Repository
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(remoteDataSource: sl()),
  );

  // Data sources
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(
      firestore: sl(),
      storage: sl(),
    ),
  );

  // Core - Theme
  sl.registerLazySingleton(() => ThemeStorage(sl()));
  sl.registerFactory(() => ThemeCubit(sl()));

  // Features - Community
  sl.registerLazySingleton(() => GetActivitiesUseCase(sl()));
  sl.registerLazySingleton(() => LogActivityUseCase(sl()));
  sl.registerLazySingleton(() => CreateCommunityUseCase(sl()));
  sl.registerLazySingleton(() => GetCommunitiesUseCase(sl()));

  sl.registerLazySingleton<CommunityRepository>(
    () => CommunityRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton<CommunityRemoteDataSource>(
    () => CommunityRemoteDataSourceImpl(firestore: sl()),
  );

  sl.registerFactory(
    () => CommunityBloc(
      getActivitiesUseCase: sl(),
      getCommunitiesUseCase: sl(),
      createCommunityUseCase: sl(),
    ),
  );

  //! External
  sl.registerLazySingleton(() => http.Client());
  
  // Firebase
  await Firebase.initializeApp();
  sl.registerLazySingleton(() => FirebaseAuth.instance);
  sl.registerLazySingleton(() => FirebaseFirestore.instance);
  sl.registerLazySingleton(() => FirebaseStorage.instance);

  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
}
