import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/community_entity.dart';

class CommunityModel extends CommunityEntity {
  const CommunityModel({
    required super.id,
    required super.name,
    required super.description,
    required super.category,
    super.coverImage,
    required super.createdBy,
    required super.createdAt,
  });

  factory CommunityModel.fromJson(Map<String, dynamic> json, String id) {
    return CommunityModel(
      id: id,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      coverImage: json['coverImage'],
      createdBy: json['createdBy'] ?? '',
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'category': category,
      'coverImage': coverImage,
      'createdBy': createdBy,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  factory CommunityModel.fromEntity(CommunityEntity entity) {
    return CommunityModel(
      id: entity.id,
      name: entity.name,
      description: entity.description,
      category: entity.category,
      coverImage: entity.coverImage,
      createdBy: entity.createdBy,
      createdAt: entity.createdAt,
    );
  }
}
