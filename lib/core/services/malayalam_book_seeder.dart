import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../../features/home/data/models/book_model.dart';

class MalayalamBookSeeder {
  final FirebaseFirestore firestore;

  MalayalamBookSeeder({required this.firestore});

  /// Seeds official Malayalam literature into the 'malayalam_books' collection.
  /// MODIFIED: Temporarily disabled duplicate check to force insert and added detailed logging.
  Future<void> seedMalayalamBooks() async {
    debugPrint('🚀 [SEEDER] Seeder started...');
    
    final List<Map<String, dynamic>> curatedBooks = _getCuratedBooks();
    int count = 0;

    for (final bookData in curatedBooks) {
      final String bookId = bookData['id'];
      final String title = bookData['title'];
      
      debugPrint('📖 [SEEDER] Seeding book: "$title" (ID: $bookId)...');

      try {
        // TEMPORARILY DISABLED: Duplicate check to force verification of write access
        /*
        final docRef = firestore.collection('malayalam_books').doc(bookId);
        final docSnapshot = await docRef.get();
        if (docSnapshot.exists) { ... }
        */

        final docRef = firestore.collection('malayalam_books').doc(bookId);

        // Prepare the book model for writing
        final bookModel = BookModel(
          id: bookId,
          title: title,
          authors: List<String>.from(bookData['authors']),
          description: bookData['description'],
          thumbnailUrl: bookData['coverImage'],
          language: bookData['language'],
          category: bookData['category'],
          rating: (bookData['rating'] as num).toDouble(),
          pageCount: bookData['pageCount'],
          publisher: bookData['publisher'],
          publishedYear: bookData['publishedYear'].toString(),
          thoughts: bookData['thoughts'],
          source: 'firestore',
          createdAt: DateTime.tryParse(bookData['createdAt']),
        );

        // Upload to Firestore
        await docRef.set(bookModel.toFirestore(), SetOptions(merge: true));
        debugPrint('✅ [SEEDER] Successfully seeded: $title');
        count++;
      } catch (e) {
        debugPrint('❌ [SEEDER] Failed to seed "$title": $e');
      }
    }

    debugPrint('🏁 [SEEDER] Seeder completed. Total seeded: $count/${curatedBooks.length}');
  }

