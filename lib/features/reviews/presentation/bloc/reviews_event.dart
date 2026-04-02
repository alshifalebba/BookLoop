import 'package:equatable/equatable.dart';
import '../../domain/entities/review_entity.dart';

abstract class ReviewsEvent extends Equatable {
  const ReviewsEvent();

  @override
  List<Object?> get props => [];
}

class FetchReviewsRequested extends ReviewsEvent {
  final String bookId;
  const FetchReviewsRequested(this.bookId);

  @override
  List<Object?> get props => [bookId];
}

class AddReviewRequested extends ReviewsEvent {
  final String bookId;
  final String bookTitle;
  final String bookCover;
  final ReviewEntity review;

  const AddReviewRequested({
    required this.bookId,
    required this.bookTitle,
    required this.bookCover,
    required this.review,
  });

  @override
  List<Object?> get props => [bookId, bookTitle, bookCover, review];
}
