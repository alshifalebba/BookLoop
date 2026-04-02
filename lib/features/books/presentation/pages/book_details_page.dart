import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/book_entity.dart';
import '../bloc/books_bloc.dart';
import '../bloc/books_event.dart';
import '../bloc/books_state.dart';
import '../widgets/book_cover.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../../features/profile/presentation/bloc/profile_bloc.dart';
import '../../../../features/profile/presentation/bloc/profile_event.dart';
import '../../../../features/profile/presentation/bloc/profile_state.dart';
import '../../../../features/profile/presentation/widgets/progress_update_sheet.dart';

class BookDetailsPage extends StatefulWidget {
  final String bookId;
  final BookEntity? initialBook;
  const BookDetailsPage({super.key, required this.bookId, this.initialBook});

  @override
  State<BookDetailsPage> createState() => _BookDetailsPageState();
}

class _BookDetailsPageState extends State<BookDetailsPage> {
  @override
  void initState() {
    super.initState();
    if (widget.initialBook != null) {
      // If we have the full object, select it immediately
      context.read<BooksBloc>().add(SelectBook(widget.initialBook!));
      
      // Only fetch from Firestore if it's a Firestore book we need fresh data for
      // API books already have all the info we need passed in.
      if (widget.initialBook!.source == 'firestore') {
        context.read<BooksBloc>().add(FetchBookByIdRequested(widget.bookId));
      }
    } else {
      // Fallback for deep links without the extra object
      context.read<BooksBloc>().add(FetchBookByIdRequested(widget.bookId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<BooksBloc, BooksState>(
        builder: (context, state) {
          if (state.status == BooksStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state.status == BooksStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
                  const SizedBox(height: 24),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      state.errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (state.errorMessage.contains('unavailable')) 
                    ElevatedButton.icon(
                      onPressed: () => context.read<BooksBloc>().add(FetchBookByIdRequested(widget.bookId)),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Connection'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    )
                  else
                    TextButton(
                      onPressed: () => context.pop(),
                      child: const Text('Go Back'),
                    ),
                ],
              ),
            );
          } else if (state is BookDetailsLoaded && state.selectedBook != null) {
            final book = state.selectedBook!;
            return CustomScrollView(
              slivers: [
                _buildAppBar(context, book),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildMainInfo(context, book),
                        const SizedBox(height: 32),
                        _buildSectionTitle(context, 'Description'),
                        const SizedBox(height: 12),
                        Text(
                          book.description,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                            height: 1.6,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 40),
                        _buildActionButtons(context, book),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, BookEntity book) {
    return SliverAppBar(
      expandedHeight: 400,
      pinned: true,
      backgroundColor: AppColors.primary,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        onPressed: () => context.pop(),
      ),
      actions: [
        BlocBuilder<ProfileBloc, ProfileState>(
          builder: (context, profileState) {
            final isSaved = profileState.isBookSaved(book.id);
            return IconButton(
              icon: Icon(
                isSaved ? Icons.bookmark : Icons.bookmark_border,
                color: Colors.white,
              ),
              onPressed: () {
                final authState = context.read<AuthBloc>().state;
                if (authState is Authenticated) {
                  if (isSaved) {
                    context.read<ProfileBloc>().add(UnsaveBookRequested(authState.user.uid, book.id));
                  } else {
                    context.read<ProfileBloc>().add(SaveBookRequested(authState.user.uid, book));
                  }
                }
              },
            );
          },
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            // Blurred background or gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black26, Colors.black87],
                ),
              ),
            ),
            // Hero Image
            Center(
              child: BookCover(
                imageUrl: book.coverImage,
                title: book.title,
                width: 200,
                height: 300,
                heroTag: 'book_cover_${book.id}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainInfo(BuildContext context, BookEntity book) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'by ${book.author}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star, color: AppColors.accent, size: 20),
                  const SizedBox(width: 4),
                  Text(
                    book.averageRating.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            _buildChip(book.genre),
            _buildChip('${book.reviewCount} Reviews'),
          ],
        ),
      ],
    );
  }

  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.border.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, BookEntity book) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        final isSaved = profileState.isBookSaved(book.id);
        
        return Column(
          children: [
            if (isSaved) 
              Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: ElevatedButton.icon(
                  onPressed: () {
                    final authState = context.read<AuthBloc>().state;
                    if (authState is Authenticated) {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (_) => ProgressUpdateSheet(
                          book: profileState.savedBooks.firstWhere((b) => b.id == book.id),
                          onUpdate: (currentPage, totalPages) {
                            context.read<ProfileBloc>().add(UpdateReadingProgressRequested(
                              userId: authState.user.uid,
                              bookId: book.id,
                              currentPage: currentPage,
                              totalPages: totalPages,
                            ));
                          },
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.edit_note),
                  label: const Text('Update Reading Progress'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 56),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ElevatedButton.icon(
              onPressed: () => context.push('/book/${book.id}/chat'),
              icon: const Icon(Icons.chat_bubble_outline),
              label: const Text('Join Discussion Chat'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.push('/book/${book.id}/reviews'),
              icon: const Icon(Icons.star_outline),
              label: const Text('View All Reviews'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
                side: const BorderSide(color: AppColors.primary),
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        );
      }
    );
  }
}
