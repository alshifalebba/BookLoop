import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/books/domain/entities/book_entity.dart';

import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/signup_page.dart';
import '../../features/auth/presentation/pages/splash_screen.dart';
import '../../features/books/presentation/pages/book_details_page.dart';
import '../../features/books/presentation/bloc/books_bloc.dart';
import '../../features/reviews/presentation/pages/reviews_page.dart';
import '../../features/reviews/presentation/bloc/reviews_bloc.dart';
import '../../features/chat/presentation/pages/chat_page.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/profile/presentation/pages/edit_profile_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/books/presentation/pages/main_nav_page.dart';
import '../../features/community/presentation/bloc/community_bloc.dart';
import '../../features/community/presentation/bloc/community_event.dart';
import '../../features/community/presentation/pages/create_community_page.dart';
import '../../injection_container.dart' as di;

class AppRouter {
  static const String root = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String home = '/home';

  static final GoRouter router = GoRouter(
    initialLocation: root,
    routes: [
      GoRoute(
        path: root,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: signup,
        builder: (context, state) => const SignupPage(),
      ),
      GoRoute(
        path: home,
        builder: (context, state) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => di.sl<BooksBloc>()),
            BlocProvider(create: (context) => di.sl<CommunityBloc>()..add(FetchActivitiesRequested())..add(FetchCommunitiesRequested())),
          ],
          child: const MainNavPage(),
        ),
      ),
      // Real Book Details
      GoRoute(
        path: '/book/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final book = state.extra as BookEntity?;
          return BlocProvider(
            create: (context) => di.sl<BooksBloc>(),
            child: BookDetailsPage(bookId: id, initialBook: book),
          );
        },
      ),
      // Real Book Reviews
      GoRoute(
        path: '/book/:id/reviews',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final book = state.extra as BookEntity?;
          return BlocProvider(
            create: (context) => di.sl<ReviewsBloc>(),
            child: ReviewsPage(
              bookId: id,
              bookTitle: book?.title ?? 'Unknown',
              bookCover: book?.coverImage ?? '',
            ),
          );
        },
      ),
      // Real Book Chat
      GoRoute(
        path: '/book/:id/chat',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return BlocProvider(
            create: (context) => di.sl<ChatBloc>(),
            child: ChatPage(bookId: id),
          );
        },
      ),
      // Real Profile
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
      // Real Settings
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
      // Real Edit Profile
      GoRoute(
        path: '/edit-profile',
        builder: (context, state) => const EditProfilePage(),
      ),
      GoRoute(
        path: '/create-community',
        builder: (context, state) => BlocProvider.value(
          value: di.sl<CommunityBloc>(),
          child: const CreateCommunityPage(),
        ),
      ),
    ],
  );
}

class PlaceholderScreen extends StatelessWidget {
  final String title;
  const PlaceholderScreen({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(child: Text('$title Screen Placeholder')),
    );
  }
}
