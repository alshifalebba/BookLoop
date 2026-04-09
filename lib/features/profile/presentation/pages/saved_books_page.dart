import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../presentation/bloc/saved_books_bloc.dart';
import '../../presentation/bloc/saved_books_state.dart';
import '../../presentation/bloc/saved_books_event.dart';
import '../../../explore/presentation/widgets/book_list_item.dart';
import '../../../home/domain/entities/book_entity.dart';

class SavedBooksPage extends StatelessWidget {
  const SavedBooksPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Saved Books'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.textPrimary,
        centerTitle: true,
      ),
      body: BlocBuilder<SavedBooksBloc, SavedBooksState>(
        builder: (context, state) {
          if (state is SavedBooksLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is SavedBooksError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(state.message, textAlign: TextAlign.center),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: () => context.read<SavedBooksBloc>().add(const FetchSavedBooksRequested()),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (state is SavedBooksLoaded) {
            if (state.books.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withAlpha(20),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.bookmark_border_rounded, size: 64, color: AppColors.primary),
                    ),
                    const SizedBox(height: 24),
                    Text('Your library is empty.', style: AppTextStyles.heading3),
                    const SizedBox(height: 8),
                    Text(
                      'Any books you save will appear here.',
                      style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 32),
                    TextButton.icon(
                      onPressed: () => context.go('/explore'),
                      icon: const Icon(Icons.explore_outlined),
                      label: const Text('Explore Books'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(24),
              itemCount: state.books.length,
              itemBuilder: (context, index) {
                final savedBook = state.books[index];
                // Convert SavedBookEntity back to BookEntity for the widget
                final book = BookEntity(
                  id: savedBook.id,
                  title: savedBook.title,
                  authors: [savedBook.author],
                  thumbnailUrl: savedBook.coverImage,
                  rating: savedBook.rating,
                  description: '', // Not stored in snippet to save space
                  source: savedBook.source,
                );
                
                return BookListItem(book: book);
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
