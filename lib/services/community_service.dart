import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/post_model.dart';

class CommunityService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'community_posts';

  Stream<List<PostModel>> getPosts({String? type}) {
    Query query = _firestore.collection(_collection).orderBy('timestamp', descending: true);
    if (type != null && type != 'All') {
      query = query.where('type', isEqualTo: type.toLowerCase());
    }
    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return PostModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> createPost(PostModel post) async {
    await _firestore.collection(_collection).add(post.toMap());
  }

  Future<void> likePost(String postId, String userId, bool isLiked) async {
    if (isLiked) {
      await _firestore.collection(_collection).doc(postId).update({
        'likes': FieldValue.arrayRemove([userId])
      });
    } else {
      await _firestore.collection(_collection).doc(postId).update({
        'likes': FieldValue.arrayUnion([userId])
      });
    }
  }

  Future<void> deletePost(String postId) async {
    await _firestore.collection(_collection).doc(postId).delete();
  }
}
