import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/functions.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../app_notifications/app_notification_services.dart';
import '../authentication/auth_services.dart';
import '../report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import '../routes/route_constants.dart';

class PrivateChatServices with ChangeNotifier {
  String? oUid;
  String? get getOUid => oUid;

  DateTime? visibleFrom;
  DateTime? get getVisibleFrom => visibleFrom;

  List tokenId = [];
  List get getTokenId => tokenId;

  bool newMessageNotificationSent = false;
  bool get getNewMessageNotificationSent => newMessageNotificationSent;

  bool? muted;
  bool? get getMuted => muted;

  bool? oUserMuted;
  bool? get getOUserMuted => oUserMuted;

  String? username;
  String? get getUsername => username;

  String? displayPicture;
  String? get getDisplayPicture => displayPicture;

  String? token;
  String? get getToken => token;

  bool? isRequestAccepted;
  bool? get getIsRequestAccepted => isRequestAccepted;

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

  checkOnEachMessage({required BuildContext context}) {
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBBlist(context: context);
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBUList(context: context);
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

  cancelReplying() {
    rMMentions = [];
    repliedDownloadUrls = [];
    replying = false;
    notifyListeners();
  }

  Future deleteMessage(
      {required BuildContext context, required id, required docId}) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .doc(id)
        .collection('chat')
        .doc(docId)
        .update({
      'isDeleted': true,
    });
    await FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .doc(id)
        .collection('chat')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) async {
        if (docId == doc['replied_message_id']) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(
                  Provider.of<AuthServices>(context, listen: false).getFinalUid)
              .collection("conversations")
              .doc(id)
              .collection('chat')
              .doc(doc['message_id'])
              .update({
            'isRepliedMessageDeleted': true,
          });
        }
      });
    });

    await FirebaseFirestore.instance
        .collection('users')
        .doc(oUid)
        .collection("conversations")
        .doc(id)
        .collection('chat')
        .doc(docId)
        .update({
      'isDeleted': true,
    });
    await FirebaseFirestore.instance
        .collection('users')
        .doc(oUid)
        .collection("conversations")
        .doc(id)
        .collection('chat')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) async {
        if (docId == doc['replied_message_id']) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(oUid)
              .collection("conversations")
              .doc(id)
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
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('conversations')
          .doc(id)
          .collection("chat")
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
      FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('conversations')
          .doc(id)
          .update({
        "display_message":
            "${Provider.of<AuthServices>(context, listen: false).getUsername}: $message"
      });

      FirebaseFirestore.instance
          .collection('users')
          .doc(oUid)
          .collection('conversations')
          .doc(id)
          .collection("chat")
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
      FirebaseFirestore.instance
          .collection('users')
          .doc(oUid)
          .collection('conversations')
          .doc(id)
          .update({
        "display_message":
            "${Provider.of<AuthServices>(context, listen: false).getUsername}: $message"
      });

      deletionRequestManager(context: context, id: id);

      if (newMessageNotificationSent == false) {
        Provider.of<AppNotificationServices>(context, listen: false)
            .sendNewMessageNotification(
                context: context,
                token: token,
                muted: oUserMuted!,
                isRequestAccepted: isRequestAccepted!);
      }

      newMessageNotificationSent = true;

      mentions = [];

      updateChatLastInteraction(context: context, id: id);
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
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .doc(id)
        .collection("chat")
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
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .doc(id)
        .update({
      "display_message":
          "${Provider.of<AuthServices>(context, listen: false).getUsername}: $message"
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(oUid)
        .collection('conversations')
        .doc(id)
        .collection("chat")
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
    FirebaseFirestore.instance
        .collection('users')
        .doc(oUid)
        .collection('conversations')
        .doc(id)
        .update({
      "display_message":
          "${Provider.of<AuthServices>(context, listen: false).getUsername}: $message"
    });

    deletionRequestManager(context: context, id: id);

    if (newMessageNotificationSent == false) {
      Provider.of<AppNotificationServices>(context, listen: false)
          .sendNewMessageNotification(
              context: context,
              token: token,
              muted: oUserMuted!,
              isRequestAccepted: isRequestAccepted!);
    }

    newMessageNotificationSent = true;

    mentions = [];
    rMMentions = [];
    updateChatLastInteraction(context: context, id: id);
  }

  getImpDetails({required BuildContext context, required chatId}) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(oUid)
        .get()
        .then((DocumentSnapshot docs) {
      username = docs["username"];
      displayPicture = docs["profilePic"];
      token = docs["token"];
      notifyListeners();
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(oUid)
        .collection("conversations")
        .doc(chatId)
        .get()
        .then((DocumentSnapshot docs) {
      oUserMuted = docs["muted"];
      isRequestAccepted = docs["request_accepted"];
      notifyListeners();
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .doc(chatId)
        .get()
        .then((DocumentSnapshot docs) {
      // visibleFrom = docs["visible_from"];
      muted = docs["muted"];
      notifyListeners();
    });
  }

  clear() {
    muted = null;
    oUserMuted = null;
    username = null;
    displayPicture = null;
    oUid = null;
    newMessageNotificationSent = false;

    notifyListeners();
  }

  removeSubstring({required BuildContext context, required id}) {
    clear();

    String substring =
        "${Provider.of<AuthServices>(context, listen: false).getFinalUid}";
    int start = id.indexOf(substring);
    if (start == -1) {
      return id;
    }

    int end = start + substring.length;

    oUid = id.substring(0, start) + id.substring(end);
    print(oUid);

    tokenId.addAll([
      "${Provider.of<AuthServices>(context, listen: false).getFinalUid}$oUid",
      "$oUid${Provider.of<AuthServices>(context, listen: false).getFinalUid}"
    ]);

    checkConvoExist(context: context, id: id);
  }

  deletionRequestManager({required BuildContext context, required id}) async {
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .doc(id)
        .update({
      "request_accepted": true,
      "isDeleted": false,
    });
    FirebaseFirestore.instance
        .collection("users")
        .doc(oUid)
        .collection("conversations")
        .doc(id)
        .update({
      "isDeleted": false,
    });
  }

  checkConvoExist({required BuildContext context, required id}) async {
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .where("id", isEqualTo: id)
        .get()
        .then((snapshot) {
      if (snapshot.docs.isEmpty) {
        print("Don't exist. Updating");
        DateTime time = DateTime.now();
        FirebaseFirestore.instance
            .collection("users")
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .collection("conversations")
            .doc(id)
            .set({
          "id": id,
          "uid": Provider.of<AuthServices>(context, listen: false).getFinalUid,
          "ouid": oUid,
          "request_accepted": true,
          "isDeleted": true,
          "time": time,
          "visible_from": time,
          "last_interaction": time,
          "my_last_interaction": time,
          "type": "private_chat",
          "display_message": "",
          "muted": false,
        });
        FirebaseFirestore.instance
            .collection("users")
            .doc(oUid)
            .collection("conversations")
            .doc(id)
            .set({
          "id": id,
          "uid": oUid,
          "ouid": Provider.of<AuthServices>(context, listen: false).getFinalUid,
          "request_accepted": false,
          "isDeleted": true,
          "time": time,
          "visible_from": time,
          "last_interaction": time,
          "my_last_interaction": time,
          "type": "private_chat",
          "display_message": "",
          "muted": false,
        });
      } else {
        print("Doc exist. DONE");
        updateMyLastInteraction(context: context, id: id);
      }
    }).whenComplete(() {
      getImpDetails(context: context, chatId: id);
    });
  }

  updateMyLastInteraction({required BuildContext context, required id}) async {
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .doc(id)
        .update({
      "my_last_interaction": DateTime.now(),
    });
  }

  updateChatLastInteraction(
      {required BuildContext context, required id}) async {
    DateTime time = DateTime.now();
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection("conversations")
        .doc(id)
        .update({
      "last_interaction": time,
      "my_last_interaction": DateTime.now(),
    });
    FirebaseFirestore.instance
        .collection("users")
        .doc(oUid)
        .collection("conversations")
        .doc(id)
        .update({
      "last_interaction": time,
    });
  }

  toPrivateChat({required BuildContext context, required String uid}) {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid) {
      FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection("conversations")
          .where("ouid", isEqualTo: uid)
          .get()
          .then((snapshot) {
        if (snapshot.docs.isEmpty) {
          print("Don't exist.");
          context.pushNamed(RouteConstants.privateChat, params: {
            'id':
                "${Provider.of<AuthServices>(context, listen: false).getFinalUid}$uid"
          });
        } else {
          print("Doc exist.");
          snapshot.docs.forEach((doc) {
            print("Doc Id: ${doc["id"]}");

            context.pushNamed(RouteConstants.privateChat,
                params: {'id': doc["id"]});
          });
        }
      });
    }
  }
}
