// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:texrid/app_notifications/app_notification_services.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:uuid/uuid.dart';
import '../report_block_and_suggestions/report_block_block_and_suggestions_services.dart';

class PostChatServices with ChangeNotifier {
  var uuid = const Uuid();

  String? ownerId;
  String? get getOwnerId => ownerId;

  bool? privateChat;
  bool? get getPrivateChat => privateChat;

  bool? postExist;
  bool? get getPostExist => postExist;

  bool? messageSharing;
  bool? get getMessageSharing => messageSharing;

  String? token;
  String? get getToken => token;

  bool? requestToJoinPrivatePostChatNotification;
  bool? joinedPostChatNotification;

  bool? joined;
  bool? get getJoined => joined;

  bool? muted;
  bool? get getMuted => muted;

  bool? joinRequestSent;
  bool? get getJoinRequestSent => joinRequestSent;

  bool newMessageNotificationSent = false;
  bool get getNewMessageNotificationSent => newMessageNotificationSent;

  ///replying
  bool replying = false;
  bool get getReplying => replying;

  String? replyingOnMessageType;
  String? get getReplyingOnMessageType => replyingOnMessageType;

  String? replyingOnMessage;
  String? get getReplyingOnMessage => replyingOnMessage;

  String? replyingOnMessageId;
  String? get getReplyingOnMessageId => replyingOnMessageId;

  String? replyingToUid;
  String? get getReplyingToUid => replyingToUid;

  List mentions = [];
  List get getMentions => mentions;

  List rMMentions = [];
  List get getRMMentions => rMMentions;

  String? repliedMediaType;
  String? get getRepliedMediaType => repliedMediaType;

  List repliedDownloadUrls = [];
  List get getRepliedDownloadUrls => repliedDownloadUrls;

