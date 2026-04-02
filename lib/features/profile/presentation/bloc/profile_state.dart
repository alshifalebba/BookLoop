import 'package:equatable/equatable.dart';
import '../../../../features/books/domain/entities/book_entity.dart';

enum ProfileStatus { initial, loading, success, error }

class ProfileState extends Equatable {
  final ProfileStatus status;
  final List<BookEntity> savedBooks;
  final int reviewsCount;
  final String errorMessage;

  const ProfileState({
    this.status = ProfileStatus.initial,
    this.savedBooks = const [],
    this.reviewsCount = 0,
    this.errorMessage = '',
  });

  ProfileState copyWith({
    ProfileStatus? status,
    List<BookEntity>? savedBooks,
    int? reviewsCount,
    String? errorMessage,
  }) {
    return ProfileState(
      status: status ?? this.status,
      savedBooks: savedBooks ?? this.savedBooks,
      reviewsCount: reviewsCount ?? this.reviewsCount,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool isBookSaved(String bookId) {
    return savedBooks.any((book) => book.id == bookId);
  }

  @override
  List<Object?> get props => [status, savedBooks, errorMessage];
}
