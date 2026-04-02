import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:bookloop/core/constants/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../bloc/books_bloc.dart';
import '../bloc/books_event.dart';
import '../bloc/books_state.dart';
import '../widgets/book_cover.dart';
import '../widgets/book_card.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_state.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Load both standard API books and the Malayalam collection on startup
    context.read<BooksBloc>().add(FetchApiBooksRequested());
    context.read<BooksBloc>().add(FetchMalayalamBooksRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchSubmit(String value) {
    if (value.trim().isNotEmpty) {
      context.read<BooksBloc>().add(SearchApiBooksRequested(value.trim()));
    } else {
      context.read<BooksBloc>().add(SearchApiBooksRequested(''));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('BookLoop', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is Authenticated) {
                return Padding(
                  padding: const EdgeInsets.only(right: 16.0),
                  child: GestureDetector(
                    onTap: () => context.push('/profile'),
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      child: Text(
                        state.user.name[0].toUpperCase(),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.primary),
                      ),
                    ),
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.person_outline),
                onPressed: () => context.push('/profile'),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<BooksBloc>().add(FetchApiBooksRequested());
          context.read<BooksBloc>().add(FetchMalayalamBooksRequested());
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sticky Search Bar
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).appBarTheme.backgroundColor,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.shadow.withValues(alpha: 0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 24.0),
                child: TextField(
                  controller: _searchController,
                  onSubmitted: _onSearchSubmit,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search for books or authors...',
                    prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _searchController.clear();
                        context.read<BooksBloc>().add(SearchApiBooksRequested(''));
                      },
                    ),
                    filled: true,
                    // Remove fixed color to use theme background
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
              
              // Phase D: Reading Now Section
              BlocBuilder<ProfileBloc, ProfileState>(
                builder: (context, profileState) {
                  final readingBooks = profileState.savedBooks
                      .where((b) => b.currentPage > 0 && b.currentPage < b.totalPages)
                      .toList();
                  
                  if (readingBooks.isEmpty) return const SizedBox.shrink();

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Reading Now',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                                // Color will be inherited from theme
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push('/profile'),
                              child: const Text('View All'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 220,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          scrollDirection: Axis.horizontal,
                          itemCount: readingBooks.length,
                          itemBuilder: (context, index) {
                            final book = readingBooks[index];
                            final progress = book.currentPage / book.totalPages;
                            
                            return GestureDetector(
                              onTap: () => context.push('/book/${book.id}', extra: book),
                              child: Container(
                                width: 140,
                                margin: const EdgeInsets.symmetric(horizontal: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: BookCover(
                                        imageUrl: book.coverImage,
                                        title: book.title,
                                        heroTag: 'book_home_${book.id}',
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: LinearProgressIndicator(
                                        value: progress,
                                        backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                                        minHeight: 6,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      book.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                    ),
                                    Text(
                                      '${(progress * 100).toInt()}% completed',
                                      style: TextStyle(color: AppColors.textLight, fontSize: 11),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 32),
                    ],
                  );
                },
              ),
              
              // Malayalam Collection Highlights (Firestore)
              BlocBuilder<BooksBloc, BooksState>(
                builder: (context, state) {
                  if (state.malayalamBooks.isEmpty) {
                    return const SizedBox.shrink(); // Hide if completely empty
                  }
                  
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          'Malayalam Classics',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 260, // Fixed height for section
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          scrollDirection: Axis.horizontal,
                          itemCount: state.malayalamBooks.length,
                          itemBuilder: (context, index) {
                            final book = state.malayalamBooks[index];
                            return GestureDetector(
                              onTap: () => context.push('/book/${book.id}', extra: book),
                              child: Container(
                                width: 120, // Fixed width
                                margin: const EdgeInsets.symmetric(horizontal: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: BookCover(
                                        imageUrl: book.coverImage,
                                        title: book.title,
                                        heroTag: 'book_cover_${book.id}',
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      book.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      book.author,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  );
                },
              ),

              // Discover Books Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  'Discover Books',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    // Color will be inherited from theme
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // API Books Vertical List
              BlocBuilder<BooksBloc, BooksState>(
                builder: (context, state) {
                  if (state.status == BooksStatus.loading) {
                    return const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  } 
                  
                  if (state.status == BooksStatus.error) {
                    final isNetworkError = state.errorMessage.toLowerCase().contains('internet') ||
                        state.errorMessage.toLowerCase().contains('connection') ||
                        state.errorMessage.toLowerCase().contains('network') ||
                        state.errorMessage.toLowerCase().contains('timed out');
                    return Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(
                              isNetworkError ? Icons.wifi_off_outlined : Icons.error_outline,
                              size: 52,
                              color: AppColors.error,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              state.errorMessage,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(height: 20),
                            ElevatedButton.icon(
                              onPressed: () => context.read<BooksBloc>().add(FetchApiBooksRequested()),
                              icon: const Icon(Icons.refresh, size: 18),
                              label: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  
                  final books = state.apiBooks;
                  if (books.isEmpty && state.status == BooksStatus.success) {
                    return const Padding(
                      padding: EdgeInsets.all(32.0),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.search_off, size: 64, color: AppColors.textLight),
                            SizedBox(height: 16),
                            Text('No books found for your query.'),
                          ],
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: books.length,
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return BookCard(
                        book: book,
                        onTap: () => context.push('/book/${book.id}', extra: book),
                      );
                    },
                  );
                },
              ),
              
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
