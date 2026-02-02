// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/app_notifications/app_notification_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../theme/theme_services.dart';
import '../widgets/skeleton_loading.dart';

class JoinPostRequestWidgetsAndServices with ChangeNotifier {
  QuerySnapshot? requestsSnapshotData;
  QuerySnapshot? get getRequestsSnapshotData => requestsSnapshotData;

  queryRequestsData({required BuildContext context}) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('post_chat_join_requests')
        .get()
        .then((value) {
      requestsSnapshotData = value;
      notifyListeners();
    });
  }

  requestWidget({
    required BuildContext context,
    required userId,
    required id,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Provider.of<SkeletonLoading>(context, listen: false)
                  .profileDetLoading(context: context);
            }
            final username = snapshot.data!['username'];
            final name = snapshot.data!['name'];
            final profilePic = snapshot.data!['profilePic'];
            final authenticated = snapshot.data!['authenticated'];
            final verified = snapshot.data!['verified'];
            List<String> separatedText = [];
            separatedText.addAll(profilePic.toString().split('/'));

            return ListTile(
              onTap: () {
                context.pushNamed(RouteConstants.profile, params: {
                  'username': username.toString().trim(),
                });
              },
              leading: Provider.of<BasicCommonWidgets>(context, listen: false)
                  .profilePicWidget(
                context: context,
                url: profilePic,
                radius: 20.0,
                toProfile: () {},
                showButton: false,
                authenticated: authenticated,
                verified: verified,
              ),
              title: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 15.0,
                ),
              ),
              subtitle: Text(
                "wants to join your post chat",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.0,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              trailing: IconButton(
                onPressed: () {
                  context.pushNamed(RouteConstants.postChatJoinRequestDetail,
                      params: {
                        'id': id.toString().trim(),
                      });
                },
                icon: Icon(
                  CupertinoIcons.chevron_forward,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
            );
          }),
    );
  }

  Future acceptRequest({
    required BuildContext context,
    required uid,
    required postId,
    required requestId,
    required token,
  }) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('joined_posts')
        .doc(postId)
        .set({
      'my_last_interaction': DateTime.now(),
      'last_interaction': DateTime.now(),
      'post_id': postId,
      'owner_id': Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'joined_on': DateTime.now(),
    });
    await FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .doc(uid)
        .set({
      'uid': uid,
      'joined_on': DateTime.now(),
    });
    await FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_notifications')
        .doc('$uid-$postId-joined_post')
        .set({
      'notification_id': '$uid-$postId-joined_post',
      'message': 'Joined your post chat',
      'postId': postId,
      'receiver_uid':
          Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'time': DateTime.now(),
      'type': 'joined_post',
      'uid': uid,
      'unread': true,
    }).whenComplete(() async {
      await Provider.of<AppNotificationServices>(context, listen: false)
          .sendRequestAcceptedNotification(
        context: context,
        token: token,
        postId: postId,
      );
      await declineRequest(context: context, requestId: requestId);
      queryRequestsData(context: context);
      // sendJoinDiscussionRequestAcceptedNotification(
      //     context: context, uid: data['uid']);
      // FirebaseFirestore.instance
      //     .collection('users')
      //     .doc(Provider.of<HomeServices>(context, listen: false).getFinalUid)
      //     .collection('user_notifications')
      //     .doc(notificationId)
      //     .delete();
    });
  }

  Future declineRequest(
      {required BuildContext context, required requestId}) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('post_chat_join_requests')
        .doc(requestId)
        .delete();
  }
}
