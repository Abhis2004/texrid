import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/functions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../app_notifications/app_notification_services.dart';
import '../authentication/auth_services.dart';

class GroupChatServices with ChangeNotifier {
  bool? isDeleted;
  bool? get getIsDeleted => isDeleted;

  String? code;
  String? get getCode => code;

  String? creatorUid;
  String? get getCreatorUid => creatorUid;

  String? groupName;
  String? get getGroupName => groupName;

  String? groupDescription;
  String? get getGroupDescription => groupDescription;

  String? groupDisplayPicture;
  String? get getGroupDisplayPicture => groupDisplayPicture;

  bool? joined;
  bool? get getJoined => joined;

  bool? muted;
  bool? get getMuted => muted;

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

  bool? messageSharing;
  bool? get getMessageSharing => messageSharing;

  List mentions = [];
  List get getMentions => mentions;

  List rMMentions = [];
  List get getRMMentions => rMMentions;

  String? repliedMediaType;
  String? get getRepliedMediaType => repliedMediaType;

  List repliedDownloadUrls = [];
  List get getRepliedDownloadUrls => repliedDownloadUrls;

  checkIfMuted({required BuildContext context, required id}) async {
    FirebaseFirestore.instance
        .collection("groups")
        .doc(id)
        .collection("joined_users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .get()
        .then((DocumentSnapshot docs) {
      muted = docs["muted"];
    });
  }

  leaveGroupChat({required BuildContext context, required id}) {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      String uid = Provider.of<AuthServices>(context, listen: false)
          .getFinalUid
          .toString();
      FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("conversations")
          .doc(id)
          .delete();
      FirebaseFirestore.instance
          .collection("groups")
          .doc(id)
          .collection("joined_users")
          .doc(uid)
          .delete();
    }
  }

