// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/app_notifications/app_notification_services.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';

class ProfileServices with ChangeNotifier {
  // String? uid;
  // String? get getUid => uid;

  bool? followed;
  bool? get getFollowed => followed;

  checkIfFollowing({required BuildContext context, required String uid}) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('user_followers')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .get();
    followed = doc.exists;
    notifyListeners();
  }

  // Future getUserid({required username}) async {
  //   uid = null;
  //   final userRef = FirebaseFirestore.instance
  //       .collection('users')
  //       .where('username', isEqualTo: username)
  //       .limit(1);

  //   final querySnapshot = await userRef.get();

  //   if (querySnapshot.docs.isNotEmpty) {
  //     final doc = querySnapshot.docs.first;
  //     final profileId = doc['profileId'];

  //     uid = profileId;
  //   }
  // }

  Future unfollow({required BuildContext context, required String uid}) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid) {
      followed = false;
      notifyListeners();
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_followers')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .delete();

      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_notifications')
          .doc(
              '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-follow')
          .get()
          .then((doc) {
        if (doc.exists) {
          doc.reference.delete();
        }
      });
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_followings')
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

  Future removeFollower(
      {required BuildContext context, required String uid}) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_followers')
          .doc(uid)
          .delete();

      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_notifications')
          .doc('$uid-follow')
          .get()
          .then((doc) {
        if (doc.exists) {
          doc.reference.delete();
        }
      });
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_followings')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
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

  Future follow(
      {required BuildContext context,
      required token,
      required String uid,
      required bool followNotification,
      }) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid) {
      followed = true;
      notifyListeners();
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_followers')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .set({
        'uid': Provider.of<AuthServices>(context, listen: false).getFinalUid,
        'followed_on': DateTime.now(),
      });
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('user_notifications')
          .doc(
              '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-follow')
          .set({
        'notification_id':
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-follow',
        'uid': Provider.of<AuthServices>(context, listen: false).getFinalUid,
        'type': 'follow',
        'time': DateTime.now(),
        'receiver_uid': uid,
        'message': 'started following you.',
        'unread': true,
      });
      await FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_followings')
          .doc(uid)
          .set({
        'uid': uid,
        'followed_on': DateTime.now(),
      });
      await Provider.of<AppNotificationServices>(context, listen: false)
          .sendFollowNotification(
        context: context,
        token: token,
        followNotification: followNotification,
      );
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "Something went wrong.",
      );
    }
  }

}
