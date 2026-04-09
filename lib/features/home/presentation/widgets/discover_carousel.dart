import 'package:flutter/material.dart';
import '../../domain/entities/book_entity.dart';
import 'book_card.dart';

class DiscoverCarousel extends StatelessWidget {
  final List<BookEntity> books;

  const DiscoverCarousel({super.key, required this.books});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: books.length,
        itemBuilder: (context, index) {
          return BookCard(book: books[index]);
        },
      ),
    );
  }
}
