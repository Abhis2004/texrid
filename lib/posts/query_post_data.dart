import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';

class QueryPostDataClass with ChangeNotifier {
  QuerySnapshot? feedsPostSnapshotData;
  QuerySnapshot? get getFeedsPostSnapshotData => feedsPostSnapshotData;

  QuerySnapshot? joinedPostSnapshotData;
  QuerySnapshot? get getJoinedPostSnapshotData => joinedPostSnapshotData;

  QuerySnapshot? hashtagSnapshotData;
  QuerySnapshot? get getHashtagSnapshotData => hashtagSnapshotData;

  QuerySnapshot? profilesSnapshotData;
  QuerySnapshot? get getProfilesSnapshotData => profilesSnapshotData;

  QuerySnapshot? linkPostSnapshotData;
  QuerySnapshot? get getLinkPostSnapshotData => linkPostSnapshotData;
  bool? isDocEmpty;
  bool? get getIsDocEmpty => isDocEmpty;

  List deletedPostList = [];
  List get getDeletedPostList => deletedPostList;

  Future recommendedProfile() async {
    return FirebaseFirestore.instance
        .collection('users')
        .orderBy('follower', descending: true)
        .limit(10)
        .get()
        .then((value) {
      profilesSnapshotData = value;
      notifyListeners();
    });
  }

  queryFeedsPostData() async {
    return FirebaseFirestore.instance
        .collection('all_posts')
        .where('postExist', isEqualTo: true)
        .orderBy('last_interaction', descending: true)
        .limit(500)
        .get()
        .then((value) {
      feedsPostSnapshotData = value;
      notifyListeners();
    });
  }

  queryJoinedPostData({required BuildContext context}) async {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('joined_posts')
        .orderBy('last_interaction', descending: true)
        .get()
        .then((value) {
      joinedPostSnapshotData = value;
      notifyListeners();
    });
  }

  queryHashtagData({required String hashtag}) {
    return FirebaseFirestore.instance
        .collection('all_posts')
        .where('postExist', isEqualTo: true)
        .where('tags', arrayContains: hashtag.trim().toLowerCase())
        .orderBy('last_interaction', descending: true)
        .get()
        .then((value) {
      hashtagSnapshotData = value;
      notifyListeners();
    });
  }

  queryLinkPostData({required String postId}) {
    isDocEmpty = null;
    return FirebaseFirestore.instance
        .collection('all_posts')
        .where('postId', isEqualTo: postId.trim())
        .limit(1)
        .get()
        .then((value) {
      isDocEmpty = value.docs.isEmpty;
      linkPostSnapshotData = value;
      notifyListeners();
    });
  }

  deletePost({required BuildContext context, required postId}) async {
    deletedPostList.addAll([postId]);
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_posts')
        .doc(postId)
        .update({
      'postExist': false,
    });
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .update({'postExist': false});
    notifyListeners();
  }

  Future leavePostChat({
    required String postId,
    required BuildContext context,
    required String ownerId,
  }) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('joined_posts')
        .doc(postId)
        .delete();

    FirebaseFirestore.instance
        .collection('users')
        .doc(ownerId)
        .collection('user_notifications')
        .doc(
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId-joined_post')
        .delete();

    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .delete();
  }

  Future updatePostLastInteraction({required postId}) async {
    FirebaseFirestore.instance.collection('all_posts').doc(postId).update({
      'last_interaction': DateTime.now(),
    });
  }

  Future updateMyJoinedPostLastInteration(
      {required BuildContext context, required String postId}) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('joined_posts')
        .doc(postId)
        .update({
      'my_last_interaction': DateTime.now(),
    });
    queryJoinedPostData(context: context);
  }

  
}