  Future deleteMessage({
    required postId,
    required messageId,
  }) async {
    await FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('chat')
        .doc(messageId)
        .update({
      'isDeleted': true,
    });
    await FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('chat')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) async {
        if (messageId == doc['replied_message_id']) {
          await FirebaseFirestore.instance
              .collection('all_posts')
              .doc(postId)
              .collection('chat')
              .doc(doc['message_id'])
              .update({
            'isRepliedMessageDeleted': true,
          });
        }
      });
    });
  }

  send({
    required context,
    required postId,
    required TextEditingController chatFieldController,
  }) async {
    if (replying == false) {
      if (chatFieldController.text.isNotEmpty) {
        mentions =
            extractDetections(chatFieldController.text.trim(), atSignRegExp);
        addTextMessage(
          context: context,
          postId: postId,
          message: chatFieldController.text.trim(),
          chatFieldController: chatFieldController,
        );
      }
    } else if (replying == true) {
      if (chatFieldController.text.isNotEmpty) {
        mentions =
            extractDetections(chatFieldController.text.trim(), atSignRegExp);
        addTextReply(
          context: context,
          postId: postId,
          message: chatFieldController.text.trim(),
          chatFieldController: chatFieldController,
        );
      }
    }
  }

  Future addTextMessage({
    required context,
    required postId,
    required message,
    required TextEditingController chatFieldController,
  }) async {
    String docId =
        '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';
    chatFieldController.clear();

    Map<String, String> mentionedUserUidMap = Map();
    if (mentions.isNotEmpty) {
      for (var i = 0; i < mentions.length; i++) {
        print(i);
        print(mentions[i]);
        String uName = mentions[i].toString().replaceAll(RegExp('@'), '');
        await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: uName)
            .get()
            .then(
          (QuerySnapshot querySnapshot) {
            querySnapshot.docs.forEach((doc) async {
              mentionedUserUidMap[mentions[i]] = doc['profileId'];
            });
          },
        );
      }
    }

    try {
      FirebaseFirestore.instance
          .collection('all_posts')
          .doc(postId)
          .collection('chat')
          .doc(docId)
          .set({
        'sender_uid':
            Provider.of<AuthServices>(context, listen: false).getFinalUid,
        'message_id': docId,
        'isDeleted': false,
        'mentioned_users_map': mentionedUserUidMap,
        'sending_time': DateTime.now(),
        'message': message,
        //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
        //'media_type': mediaType,
        'media_url': null,
        'media_type': null,
      });
      if (newMessageNotificationSent == false) {
        Provider.of<AppNotificationServices>(context, listen: false)
            .sendNewPostMessageNotification(context: context, postId: postId);
        newMessageNotificationSent = true;
      }
      mentions = [];
      updatePostLastInteraction(postId: postId);
      updateJoinedUserPostLastInteraction(context: context, postId: postId);
    } catch (e) {
      print(e);
    }
  }

  Future addTextReply({
    required context,
    required postId,
    required message,
    required TextEditingController chatFieldController,
  }) async {
    chatFieldController.clear();
    replying = false;
    String docId =
        '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';

    Map<String, String> mentionedUserUidMap = Map();
    if (mentions.isNotEmpty) {
      for (var i = 0; i < mentions.length; i++) {
        print(i);
        print(mentions[i]);
        String uName = mentions[i].toString().replaceAll(RegExp('@'), '');
        await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: uName)
            .get()
            .then(
          (QuerySnapshot querySnapshot) {
            querySnapshot.docs.forEach((doc) async {
              mentionedUserUidMap[mentions[i]] = doc['profileId'];
            });
          },
        );
      }
    }

    Map<String, String> rMMentionedUserUidMap = Map();
    if (rMMentions.isNotEmpty) {
      for (var i = 0; i < rMMentions.length; i++) {
        print(i);
        print(rMMentions[i]);
        String uName = rMMentions[i].toString().replaceAll(RegExp('@'), '');
        await FirebaseFirestore.instance
            .collection('users')
            .where('username', isEqualTo: uName)
            .get()
            .then(
          (QuerySnapshot querySnapshot) {
            querySnapshot.docs.forEach((doc) async {
              rMMentionedUserUidMap[rMMentions[i]] = doc['profileId'];
            });
          },
        );
      }
    }

    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('chat')
        .doc(docId)
        .set({
      'replied_media_url':
          repliedDownloadUrls.isEmpty ? null : repliedDownloadUrls,
      'replied_message_id': replyingOnMessageId,
      'isRepliedMessageDeleted': false,
      'replied_message': replyingOnMessage,
      'replied_media_type': repliedMediaType,
      'replied_message_mentioned_users_map': rMMentionedUserUidMap,
      'replied_to_uid': replyingToUid,
      'sender_uid':
          Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'message_id': docId,
      'isDeleted': false,
      'mentioned_users_map': mentionedUserUidMap,
      'sending_time': DateTime.now(),
      'message': message,
      'media_type': null,
      'media_url': null,
      // 'media_type': mediaType,
      // 'media_url': downloadUrls.isEmpty ? null : downloadUrls,
    });
    if (newMessageNotificationSent == false) {
      Provider.of<AppNotificationServices>(context, listen: false)
          .sendNewPostMessageNotification(context: context, postId: postId);
      newMessageNotificationSent = true;
    }
    mentions = [];
    rMMentions = [];
    updatePostLastInteraction(postId: postId);
    updateJoinedUserPostLastInteraction(context: context, postId: postId);
  }

  Future updatePostLastInteraction({required postId}) async {
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .update({'last_interaction': DateTime.now()});
  }

  Future updateJoinedUserPostLastInteraction({
    required BuildContext context,
    required postId,
  }) async {
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) {
        print(doc["uid"]);
        if (doc['uid'] ==
            Provider.of<AuthServices>(context, listen: false).getFinalUid) {
          FirebaseFirestore.instance
              .collection('users')
              .doc(doc["uid"])
              .collection('joined_posts')
              .doc(postId)
              .update({
            'last_interaction': DateTime.now(),
            'my_last_interaction': DateTime.now(),
          });
        } else {
          FirebaseFirestore.instance
              .collection('users')
              .doc(doc["uid"])
              .collection('joined_posts')
              .doc(postId)
              .update({
            'last_interaction': DateTime.now(),
          });
        }
      });
    });
  }

  cancelReplying() {
    rMMentions = [];
    repliedDownloadUrls = [];
    replying = false;
    notifyListeners();
  }

  getReplyingMessageDetail({
    required gtReplyingOnMessage,
    required gtReplyingOnMessageId,
    required gtReplyingToUid,
    required rMessageMentions,
    required gtGepliedDownloadUrls,
    required gtMediaType,
  }) {
    rMMentions = [];
    repliedDownloadUrls = [];
    replying = true;
    replyingOnMessage = gtReplyingOnMessage;
    replyingOnMessageId = gtReplyingOnMessageId;
    replyingToUid = gtReplyingToUid;
    rMMentions = rMessageMentions;
    repliedDownloadUrls = gtGepliedDownloadUrls ?? [];
    repliedMediaType = gtMediaType;
    notifyListeners();
  }

  clear() {
    mentions = [];
    replying = false;
    replyingOnMessageType = null;
    replyingOnMessage = null;
    replyingOnMessageId = null;
    replyingToUid = null;
    rMMentions = [];
    ownerId = null;
    privateChat = null;
    postExist = null;
    token = null;
    joined = null;
    joinRequestSent = null;

    notifyListeners();
  }

  getOidPc({required BuildContext context, required postId}) async {
    newMessageNotificationSent = false;
    clear();
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .get()
        .then((DocumentSnapshot docs) {
      if (docs.exists) {
        ownerId = docs['ownerId'];
        privateChat = docs['privateChat'];
        postExist = docs['postExist'];
        messageSharing = docs['messageSharing'];
      }
    }).whenComplete(() {
      checkIfJoined(context: context, postId: postId);
      ifJoinReqSent(context: context, postId: postId);
      userOtherDetails();
    });
    notifyListeners();
  }

  Future joinPostChat({required context, required postId}) async {
    joined = true;
    notifyListeners();
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('joined_posts')
        .doc(postId)
        .set({
      'my_last_interaction': DateTime.now(),
      'last_interaction': DateTime.now(),
      'post_id': postId,
      'owner_id': ownerId,
      'joined_on': DateTime.now(),
    });
    if (ownerId !=
        Provider.of<AuthServices>(context, listen: false).getFinalUid) {
      Provider.of<AppNotificationServices>(context, listen: false)
          .sendJoinPostChatNotification(
        context: context,
        token: token,
        joinedPostChatNotification: joinedPostChatNotification!,
        id: postId,
      );
    }
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .set({
      'uid': Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'joined_on': DateTime.now(),
      'muted': false,
    });
  }

  checkOnEachMessage({required BuildContext context, required postId}) {
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .get()
        .then((DocumentSnapshot docs) {
      if (docs.exists) {
        postExist = docs['postExist'];
        messageSharing = docs['messageSharing'];
        privateChat = docs['privateChat'];
      }
    }).whenComplete(() {
      checkIfJoined(context: context, postId: postId);
      Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
          .getBBlist(context: context);
      Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
          .getBUList(context: context);
    });
    notifyListeners();
  }

  userOtherDetails() async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(ownerId)
        .get()
        .then((DocumentSnapshot documentSnapshot) {
      if (documentSnapshot.exists) {
        token = documentSnapshot['token'];
        requestToJoinPrivatePostChatNotification =
            documentSnapshot['requestToJoinPrivatePostChatNotification'];
        joinedPostChatNotification =
            documentSnapshot['joinedPostChatNotification'];
      } else {
        print('Document does not exist on the database');
      }
    });
  }

  Future checkIfJoined({required BuildContext context, required postId}) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .get();
    joined = doc.exists;
    notifyListeners();
    if (joined == true) {
      muted = doc["muted"];
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('joined_posts')
          .doc(postId)
          .update({'my_last_interaction': DateTime.now()});
    }
  }

  Future ifJoinReqSent({required BuildContext context, required postId}) async {
    try {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(ownerId)
          .collection('post_chat_join_requests')
          .doc(
              '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId')
          .get();
      joinRequestSent = doc.exists;
      notifyListeners();
    } catch (e) {}
  }

  Future removeJoinedUser({
    required String postId,
    required BuildContext context,
    required String uid,
  }) async {
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .doc(uid)
        .delete();

    FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('joined_posts')
        .doc(postId)
        .delete();

    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_notifications')
        .doc('$uid-$postId-joined_post')
        .delete();
  }

  Future sendJoinRequest(
      {required BuildContext context, required postId}) async {
    joinRequestSent = true;
    notifyListeners();
    FirebaseFirestore.instance
        .collection('users')
        .doc(ownerId)
        .collection('post_chat_join_requests')
        .doc(
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId')
        .set({
      "id":
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId',
      "time": DateTime.now(),
      "uid": Provider.of<AuthServices>(context, listen: false).getFinalUid,
      "postId": postId,
      "ownerUid": ownerId,
    }).whenComplete(() {
      Provider.of<AppNotificationServices>(context, listen: false)
          .sendJoinRequestNotification(
        context: context,
        token: token,
        requestToJoinPrivatePostChatNotification:
            requestToJoinPrivatePostChatNotification!,
        id: '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId',
      );
    });
  }

  Future unsendJoinRequest(
      {required BuildContext context, required postId}) async {
    joinRequestSent = false;
    notifyListeners();
    FirebaseFirestore.instance
        .collection('users')
        .doc(ownerId)
        .collection('post_chat_join_requests')
        .doc(
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId')
        .delete();
  }
}
