import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/feed_model.dart';
import '../models/comment_model.dart';
import '../utils/constants.dart';

class FirestoreService {
  final CollectionReference _feedsCollection = FirebaseFirestore.instance
      .collection('feeds');

  // Stream of Feeds
  // Stream of Feeds (with optional Category Filter)
  Stream<List<FeedModel>> getFeeds({String? category}) {
    Query query = _feedsCollection.orderBy('timestamp', descending: true);

    if (category != null && category != 'All') {
      query = query.where('category', isEqualTo: category);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return FeedModel.fromFirestore(doc);
      }).toList();
    });
  }

  // Add Feed
  Future<void> addFeed(
    String title,
    String description,
    String userId,
    String category, {
    String? imageUrl,
  }) async {
    await _feedsCollection.add({
      'title': title,
      'description': description,
      'timestamp': FieldValue.serverTimestamp(),
      'category': category,
      'likes': [],
      'userId': userId,
      'imageUrl': imageUrl,
    });
  }

  // Toggle Like
  Future<void> toggleLike(
    String feedId,
    String userId,
    List<String> currentLikes,
  ) async {
    final docRef = _feedsCollection.doc(feedId);
    if (currentLikes.contains(userId)) {
      await docRef.update({
        'likes': FieldValue.arrayRemove([userId]),
      });
    } else {
      await docRef.update({
        'likes': FieldValue.arrayUnion([userId]),
      });
    }
  }

  // Add Comment
  Future<void> addComment(
    String feedId,
    String text,
    String userId,
    String userName,
  ) async {
    await _feedsCollection.doc(feedId).collection('comments').add({
      'text': text,
      'userId': userId,
      'userName': userName,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  // Get Comments
  Stream<List<CommentModel>> getComments(String feedId) {
    return _feedsCollection
        .doc(feedId)
        .collection('comments')
        .orderBy('timestamp', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return CommentModel.fromFirestore(doc);
          }).toList();
        });
  }

  // Delete Feed (Extra)
  Future<void> deleteFeed(String id) async {
    await _feedsCollection.doc(id).delete();
  }

  // Get User Feeds
  Stream<List<FeedModel>> getUserFeeds(String userId) {
    return _feedsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return FeedModel.fromFirestore(doc);
          }).toList();
        });
  }

  // Get User Role
  Future<String?> getUserRole(String userId) async {
    // 1. Check Hardcoded Super Admin
    final user = FirebaseAuth.instance.currentUser;
    if (user != null &&
        user.uid == userId &&
        user.email == AppConstants.adminEmail) {
      return 'admin';
    }

    // 2. Check Firestore
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['role'] as String?;
      }
    } catch (e) {
      // Ignored
    }
    return 'user'; // Default to 'user' if nothing found (or null if you prefer strictness, but 'user' is safer for logic)
  }

  // Create User Data (Call this on Sign Up)
  Future<void> createUser(User user) async {
    final docRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        'email': user.email,
        'displayName': user.displayName,
        'role': user.email == AppConstants.adminEmail ? 'admin' : 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
