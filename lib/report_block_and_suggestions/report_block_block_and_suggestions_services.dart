import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/profile/profile_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';

class ReportBlockAndSuggestionsServices with ChangeNotifier {
  List reportedPostList = [];
  List get getReportedPostList => reportedPostList;

  List blockedUserList = [];
  List get getBlockedUserList => blockedUserList;

  List blockedByUserList = [];
  List get getBlockedByUserList => blockedByUserList;

  Future getBUList({required BuildContext context}) async {
    blockedUserList = [];
    QuerySnapshot? bU;
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_block_list')
        .get()
        .then((value) {
      bU = value;
      bU?.docs.forEach((doc) async {
        blockedUserList.addAll([
          doc['uid'],
        ]);
      });
      notifyListeners();
    });
  }

  Future getBBlist({required BuildContext context}) async {
    blockedByUserList = [];
    QuerySnapshot? bBU;
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_blocked_by')
        .get()
        .then((value) {
      bBU = value;
      bBU?.docs.forEach((doc) async {
        blockedByUserList.addAll([
          doc['uid'],
        ]);
      });
      notifyListeners();
    });
  }

  Future block({required BuildContext context, required uid}) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid) {
      blockedUserList.add(uid);
      notifyListeners();

      Provider.of<ProfileServices>(context, listen: false)
          .unfollow(context: context, uid: uid);

      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_blocked_by')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .set({
        'uid': Provider.of<AuthServices>(context, listen: false).getFinalUid,
        'blocked_on': DateTime.now(),
      });
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_block_list')
          .doc(uid)
          .set({
        'uid': uid,
        'blocked_on': DateTime.now(),
      }).whenComplete(() async {
        QuerySnapshot? qs1;
        FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('joined_posts')
            .where('owner_id',
                isEqualTo: Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
            .get()
            .then((value) {
          qs1 = value;
          qs1?.docs.forEach((doc) async {
            FirebaseFirestore.instance
                .collection('all_posts')
                .doc(doc['post_id'])
                .collection('joined')
                .doc(uid)
                .delete();
            FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('user_notifications')
                .doc('$uid-${doc['post_id']}-joined_post')
                .delete();
            FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('joined_posts')
                .doc(doc['post_id'])
                .delete();
          });
        });
        QuerySnapshot? qs2;
        FirebaseFirestore.instance
            .collection('users')
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .collection('joined_posts')
            .where('owner_id', isEqualTo: uid)
            .get()
            .then((value) async {
          qs2 = value;
          qs2?.docs.forEach((doc) async {
            FirebaseFirestore.instance
                .collection('all_posts')
                .doc(doc['post_id'])
                .collection('joined')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .delete();
            FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('user_notifications')
                .doc(
                    '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${doc['post_id']}-joined_post')
                .delete();
            FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('joined_posts')
                .doc(doc['post_id'])
                .delete();
          });
        });

        ///-------------------------------///
        QuerySnapshot? qs3;
        FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .collection('conversations')
            .where('owner_uid',
                isEqualTo: Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
            .get()
            .then((value) {
          qs3 = value;
          qs3?.docs.forEach((doc) async {
            FirebaseFirestore.instance
                .collection('groups')
                .doc(doc['id'])
                .collection('joined_users')
                .doc(uid)
                .delete();
            FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('conversations')
                .doc(doc['id'])
                .delete();
          });
        });
        QuerySnapshot? qs4;
        FirebaseFirestore.instance
            .collection('users')
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .collection('conversations')
            .where('owner_uid', isEqualTo: uid)
            .get()
            .then((value) async {
          qs4 = value;
          qs4?.docs.forEach((doc) async {
            FirebaseFirestore.instance
                .collection('groups')
                .doc(doc['id'])
                .collection('joined_users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .delete();
            FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('conversations')
                .doc(doc['id'])
                .delete();
          });
        });
      });
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "Something went wrong.",
      );
    }
  }

  Future unblock({required BuildContext context, required uid}) async {
    blockedUserList.remove(uid);
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      blockedUserList.remove(uid);
      notifyListeners();
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_blocked_by')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .delete();
      //     .get()
      //     .then((doc) {
      //   if (doc.exists) {
      //     doc.reference.delete();
      //   }
      // });
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_block_list')
          .doc(uid)
          .get()
          .then((doc) {
        if (doc.exists) {
          doc.reference.delete();
        }
      });
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "Something went wrong.",
      );
    }
  }

  Future submitSuggestion({
    required BuildContext context,
    required suggestion,
  }) async {
    FirebaseFirestore.instance
        .collection('suggestions')
        .doc(
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}')
        .set({
      'name':
          Provider.of<AuthServices>(context, listen: false).getName.toString(),
      'email':
          Provider.of<AuthServices>(context, listen: false).getEmail.toString(),
      'detail': suggestion,
      'time': DateTime.now(),
    });
  }

  Future reportProfile({
    required BuildContext context,
    required uid,
    required reason,
  }) async {
    FirebaseFirestore.instance
        .collection('reported_profiles')
        .doc(uid)
        .collection(Provider.of<AuthServices>(context, listen: false)
            .getFinalUid
            .toString())
        .doc('${DateTime.now()}')
        .set({
      'reported_user_uid': uid,
      'time': DateTime.now(),
      'reason': reason,
      'reported_by_uid':
          Provider.of<AuthServices>(context, listen: false).getFinalUid,
    });

    block(context: context, uid: uid);

    
  }

  Future reportPost({
    required BuildContext context,
    required reportedPostId,
    required uid,
    required reason,
  }) async {
    reportedPostList.addAll([
      reportedPostId,
    ]);
    FirebaseFirestore.instance
        .collection('reported_posts')
        .doc(reportedPostId)
        .collection(
            Provider.of<AuthServices>(context, listen: false).getFinalUid!)
        .doc('${DateTime.now()}')
        .set({
      'reported_post_id': reportedPostId,
      'owner_uid': uid,
      'time': DateTime.now(),
      'reason': reason,
      'reported_by_uid':
          Provider.of<AuthServices>(context, listen: false).getFinalUid,
    }).whenComplete(() {
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_reported_posts')
          .doc(reportedPostId)
          .set({
        'reported_post_id': reportedPostId,
        'owner_uid': uid,
        'time': DateTime.now(),
        'reason': reason,
        'reported_by_uid':
            Provider.of<AuthServices>(context, listen: false).getFinalUid,
      });
      FirebaseFirestore.instance
          .collection('all_posts')
          .doc(reportedPostId)
          .collection('joined')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .delete();
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_notifications')
          .doc(
              '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$reportedPostId-joined_post')
          .delete();
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('joined_posts')
          .doc(reportedPostId)
          .delete();
    });
    notifyListeners();
  }

  Future getRPList(context) async {
    QuerySnapshot? rPPost;
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_reported_posts')
        .get()
        .then((value) {
      rPPost = value;
      rPPost?.docs.forEach((doc) async {
        reportedPostList.addAll([
          doc['reported_post_id'],
        ]);
      });
    });
    notifyListeners();
  }
}
