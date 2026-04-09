import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../domain/entities/book_entity.dart';
import '../../../profile/presentation/bloc/saved_books_bloc.dart';
import '../../../profile/presentation/bloc/saved_books_event.dart';
import '../../../profile/presentation/bloc/saved_books_state.dart';
import '../../../profile/domain/entities/saved_book_entity.dart';

class BookCard extends StatelessWidget {
  final BookEntity book;
  final VoidCallback? onTap;

  const BookCard({super.key, required this.book, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap ?? () => context.push('/book-details', extra: book),
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Book Cover
            Expanded(
              child: Stack(
                children: [
                  Hero(
                    tag: 'book-${book.id}',
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary.withAlpha(20), width: 1),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withAlpha(30),
                            blurRadius: 15,
                            spreadRadius: 2,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: BookCoverWidget(
                        book: book,
                        height: 200,
                        width: double.infinity,
                        borderRadius: 12,
                      ),
                    ),
                  ),

                  // Bookmark Toggle
                  Positioned(
                    top: 8,
                    right: 8,
                    child: BlocBuilder<SavedBooksBloc, SavedBooksState>(
                      builder: (context, state) {
                        final bool isSaved = state is SavedBooksLoaded && 
                                           state.savedBookIds.contains(book.id);
                        
                        return GestureDetector(
                          onTap: () {
                            context.read<SavedBooksBloc>().add(
                              ToggleSaveBookRequested(
                                SavedBookEntity(
                                  id: book.id,
                                  title: book.title,
                                  author: book.authors.first,
                                  coverImage: book.thumbnailUrl,
                                  rating: book.rating ?? 0.0,
                                  source: book.source,
                                  savedAt: DateTime.now(),
                                ),
                              ),
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withAlpha(200),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withAlpha(20),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                              size: 18,
                              color: isSaved ? AppColors.primary : AppColors.textSecondary,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            // Title
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            // Author
            Text(
              book.authors.join(', '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.bodySmall.copyWith(
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 4),
            // Rating
            Row(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 14),
                const SizedBox(width: 2),
                Text(
                  book.rating?.toString() ?? '4.5',
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
