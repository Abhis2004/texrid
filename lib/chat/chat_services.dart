import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:uuid/uuid.dart';

import '../authentication/auth_services.dart';

class ChatServices with ChangeNotifier {
  var uuid = const Uuid();

  Stream<int> getUnreadNotificationCount(context) {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .snapshots()
        .map((snapshot) => snapshot.docs.length);
  }

  createGroup({
    required BuildContext context,
    required TextEditingController groupNameController,
    required TextEditingController groupDescriptionController,
    required TextEditingController groupCodeController,
  }) async {
    var v1 = uuid.v1();
    String uid = Provider.of<AuthServices>(context, listen: false)
        .getFinalUid
        .toString();
    String id =
        "${Provider.of<AuthServices>(context, listen: false).getFinalUid}$v1";
    String groupDescription = "";
    DateTime time = DateTime.now();

    if (groupDescriptionController.text.isNotEmpty) {
      groupDescription = groupDescriptionController.text.trim();
    }

    if (groupNameController.text.isNotEmpty &&
        groupCodeController.text.length >= 6 &&
        groupNameController.text.length <= 25) {
      Provider.of<BasicCommonWidgets>(context, listen: false).successAlert(
        context: context,
        text: "Group created!",
      );
      FirebaseFirestore.instance.collection("groups").doc(id).set({
        "id": id,
        "creator_uid": uid,
        "time": time,
        "group_name": groupNameController.text.trim(),
        "group_display_picture":
            "https://firebasestorage.googleapis.com/v0/b/texrid.appspot.com/o/no_profile_picture%2Fgroup_no_profile_picture.png?alt=media&token=27dfd2d9-d5b1-4b7d-9e49-d121f90c74dd",
        "display_message":
            "${Provider.of<AuthServices>(context, listen: false).getUsername} created this group",
        "group_description": groupDescription,
        "group_code": groupCodeController.text.trim(),
        "last_interaction": time,
        'messageSharing': true,
        "isDeleted": false,
      }).whenComplete(() {
        FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            .collection("conversations")
            .doc(id)
            .set({
          "type": "group_chat",
          "request_accepted": true,
          "isDeleted": false,
          "joined_on": time,
          "my_last_interaction": time,
          "last_interaction": time,
          "owner_uid": uid,
          "id": id,
          "role": "creator",
        });

        FirebaseFirestore.instance
            .collection("groups")
            .doc(id)
            .collection("joined_users")
            .doc(uid)
            .set({
          "joined_on": time,
          "uid": uid,
          "role": "creator",
          "muted": false,
        });
      }).then((value) {
        groupNameController.clear();
        groupDescriptionController.clear();
        groupCodeController.clear();
      });
    } else {
      if (groupNameController.text.isEmpty) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Enter a group name",
        );
      } else if (groupNameController.text.length > 25) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Group name cannot be more than 25 characters",
        );
      } else if (groupCodeController.text.length < 6) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Group code should be atleast 6 characters long",
        );
      }
    }
  }

  Future updateMyConversationLastInteration({
    required BuildContext context,
    required String id,
  }) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .doc(id)
        .update({
      'my_last_interaction': DateTime.now(),
    });
  }
}
