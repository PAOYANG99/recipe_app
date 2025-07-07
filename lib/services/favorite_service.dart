import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoriteService {
  static final _auth = FirebaseAuth.instance;
  static final _firestore = FirebaseFirestore.instance;

  static Future<void> toggleFavorite(String recipeId, bool isFavorite) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return;

    final ref = _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(recipeId);

    if (isFavorite) {
      await ref.set({'liked': true});
    } else {
      await ref.delete();
    }
  }

  static Future<bool> isFavorite(String recipeId) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;

    final doc = await _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .doc(recipeId)
        .get();

    return doc.exists;
  }

  static Stream<List<String>> getFavoriteRecipeIds() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return const Stream.empty();

    return _firestore
        .collection('users')
        .doc(uid)
        .collection('favorites')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.id).toList());
  }
}
