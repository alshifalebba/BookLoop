import 'package:flutter/material.dart';
import '../theme/app_text_styles.dart';
import 'cached_image_widget.dart';
import '../../features/home/domain/entities/book_entity.dart';

/// A premium, specialized book cover widget that handles network images 
/// and generates high-fidelity local fallbacks if the image is missing.
class BookCoverWidget extends StatelessWidget {
  final BookEntity book;
  final double? width;
  final double? height;
  final double borderRadius;
  final BoxFit fit;

  const BookCoverWidget({
    super.key,
    required this.book,
    this.width,
    this.height,
    this.borderRadius = 12,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return CachedImageWidget(
      imageUrl: book.thumbnailUrl,
      width: width,
      height: height,
      borderRadius: borderRadius,
      fit: fit,
      errorWidget: GeneratedBookCover(
        book: book,
        width: width,
        height: height,
        borderRadius: borderRadius,
      ),
    );
  }
}

/// A locally-rendered book cover that uses title and author on a 
/// pastel gradient background.
class GeneratedBookCover extends StatelessWidget {
  final BookEntity book;
  final double? width;
  final double? height;
  final double borderRadius;

  const GeneratedBookCover({
    super.key,
    required this.book,
    this.width,
    this.height,
    this.borderRadius = 12,
  });

  @override
  Widget build(BuildContext context) {
    // Generate a deterministic color based on the book title's hash
    final Color pastelColor = _getPastelColor(book.title);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            pastelColor,
            pastelColor.withAlpha(180),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(20),
            blurRadius: 8,
            offset: const Offset(2, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle "Spine" texture
          Position(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 8,
              decoration: BoxDecoration(
                color: Colors.black.withAlpha(10),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(borderRadius),
                  bottomLeft: Radius.circular(borderRadius),
                ),
              ),
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Title
                Expanded(
                  child: Center(
                    child: Text(
                      book.title,
                      textAlign: TextAlign.center,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.bold,
                        fontSize: (width != null && width! < 100) ? 10 : 16,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Author
                Text(
                  book.authors.isNotEmpty ? book.authors.first : 'Unknown',
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption.copyWith(
                    fontStyle: FontStyle.italic,
                    fontSize: (width != null && width! < 100) ? 8 : 12,
                    color: Colors.black54,
                  ),
                ),
                
                if (width != null && width! > 100) ...[
                  const SizedBox(height: 12),
                  const Divider(color: Colors.black12),
                  Text(
                    'BOOKLOOP',
                    style: AppTextStyles.caption.copyWith(
                      letterSpacing: 2,
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: Colors.black38,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Returns a pastel color based on the book title's hash.
  Color _getPastelColor(String title) {
    final List<Color> pastelOptions = [
      const Color(0xFFFDE2E4), // Soft Pink
      const Color(0xFFE2ECE9), // Soft Mint
      const Color(0xFFDFE7FD), // Soft Blue
      const Color(0xFFFFF1E6), // Soft Peach
      const Color(0xFFF0EFEB), // Soft Gray
      const Color(0xFFEAF4F4), // Soft Teal
      const Color(0xFFF7E1D7), // Soft Clay
    ];

    final int hash = title.hashCode.abs();
    return pastelOptions[hash % pastelOptions.length];
  }
}

/// Shorthand to position widgets in a stack
class Position extends StatelessWidget {
  final double? left, top, right, bottom;
  final Widget child;
  const Position({super.key, this.left, this.top, this.right, this.bottom, required this.child});
  @override
  Widget build(BuildContext context) => Positioned(left: left, top: top, right: right, bottom: bottom, child: child);
}
