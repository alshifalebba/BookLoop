import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/book_cover_widget.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../domain/entities/book_entity.dart';
import '../../../profile/presentation/bloc/saved_books_bloc.dart';
import '../../../profile/presentation/bloc/saved_books_event.dart';
import '../../../profile/presentation/bloc/saved_books_state.dart';
import '../../../profile/domain/entities/saved_book_entity.dart';

class BookDetailsPage extends StatelessWidget {
  final BookEntity book;

  const BookDetailsPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // App Bar with Hero Image
          SliverAppBar(
            expandedHeight: 450,
            pinned: true,
            backgroundColor: AppColors.primary,
            actions: [
              BlocBuilder<SavedBooksBloc, SavedBooksState>(
                builder: (context, state) {
                  final bool isSaved = state is SavedBooksLoaded && 
                                     state.savedBookIds.contains(book.id);
                  return IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black26,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                        color: Colors.white,
                      ),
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
              const SizedBox(width: 8),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(
                    tag: 'book-${book.id}',
                    child: BookCoverWidget(
                      book: book,
                      height: 450,
                      width: double.infinity,
                      borderRadius: 0,
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black26,
                          Colors.transparent,
                          Colors.black87,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Book Information
          SliverPadding(
            padding: const EdgeInsets.all(24.0),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Metadata Row (Source & Pages)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: book.source == 'api' ? AppColors.info.withAlpha(50) : AppColors.secondary.withAlpha(50),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        book.source == 'api' ? 'Discovery Bloom' : 'Malayalam Collection',
                        style: AppTextStyles.bodySmall.copyWith(
                          color: book.source == 'api' ? Colors.blue[800] : Colors.deepPurple[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        const Icon(Icons.bookmark_border_rounded, color: AppColors.primary, size: 20),
                        const SizedBox(width: 4),
                        Text(
                          '${book.pageCount ?? "?"} pages',
                          style: AppTextStyles.bodySmall.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Title & Author
                Text(book.title, style: AppTextStyles.heading1),
                const SizedBox(height: 8),
                Text(
                  'by ${book.authors.join(", ")}',
                  style: AppTextStyles.bodyLarge.copyWith(color: AppColors.textSecondary),
                ),
                
                const SizedBox(height: 24),
                
                // Stats Card
                _buildStatsCard(),

                const SizedBox(height: 32),

                // Publisher & Year Info (New)
                if (book.publisher != null || book.publishedYear != null) ...[
                  Row(
                    children: [
                      _buildInfoChip(Icons.business_rounded, book.publisher ?? 'Unknown Publisher'),
                      const SizedBox(width: 12),
                      _buildInfoChip(Icons.calendar_today_rounded, book.publishedYear?.toString() ?? 'N/A'),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                
                // Description
                Text('Overview', style: AppTextStyles.heading2),
                const SizedBox(height: 12),
                Text(
                  book.description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                    height: 1.6,
                    letterSpacing: 0.2,
                  ),
                ),

                // Personal Thoughts Section (New)
                if (book.thoughts != null && book.thoughts!.isNotEmpty) ...[
                  const SizedBox(height: 32),
                  Text('Personal Thoughts', style: AppTextStyles.heading2),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withAlpha(20)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(10),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.format_quote_rounded, color: AppColors.primaryLight, size: 32),
                        Text(
                          book.thoughts!,
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontStyle: FontStyle.italic,
                            color: AppColors.textPrimary.withAlpha(200),
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 40),
                
                // Community Portal
                _buildCommunityPortal(context),
                
                const SizedBox(height: 60),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider.withAlpha(50)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: AppColors.primary),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.bold),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.divider.withAlpha(50)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(child: _buildStatItem(Icons.star_rounded, book.rating?.toString() ?? 'N/A', 'Rating')),
          Container(height: 30, width: 1, color: AppColors.divider),
          Expanded(child: _buildStatItem(Icons.language_rounded, book.language ?? 'English', 'Language')),
          Container(height: 30, width: 1, color: AppColors.divider),
          Expanded(child: _buildStatItem(Icons.category_rounded, book.category ?? 'General', 'Genre')),
        ],
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: AppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.bold),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(color: AppColors.textLight),
          overflow: TextOverflow.ellipsis,
          maxLines: 1,
        ),
      ],
    );
  }

  Widget _buildCommunityPortal(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.primary.withAlpha(15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.primary.withAlpha(30)),
      ),
      child: Column(
        children: [
          const Icon(Icons.forum_rounded, size: 48, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Book Discussion Room',
            style: AppTextStyles.heading2.copyWith(color: AppColors.primaryDark),
          ),
          const SizedBox(height: 8),
          Text(
            'Talk about this book with the community. Share quotes, opinions, and reactions!',
            textAlign: TextAlign.center,
            style: AppTextStyles.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          CustomButton(
            text: 'Join Conversation',
            onPressed: () => context.push('/book-chat', extra: book),
          ),
        ],
      ),
    );
  }
}
