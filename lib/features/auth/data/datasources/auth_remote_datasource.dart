import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../../../../core/error/exceptions.dart';
import '../models/user_model.dart';

abstract class AuthRemoteDataSource {
  Future<UserModel> login({required String email, required String password});
  Future<UserModel> signUp({required String name, required String email, required String password});
  Future<void> logout();
  Future<UserModel> getCurrentUser();
  Future<void> updateProfileData({
    required String userId,
    required String name,
    String? bio,
    String? photoUrl,
  });
  Future<void> updateEmail(String email);
  Future<String> uploadProfileImage(File file, String userId);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth auth;
  final FirebaseFirestore firestore;

  AuthRemoteDataSourceImpl({required this.auth, required this.firestore});

  @override
  Future<UserModel> login({required String email, required String password}) async {
    try {
      final credential = await auth.signInWithEmailAndPassword(email: email, password: password);
      final userDoc = await firestore.collection('users').doc(credential.user!.uid).get();
      
      if (!userDoc.exists) {
        return UserModel(
          uid: credential.user!.uid,
          email: email,
          name: credential.user!.displayName ?? 'User',
          createdAt: DateTime.now(),
        );
      }
      return UserModel.fromJson(userDoc.data()!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Login failed');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<UserModel> signUp({required String name, required String email, required String password}) async {
    try {
      final credential = await auth.createUserWithEmailAndPassword(email: email, password: password);
      await credential.user!.updateDisplayName(name);
      
      final user = UserModel(
        uid: credential.user!.uid,
        email: email,
        name: name,
        createdAt: DateTime.now(),
      );
      await firestore.collection('users').doc(user.uid).set(user.toJson());
      
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthException(message: e.message ?? 'Signup failed');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    await auth.signOut();
  }

  @override
  Future<UserModel> getCurrentUser() async {
    final firebaseUser = auth.currentUser;
    if (firebaseUser == null) throw AuthException(message: 'No user signed in');
    
    final userDoc = await firestore.collection('users').doc(firebaseUser.uid).get();
    if (!userDoc.exists) {
      return UserModel(
        uid: firebaseUser.uid,
        email: firebaseUser.email ?? '',
        name: firebaseUser.displayName ?? 'User',
        createdAt: DateTime.now(),
      );
    }
    return UserModel.fromJson(userDoc.data()!);
  }

  @override
  Future<void> updateProfileData({
    required String userId,
    required String name,
    String? bio,
    String? photoUrl,
  }) async {
    try {
      await auth.currentUser?.updateDisplayName(name);
      if (photoUrl != null) {
        await auth.currentUser?.updatePhotoURL(photoUrl);
      }
      
      final updateData = <String, dynamic>{'name': name};
      if (bio != null) updateData['bio'] = bio;
      if (photoUrl != null) updateData['photoUrl'] = photoUrl;
      
      await firestore.collection('users').doc(userId).update(updateData);
    } catch (e) {
      throw ServerException(message: 'Failed to update profile: ${e.toString()}');
    }
  }

  @override
  Future<void> updateEmail(String email) async {
    try {
      final user = auth.currentUser;
      if (user != null) {
        await user.updateEmail(email);
        await firestore.collection('users').doc(user.uid).update({'email': email});
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        throw AuthException(message: 'Please re-authenticate to change your email.');
      }
      throw AuthException(message: e.message ?? 'Failed to update email');
    } catch (e) {
      throw ServerException(message: e.toString());
    }
  }

  @override
  Future<String> uploadProfileImage(File file, String userId) async {
    try {
      final storageRef = FirebaseStorage.instance.ref().child('profile_pics').child('$userId.jpg');
      
      final uploadTask = await storageRef.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      throw ServerException(message: 'Failed to upload image: ${e.toString()}');
    }
  }
}
