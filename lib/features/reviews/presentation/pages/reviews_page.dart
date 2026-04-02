import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/reviews_bloc.dart';
import '../bloc/reviews_event.dart';
import '../bloc/reviews_state.dart';
import '../widgets/review_card.dart';
import '../widgets/add_review_sheet.dart';

class ReviewsPage extends StatefulWidget {
  final String bookId;
  final String bookTitle;
  final String bookCover;

  const ReviewsPage({
    super.key,
    required this.bookId,
    required this.bookTitle,
    required this.bookCover,
  });

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  @override
  void initState() {
    super.initState();
    context.read<ReviewsBloc>().add(FetchReviewsRequested(widget.bookId));
  }

  void _showAddReviewSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => AddReviewSheet(
        bookId: widget.bookId,
        bookTitle: widget.bookTitle,
        bookCover: widget.bookCover,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Reviews'),
      ),
      body: BlocBuilder<ReviewsBloc, ReviewsState>(
        builder: (context, state) {
          if (state is ReviewsLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ReviewsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(state.message),
                  TextButton(
                    onPressed: () => context.read<ReviewsBloc>().add(FetchReviewsRequested(widget.bookId)),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          } else if (state is ReviewsLoaded || state is ReviewSubmissionInProgress || state is ReviewSubmissionSuccess) {
            final reviews = (state is ReviewsLoaded) ? state.reviews : (context.read<ReviewsBloc>().state as ReviewsLoaded).reviews;

            if (reviews.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.rate_review_outlined, size: 64, color: AppColors.textLight.withValues(alpha: 0.5)),
                    const SizedBox(height: 16),
                    const Text('No reviews yet. Be the first to share your thoughts!'),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _showAddReviewSheet,
                      child: const Text('Write a Review'),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: reviews.length,
              itemBuilder: (context, index) {
                final review = reviews[index];
                return ReviewCard(review: review);
              },
            );
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddReviewSheet,
        label: const Text('Write a Review'),
        icon: const Icon(Icons.edit),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
    );
  }
}
