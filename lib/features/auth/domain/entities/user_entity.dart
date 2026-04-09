import 'package:equatable/equatable.dart';

/// Pure data class representing a user in the app.
///
/// WHY Entity? This is the "purest" representation of a User — no JSON
/// serialization, no Firebase imports. Just fields and equality.
///
/// The Domain layer only knows about Entities, never Models.
/// The Data layer converts Models ↔ Entities at the repository boundary.
///
/// Used by: AuthBloc, ProfileBloc, HomeBloc (for greeting), all use cases.
class UserEntity extends Equatable {
  final String uid;
  final String name;
  final String email;
  final String? photoUrl;
  final String? bio;
  final DateTime createdAt;

  const UserEntity({
    required this.uid,
    required this.name,
    required this.email,
    this.photoUrl,
    this.bio,
    required this.createdAt,
  });

  /// Equatable uses this list to determine if two UserEntity instances
  /// are "equal" — important for BLoC state comparison.
  @override
  List<Object?> get props => [uid, name, email, photoUrl, bio, createdAt];
}
