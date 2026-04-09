import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_strings.dart';
import 'navigation/app_router.dart';
import 'core/di/injection_container.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/home/presentation/bloc/home_bloc.dart';
import 'features/explore/presentation/bloc/explore_bloc.dart';
import 'features/discussions/presentation/bloc/discussion_bloc.dart';
import 'features/profile/presentation/bloc/saved_books_bloc.dart';
import 'features/profile/presentation/bloc/saved_books_event.dart';

/// Root widget of BookLoop.
class BookLoopApp extends StatelessWidget {
  const BookLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()..add(const CheckAuthRequested())),
        BlocProvider(create: (_) => sl<HomeBloc>()),
        BlocProvider(create: (_) => sl<ExploreBloc>()),
        BlocProvider(create: (_) => sl<DiscussionBloc>()),
        BlocProvider(create: (_) => sl<SavedBooksBloc>()..add(const FetchSavedBooksRequested())),
      ],
      child: MaterialApp.router(
        title: AppStrings.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        routerConfig: AppRouter.router,
      ),
    );
  }
}
