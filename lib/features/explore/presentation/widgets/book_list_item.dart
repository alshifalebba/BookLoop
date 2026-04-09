import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../../home/domain/entities/book_entity.dart';
import '../../../profile/presentation/bloc/saved_books_bloc.dart';
import '../../../profile/presentation/bloc/saved_books_event.dart';
import '../../../profile/presentation/bloc/saved_books_state.dart';
import '../../../profile/domain/entities/saved_book_entity.dart';

class BookListItem extends StatelessWidget {
  final BookEntity book;

  const BookListItem({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => context.push('/book-details', extra: book),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(5),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Cover ───
            Hero(
              tag: 'book-${book.id}',
              child: BookCoverWidget(
                book: book,
                width: 80,
                height: 120,
                borderRadius: 8,
              ),
            ),
            const SizedBox(width: 16),
            // ─── Details ───
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodyLarge.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    book.authors.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.bodySmall.copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: 8),
                  if (book.rating != null)
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(
                          book.rating.toString(),
                          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  const SizedBox(height: 8),
                  Text(
                    book.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
            
            // ─── Bookmark Toggle ───
            BlocBuilder<SavedBooksBloc, SavedBooksState>(
              builder: (context, state) {
                final bool isSaved = state is SavedBooksLoaded && 
                                   state.savedBookIds.contains(book.id);
                
                return IconButton(
                  icon: Icon(
                    isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                    color: isSaved ? AppColors.primary : AppColors.textSecondary.withAlpha(100),
                  ),
                  onPressed: () {
                    context.read<SavedBooksBloc>().add(
                      ToggleSaveBookRequested(
                        SavedBookEntity(
                          id: book.id,
                          title: book.title,
                          author: book.authors.isNotEmpty ? book.authors.first : 'Unknown',
                          coverImage: book.thumbnailUrl,
                          rating: book.rating ?? 0.0,
                          source: book.source,
                          savedAt: DateTime.now(),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
