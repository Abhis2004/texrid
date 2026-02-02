import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/services/basic_common_services.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';

class NotificationServices with ChangeNotifier {
  Stream<int> getUnreadNotificationCount(context) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_notifications')
        .where("unread", isEqualTo: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  deleteNotification({
    required BuildContext context,
    required notificationId,
  }) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_notifications')
        .doc(notificationId)
        .delete();
    Navigator.pop(context);
  }

  Future markAsRead({
    required BuildContext context,
    required notificationId,
  }) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_notifications')
        .doc(notificationId)
        .update({
      'unread': false,
    });
  }

  Future notificationOnTap({
    required BuildContext context,
    required notificationId,
    required type,
    required uid,
    required postId,
  }) async {
    markAsRead(context: context, notificationId: notificationId);
    if (type == "follow") {
      Provider.of<BasicCommonServices>(context, listen: false).toProfileByUid(
        context: context,
        uid: uid,
      );
    } else if (type == "joined_post" || type == "post_mention") {
      context.pushNamed(RouteConstants.postDetail, params: {
        'id': postId.toString().trim(),
      });
    }
  }

}