  removeJoinedUser(
      {required BuildContext context, required id, required uid}) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid ==
            creatorUid) {
      FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("conversations")
          .doc(id)
          .delete();
      FirebaseFirestore.instance
          .collection("groups")
          .doc(id)
          .collection("joined_users")
          .doc(uid)
          .delete();
    }
  }

  joinGroup({required context, required id}) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      DateTime time = DateTime.now();
      String uid = Provider.of<AuthServices>(context, listen: false)
          .getFinalUid
          .toString();
      joined = true;
      notifyListeners();
      FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          .collection("conversations")
          .doc(id)
          .set({
        "isDeleted": false,
        "joined_on": time,
        "last_interaction": time,
        "my_last_interaction": time,
        "owner_uid": creatorUid,
        "id": id,
        "role": "participant",
        "type": "group_chat",
        "request_accepted": true,
      });
      FirebaseFirestore.instance
          .collection("groups")
          .doc(id)
          .collection("joined_users")
          .doc(uid)
          .set({
        "joined_on": time,
        "uid": uid,
        "role": "participant",
        "muted": false,
      });
    }
  }

  Future deleteMessage({
    required postId,
    required messageId,
    required BuildContext context,
  }) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(postId)
          .collection('chat')
          .doc(messageId)
          .update({
        'isDeleted': true,
      });
      await FirebaseFirestore.instance
          .collection('groups')
          .doc(postId)
          .collection('chat')
          .get()
          .then((QuerySnapshot querySnapshot) {
        querySnapshot.docs.forEach((doc) async {
          if (messageId == doc['replied_message_id']) {
            await FirebaseFirestore.instance
                .collection('groups')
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
  }

  send({
    required context,
    required postId,
    required TextEditingController chatFieldController,
  }) async {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      if (replying == false) {
        if (chatFieldController.text.isNotEmpty) {
          mentions =
              extractDetections(chatFieldController.text.trim(), atSignRegExp);
          addTextMessage(
            context: context,
            id: postId,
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
            id: postId,
            message: chatFieldController.text.trim(),
            chatFieldController: chatFieldController,
          );
        }
      }
    }
  }

  Future addTextMessage({
    required context,
    required id,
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
          .collection('groups')
          .doc(id)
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
      FirebaseFirestore.instance.collection("groups").doc(id).update({
        "display_message":
            "${Provider.of<AuthServices>(context, listen: false).getUsername}: $message"
      });

      if (newMessageNotificationSent == false) {
        Provider.of<AppNotificationServices>(context, listen: false)
            .sendNewGroupMessageNotification(
          context: context,
          id: id,
          groupName: groupName,
        );
      }

      newMessageNotificationSent = true;

      mentions = [];
      updateGroupLastInteraction(id: id);
      updateJoinedUserGroupLastInteraction(context: context, id: id);
    } catch (e) {
      print(e);
    }
  }

  Future addTextReply({
    required context,
    required id,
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
        .collection('groups')
        .doc(id)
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
    FirebaseFirestore.instance.collection("groups").doc(id).update({
      "display_message":
          "${Provider.of<AuthServices>(context, listen: false).getUsername}: $message"
    });
    if (newMessageNotificationSent == false) {
      Provider.of<AppNotificationServices>(context, listen: false)
          .sendNewGroupMessageNotification(
        context: context,
        id: id,
        groupName: groupName,
      );
    }

    newMessageNotificationSent = true;

    mentions = [];
    rMMentions = [];
    updateGroupLastInteraction(id: id);
    updateJoinedUserGroupLastInteraction(context: context, id: id);
  }

  Future updateGroupLastInteraction({required id}) async {
    FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .update({'last_interaction': DateTime.now()});
  }

  Future updateJoinedUserGroupLastInteraction({
    required BuildContext context,
    required id,
  }) async {
    FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .collection('joined_users')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) {
        print(doc["uid"]);
        if (doc['uid'] ==
            Provider.of<AuthServices>(context, listen: false).getFinalUid) {
          FirebaseFirestore.instance
              .collection('users')
              .doc(doc["uid"])
              .collection('conversations')
              .doc(id)
              .update({
            'last_interaction': DateTime.now(),
            'my_last_interaction': DateTime.now(),
          });
        } else {
          FirebaseFirestore.instance
              .collection('users')
              .doc(doc["uid"])
              .collection('conversations')
              .doc(id)
              .update({
            'last_interaction': DateTime.now(),
          });
        }
      });
    });
  }

  Future updateMyJoinedGroupLastInteration(
      {required BuildContext context, required String id}) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .doc(id)
        .update({
      'my_last_interaction': DateTime.now(),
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
    isDeleted = null;

    code = null;

    creatorUid = null;

    groupName = null;

    groupDescription = null;

    groupDisplayPicture = null;

    joined = null;

    replying = false;

    replyingOnMessageType = null;

    replyingOnMessage = null;

    replyingOnMessageId = null;

    replyingToUid = null;

    mentions = [];

    rMMentions = [];

    repliedMediaType = null;

    repliedDownloadUrls = [];

    notifyListeners();
  }

  getGroupDetails({required context, required id}) async {
    clear();
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .collection('joined_users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .get();
    joined = doc.exists;
    //  notifyListeners();
    if (joined == true) {
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('conversations')
          .doc(id)
          .update({'my_last_interaction': DateTime.now()});
    }

    ///-------------------------------///

    await FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .get()
        .then((DocumentSnapshot docs) {
      if (docs.exists) {
        creatorUid = docs["creator_uid"].toString();
        isDeleted = docs["isDeleted"];
        code = docs["group_code"].toString();
        groupName = docs["group_name"].toString();
        groupDescription = docs["group_description"].toString();
        groupDisplayPicture = docs["group_display_picture"].toString();
        messageSharing = docs['messageSharing'];
        notifyListeners();
      }
    });
    checkIfMuted(context: context, id: id);
  }

  Future checkOnEachMessage(
      {required BuildContext context, required id}) async {
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .collection('joined_users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .get();
    joined = doc.exists;
    FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .get()
        .then((DocumentSnapshot docs) {
      isDeleted = docs["isDeleted"];
      messageSharing = docs['messageSharing'];
    });
    notifyListeners();
  }
}
