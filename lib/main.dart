import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/di/injection_container.dart' as di;
import 'core/services/malayalam_book_seeder.dart';
import 'app.dart';

/// Entry point of the BookLoop app.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  debugPrint('🚀 [MAIN] Starting application bootstrap...');

  // 1. Initialize Firebase
  try {
    await Firebase.initializeApp();
    debugPrint('✅ [MAIN] Firebase initialized.');
  } catch (e) {
    debugPrint('❌ [MAIN] Firebase initialization failed: $e');
  }
  
  // 2. Initialize Dependency Injection
  try {
    await di.init();
    debugPrint('✅ [MAIN] Dependency Injection initialized.');
  } catch (e) {
    debugPrint('❌ [MAIN] DI initialization failed: $e');
  }

  // 3. Trigger One-Time Seeding (FORCE ENABLED)
  // This will check if books exist before adding, ensuring it only runs efficiently once.
  try {
    debugPrint('📥 [MAIN] Attempting to trigger Seeder...');
    await di.sl<MalayalamBookSeeder>().seedMalayalamBooks();
    debugPrint('✅ [MAIN] Seeder process finished.');
  } catch (e) {
    debugPrint('❌ [MAIN] Main Seeder call failed: $e');
  }

  // 4. Start the App
  runApp(const BookLoopApp());
}
