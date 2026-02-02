import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class HashtagServices with ChangeNotifier {
  List? trendingHashtagsList;
  List? get getTrendingHashtagsList => trendingHashtagsList;

  Future<List<String>> getTrendingHashtags() async {
    final allPostsRef = FirebaseFirestore.instance.collection('all_posts');
    final allPostsQuerySnapshot = await allPostsRef.get();

    final tagCounts = <String, int>{};

    for (final postDocument in allPostsQuerySnapshot.docs) {
      for (final tag in postDocument.data()['tags']) {
        if (tagCounts.containsKey(tag)) {
          tagCounts[tag] = tagCounts[tag] == null ? 1 : tagCounts[tag]! + 1;
        } else {
          tagCounts[tag] = 1;
        }
      }
    }

    final sortedTagCounts = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final trendingHashtags =
        sortedTagCounts.sublist(0, 10).map((e) => e.key).toList();

    return trendingHashtags;
  }

  getHashTags() {
    getTrendingHashtags().then((trendingHashtags) {
      trendingHashtagsList = trendingHashtags;
      notifyListeners();
    });
  }
}
