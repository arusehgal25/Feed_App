import 'package:cloud_firestore/cloud_firestore.dart';

class FeedModel {
  final String id;
  final String title;
  final String description;
  final String category;
  final List<String> likes;
  final DateTime timestamp;
  final String userId;
  final String? imageUrl;

  FeedModel({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.likes,
    required this.timestamp,
    required this.userId,
    this.imageUrl,
  });

  factory FeedModel.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return FeedModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      category: data['category'] ?? 'General',
      likes: List<String>.from(data['likes'] ?? []),
      timestamp: data['timestamp'] != null
          ? (data['timestamp'] as Timestamp).toDate()
          : DateTime.now(),
      userId: data['userId'] ?? '',
      imageUrl: data['imageUrl'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'likes': likes,
      'timestamp': Timestamp.fromDate(timestamp),
      'userId': userId,
      'imageUrl': imageUrl,
    };
  }
}
