import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../../../features/books/domain/entities/book_entity.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class FetchSavedBooksRequested extends ProfileEvent {
  final String userId;
  const FetchSavedBooksRequested(this.userId);

  @override
  List<Object> get props => [userId];
}

class FetchProfileDataRequested extends ProfileEvent {
  final String userId;
  const FetchProfileDataRequested(this.userId);

  @override
  List<Object> get props => [userId];
}

class SaveBookRequested extends ProfileEvent {
  final String userId;
  final BookEntity book;
  const SaveBookRequested(this.userId, this.book);

  @override
  List<Object> get props => [userId, book];
}

class UnsaveBookRequested extends ProfileEvent {
  final String userId;
  final String bookId;
  const UnsaveBookRequested(this.userId, this.bookId);

  @override
  List<Object> get props => [userId, bookId];
}

class UpdateReadingProgressRequested extends ProfileEvent {
  final String userId;
  final String bookId;
  final int currentPage;
  final int totalPages;

  const UpdateReadingProgressRequested({
    required this.userId,
    required this.bookId,
    required this.currentPage,
    required this.totalPages,
  });

  @override
  List<Object> get props => [userId, bookId, currentPage, totalPages];
}

class UpdateProfileRequested extends ProfileEvent {
  final String userId;
  final String? name;
  final String? bio;
  final String? photoUrl;

  const UpdateProfileRequested({
    required this.userId,
    this.name,
    this.bio,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [userId, name, bio, photoUrl];
}

class UpdateProfileImageRequested extends ProfileEvent {
  final String userId;
  final File imageFile;

  const UpdateProfileImageRequested({
    required this.userId,
    required this.imageFile,
  });

  @override
  List<Object> get props => [userId, imageFile];
}
