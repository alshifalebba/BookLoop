import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> signIn({
    required String email,
    required String password,
  });

  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  });

  Future<void> signOut();

  Future<UserModel?> getCurrentUser();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({
    required this.auth,
    required this.firestore,
  });

  @override
  Future<UserModel> signIn({
    required String email,
    required String password,
  }) async {
    final credential = await auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (credential.user == null) {
      throw Exception('User not found');
    }

    final userData = await firestore
        .collection('users')
        .doc(credential.user!.uid)
        .get();

    if (!userData.exists) {
      // If user exists in Auth but not in Firestore, create a basic record
      final newUser = UserModel(
        uid: credential.user!.uid,
        name: credential.user!.displayName ?? 'User',
        email: email,
      );
      await firestore.collection('users').doc(newUser.uid).set(newUser.toJson());
      return newUser;
    }

    return UserModel.fromJson(userData.data()!);
  }

  @override
  Future<UserModel> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    if (credential.user == null) {
      throw Exception('User creation failed');
    }

    final newUser = UserModel(
      uid: credential.user!.uid,
      name: name,
      email: email,
    );

    // Save to Firestore
    await firestore.collection('users').doc(newUser.uid).set(newUser.toJson());

    // Update Auth Profile
    await credential.user!.updateDisplayName(name);

    return newUser;
  }

  @override
  Future<void> signOut() async {
    await auth.signOut();
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    final currentFirebaseUser = auth.currentUser;
    if (currentFirebaseUser == null) return null;

    final userData = await firestore
        .collection('users')
        .doc(currentFirebaseUser.uid)
        .get();

    if (userData.exists) {
      return UserModel.fromJson(userData.data()!);
    }
    
    return null;
  }
}
