import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Shell Navigation
import '../features/home/presentation/pages/home_page.dart';
import '../features/explore/presentation/pages/explore_page.dart';
import '../features/discussions/presentation/pages/discussions_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';

// Auth Pages
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/signup_page.dart';

// Functional Pages
import '../features/discussions/presentation/pages/create_discussion_page.dart';
import '../features/discussions/presentation/pages/discussion_details_page.dart';
import '../features/home/presentation/pages/book_details_page.dart';
import '../features/chat/presentation/pages/book_chat_page.dart';
import '../features/profile/presentation/pages/personal_info_page.dart';
import '../features/profile/presentation/pages/saved_books_page.dart';
import '../features/profile/presentation/pages/security_privacy_page.dart';
import '../features/profile/presentation/pages/about_app_page.dart';
import '../features/home/presentation/pages/see_all_page.dart';

// BLoCs
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/home/domain/entities/book_entity.dart';
import '../features/discussions/domain/entities/discussion_entity.dart';

class AppRouter {
  static final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final GoRouter router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/home', // Updated to match user expectation
    routes: [
      // ══════════════════════════════════════
      // Auth Routes
      // ══════════════════════════════════════
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignupPage(),
      ),

      // ══════════════════════════════════════
      // Main App Shell (Bottom Nav)
      // ══════════════════════════════════════
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return Scaffold(
            body: child,
            bottomNavigationBar: _BottomNavBar(currentPath: state.matchedLocation),
          );
        },
        routes: [
          GoRoute(
            path: '/home', // Updated from '/' to '/home'
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/explore',
            builder: (context, state) => const ExplorePage(),
          ),
          GoRoute(
            path: '/discussions',
            builder: (context, state) => const DiscussionsPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),

      // ══════════════════════════════════════
      // Full Screen Functional Routes
      // ══════════════════════════════════════
      GoRoute(
        path: '/create-discussion',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const CreateDiscussionPage(),
      ),
      GoRoute(
        path: '/discussion-details',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final discussion = state.extra as DiscussionEntity;
          return DiscussionDetailsPage(discussion: discussion);
        },
      ),
      GoRoute(
        path: '/edit-profile',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const PersonalInformationPage(),
      ),
      GoRoute(
        path: '/saved-books',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SavedBooksPage(),
      ),
      GoRoute(
        path: '/security',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const SecurityPrivacyPage(),
      ),
      GoRoute(
        path: '/about',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const AboutAppPage(),
      ),
      GoRoute(
        path: '/book-details',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final book = state.extra as BookEntity;
          return BookDetailsPage(book: book);
        },
      ),
      GoRoute(
        path: '/book-chat',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final book = state.extra as BookEntity;
          return BookChatPage(book: book);
        },
      ),
      GoRoute(
        path: '/see-all',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) {
          final args = state.extra as Map<String, dynamic>;
          final title = args['title'] as String;
          final books = args['books'] as List<BookEntity>;
          return SeeAllPage(title: title, books: books);
        },
      ),
    ],
    // ══════════════════════════════════════
    // Auth Redirect Logic (Handles Persistence)
    // ══════════════════════════════════════
    redirect: (context, state) {
      final authState = context.read<AuthBloc>().state;
      final bool loggingIn = state.matchedLocation == '/login' || state.matchedLocation == '/signup';

      // While checking auth on startup, don't redirect yet
      if (authState is AuthInitial || authState is AuthLoading) {
        return null;
      }

      if (authState is Unauthenticated) {
        return loggingIn ? null : '/login';
      }

      if (authState is Authenticated) {
        if (loggingIn) return '/home';
      }

      return null;
    },
  );
}

class _BottomNavBar extends StatelessWidget {
  final String currentPath;
  const _BottomNavBar({required this.currentPath});

  @override
  Widget build(BuildContext context) {
    int currentIndex = 0;
    if (currentPath.startsWith('/explore')) currentIndex = 1;
    if (currentPath.startsWith('/discussions')) currentIndex = 2;
    if (currentPath.startsWith('/profile')) currentIndex = 3;

    return BottomNavigationBar(
      currentIndex: currentIndex,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: Theme.of(context).primaryColor,
      unselectedItemColor: Colors.grey,
      showUnselectedLabels: true,
      onTap: (index) {
        switch (index) {
          case 0: context.go('/home'); break;
          case 1: context.go('/explore'); break;
          case 2: context.go('/discussions'); break;
          case 3: context.go('/profile'); break;
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home_rounded), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.explore_outlined), activeIcon: Icon(Icons.explore_rounded), label: 'Explore'),
        BottomNavigationBarItem(icon: Icon(Icons.forum_outlined), activeIcon: Icon(Icons.forum_rounded), label: 'Community'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), activeIcon: Icon(Icons.person_rounded), label: 'Profile'),
      ],
    );
  }
}