  List<Map<String, dynamic>> _getCuratedBooks() {
    return [
      {
        "id": "ml-001",
        "title": "Ram C/O Anandhi",
        "authors": ["Akhil P Dharmajan"],
        "description": "A touching story set in Chennai, exploring love, friendship, and the lives of people around Ram and Anandhi.",
        "language": "Malayalam",
        "category": "Romance/Drama",
        "rating": 4.8,
        "pageCount": 320,
        "publisher": "DC Books",
        "publishedYear": 2020,
        "coverImage": "https://m.media-amazon.com/images/I/71rO0xGfA7L.jpg",
        "thoughts": "A must-read for anyone who loves modern Malayalam literature with a soul.",
        "createdAt": "2026-04-09T00:00:00Z"
      },
      {
        "id": "ml-002",
        "title": "Pattunool Puzhu",
        "authors": ["Akhil P Dharmajan"],
        "description": "A gripping thriller investigating a series of mysterious events, written in Akhil's signature engaging style.",
        "language": "Malayalam",
        "category": "Thriller/Mystery",
        "rating": 4.6,
        "pageCount": 280,
        "publisher": "DC Books",
        "publishedYear": 2022,
        "coverImage": "https://m.media-amazon.com/images/I/81L6pI7FpDL.jpg",
        "thoughts": "Keeps you on the edge of your seat until the very last page.",
        "createdAt": "2026-04-09T00:05:00Z"
      },
      {
        "id": "ml-003",
        "title": "Tapomayiyude Achan",
        "authors": ["V. J. James"],
        "description": "A profound philosophical work exploring themes of fatherhood, sacrifice, and spiritual seeking.",
        "language": "Malayalam",
        "category": "Literary Fiction",
        "rating": 4.9,
        "pageCount": 250,
        "publisher": "Mathrubhumi Books",
        "publishedYear": 2021,
        "coverImage": "https://m.media-amazon.com/images/I/51wXkF0R9cL.jpg",
        "thoughts": "V. J. James at his best, weaving spirituality into the mundane.",
        "createdAt": "2026-04-09T00:10:00Z"
      },
      {
        "id": "ml-004",
        "title": "Aatheetham",
        "authors": ["V. J. James"],
        "description": "A surreal journey through time and memory, challenging the boundaries of reality.",
        "language": "Malayalam",
        "category": "Surrealism",
        "rating": 4.7,
        "pageCount": 300,
        "publisher": "DC Books",
        "publishedYear": 2019,
        "coverImage": "https://m.media-amazon.com/images/I/41KstS6-JSL.jpg",
        "thoughts": "A complex but rewarding read for lovers of deep literature.",
        "createdAt": "2026-04-09T00:15:00Z"
      },
      {
        "id": "ml-005",
        "title": "Ettavum Priyappetta Ennod",
        "authors": ["K. Santhosh"],
        "description": "An intimate exploration of self-love and the quiet moments of life.",
        "language": "Malayalam",
        "category": "Memoir/Essays",
        "rating": 4.5,
        "pageCount": 180,
        "publisher": "Current Books",
        "publishedYear": 2023,
        "coverImage": "https://m.media-amazon.com/images/I/51M3mY7XzKL.jpg",
        "thoughts": "A soothing read that feels like a conversation with a close friend.",
        "createdAt": "2026-04-09T00:20:00Z"
      },
      {
        "id": "ml-006",
        "title": "Cloud Messenger",
        "authors": ["Meghadooth"],
        "description": "A poetic retelling of classical themes in a modern Malayalam context.",
        "language": "Malayalam",
        "category": "Poetry/Romance",
        "rating": 4.4,
        "pageCount": 150,
        "publisher": "Rainbow Publications",
        "publishedYear": 2021,
        "coverImage": "https://placehold.co/400x600/6366f1/ffffff?text=Cloud+Messenger",
        "thoughts": "Beautifully written, capturing the essence of longing.",
        "createdAt": "2026-04-09T00:25:00Z"
      },
      {
        "id": "ml-007",
        "title": "Mazhapantal",
        "authors": ["Various"],
        "description": "An anthology of short stories centered around the theme of rain and nostalgia.",
        "language": "Malayalam",
        "category": "Anthology",
        "rating": 4.3,
        "pageCount": 220,
        "publisher": "H&C Books",
        "publishedYear": 2022,
        "coverImage": "https://placehold.co/400x600/34d399/ffffff?text=Mazhapantal",
        "thoughts": "Perfect for a rainy afternoon read.",
        "createdAt": "2026-04-09T00:30:00Z"
      },
      {
        "id": "ml-008",
        "title": "Nigoodhathayude Thalukal",
        "authors": ["Unknown"],
        "description": "A deep dive into historical mysteries and forgotten legends of Kerala.",
        "language": "Malayalam",
        "category": "History/Mystery",
        "rating": 4.2,
        "pageCount": 350,
        "publisher": "DC Books",
        "publishedYear": 2018,
        "coverImage": "https://placehold.co/400x600/f43f5e/ffffff?text=Nigoodhathayu",
        "thoughts": "Informative and intriguing.",
        "createdAt": "2026-04-09T00:35:00Z"
      },
      {
        "id": "ml-009",
        "title": "Kra",
        "authors": ["V. J. James"],
        "description": "An experimental narrative exploring the human condition through sharp, short segments.",
        "language": "Malayalam",
        "category": "Experimental",
        "rating": 4.8,
        "pageCount": 120,
        "publisher": "Mathrubhumi",
        "publishedYear": 2020,
        "coverImage": "https://placehold.co/400x600/8b5cf6/ffffff?text=Kra",
        "thoughts": "Short, sharp, and impactful.",
        "createdAt": "2026-04-09T00:40:00Z"
      },
      {
        "id": "ml-010",
        "title": "Artreyaka",
        "authors": ["Various Authors"],
        "description": "A collection of contemporary art and literature essays.",
        "language": "Malayalam",
        "category": "Art/Literature",
        "rating": 4.1,
        "pageCount": 200,
        "publisher": "Art Kerala",
        "publishedYear": 2021,
        "coverImage": "https://placehold.co/400x600/f59e0b/ffffff?text=Artreyaka",
        "thoughts": "A great resource for art enthusiasts.",
        "createdAt": "2026-04-09T00:45:00Z"
      },
      {
        "id": "ml-011",
        "title": "3AM",
        "authors": ["Horror Anthology"],
        "description": "Terrifying tales that come alive at the witching hour.",
        "language": "Malayalam",
        "category": "Horror",
        "rating": 4.6,
        "pageCount": 260,
        "publisher": "Fear Books",
        "publishedYear": 2022,
        "coverImage": "https://placehold.co/400x600/000000/ffffff?text=3AM+Horror",
        "thoughts": "Do not read alone at night!",
        "createdAt": "2026-04-09T00:50:00Z"
      },
      {
        "id": "ml-012",
        "title": "Mulberry Ennōdu",
        "authors": ["Various"],
        "description": "Stories about survival and hope in the face of adversity.",
        "language": "Malayalam",
        "category": "Social Drama",
        "rating": 4.4,
        "pageCount": 230,
        "publisher": "DC Books",
        "publishedYear": 2021,
        "coverImage": "https://placehold.co/400x600/ec4899/ffffff?text=Mulberry",
        "thoughts": "Heartbreaking yet uplifting.",
        "createdAt": "2026-04-09T00:55:00Z"
      },
      {
        "id": "ml-013",
        "title": "Friday Forensic Club",
        "authors": ["Scientific Team"],
        "description": "A fascinating look into real-life forensic cases solved in Kerala.",
        "language": "Malayalam",
        "category": "True Crime/Science",
        "rating": 4.7,
        "pageCount": 400,
        "publisher": "Insight Media",
        "publishedYear": 2023,
        "coverImage": "https://placehold.co/400x600/1d4ed8/ffffff?text=Forensic+Club",
        "thoughts": "A deep dive into the science of crime solving.",
        "createdAt": "2026-04-09T01:00:00Z"
      }
    ];
  }
}
