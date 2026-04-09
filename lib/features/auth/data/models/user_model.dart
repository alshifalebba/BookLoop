import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/user_entity.dart';

/// UserModel = UserEntity + serialization.
///
/// WHY separate from Entity? The Entity is pure Dart (no Firebase imports).
/// The Model knows how to convert to/from Firestore JSON.
/// This keeps the Domain layer completely independent of Firebase.
class UserModel extends UserEntity {
  const UserModel({
    required super.uid,
    required super.name,
    required super.email,
    super.photoUrl,
    super.bio,
    required super.createdAt,
  });

  /// Create a UserModel from a Firestore document.
  /// All fields use null-safe parsing with sensible defaults.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
      photoUrl: json['photoUrl'] as String?,
      bio: json['bio'] as String?,
      createdAt: (json['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Convert to a map for writing to Firestore.
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'photoUrl': photoUrl,
      'bio': bio,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Convert a domain Entity back into a Model (used by profile update).
  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      uid: entity.uid,
      name: entity.name,
      email: entity.email,
      photoUrl: entity.photoUrl,
      bio: entity.bio,
      createdAt: entity.createdAt,
    );
  }
}
