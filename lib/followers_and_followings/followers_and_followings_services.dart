import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class FollowersAndFollowingsServices with ChangeNotifier {
  String? uid;
  String? get getUid => uid;

  Future getUserid({required username}) async {
    uid = null;
    final userRef = FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: username)
        .limit(1);

    final querySnapshot = await userRef.get();

    if (querySnapshot.docs.isNotEmpty) {
      final doc = querySnapshot.docs.first;
      final profileId = doc['profileId'];

      uid = profileId;
    }
  }
}
