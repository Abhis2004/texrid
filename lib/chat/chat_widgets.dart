import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/chat/chat_services.dart';
import 'package:texrid/chat/group_chat_services.dart';
import 'package:texrid/chat/media_upload.dart';
import 'package:texrid/chat/post_chat_services.dart';
import 'package:texrid/chat/private_chat_services.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/text_field/text_fields.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import '../authentication/auth_services.dart';
import '../dynamic_link/dymaic_links_services.dart';
import '../posts/query_post_data.dart';
import '../profile/profile_widgets.dart';
import '../text_field/special_text_fields.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';
import '../video_player/video_player.dart';
import '../widgets/image_viewer.dart';
import 'message_widgets.dart';

class ChatWidgets with ChangeNotifier {
  final textFieldController = TextFieldEditorConstant();

  postChatMore({required BuildContext context, required postId}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Provider.of<PostChatServices>(context, listen: false).getJoined == false
            ? Container()
            : Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/log_out.json",
                  name: "Leave post chat",
                  onTap: () {
                    Provider.of<PostChatServices>(context, listen: false)
                        .joined = false;
                    notifyListeners();
                    Provider.of<QueryPostDataClass>(context, listen: false)
                        .leavePostChat(
                      postId: postId,
                      context: context,
                      ownerId:
                          Provider.of<PostChatServices>(context, listen: false)
                              .getOwnerId!,
                    );
                    Navigator.pop(context);
                  },
                  context: context,
                ),
              ),
        Provider.of<PostChatServices>(context, listen: false).getJoined == false
            ? Container()
            : Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/mute.json",
                  name: Provider.of<PostChatServices>(context, listen: false)
                              .getMuted ==
                          false
                      ? "Mute"
                      : "Unmute",
                  onTap: () {
                    if (Provider.of<PostChatServices>(context, listen: false)
                            .getMuted ==
                        false) {
                      Provider.of<PostChatServices>(context, listen: false)
                          .muted = true;
                      FirebaseFirestore.instance
                          .collection('all_posts')
                          .doc(postId)
                          .collection('joined')
                          .doc(Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid)
                          .update({
                        "muted": true,
                      });
                    } else {
                      Provider.of<PostChatServices>(context, listen: false)
                          .muted = false;
                      FirebaseFirestore.instance
                          .collection('all_posts')
                          .doc(postId)
                          .collection('joined')
                          .doc(Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid)
                          .update({
                        "muted": false,
                      });
                    }
                    Navigator.pop(context);
                  },
                  context: context,
                ),
              ),
        Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                Provider.of<PostChatServices>(context, listen: false).getOwnerId
            ? Container()
            : Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/private_chat.json",
                  name: Provider.of<PostChatServices>(context, listen: false)
                              .getPrivateChat ==
                          false
                      ? "Turn on private chatting"
                      : "Turn off private chatting",
                  onTap: () {
                    if (Provider.of<AuthServices>(context, listen: false)
                            .getFinalUid ==
                        Provider.of<PostChatServices>(context, listen: false)
                            .getOwnerId) {
                      if (Provider.of<PostChatServices>(context, listen: false)
                              .getPrivateChat ==
                          false) {
                        Provider.of<PostChatServices>(context, listen: false)
                            .privateChat = true;
                        FirebaseFirestore.instance
                            .collection('all_posts')
                            .doc(postId)
                            .update({
                          "privateChat": true,
                        });
                      } else {
                        Provider.of<PostChatServices>(context, listen: false)
                            .privateChat = false;
                        FirebaseFirestore.instance
                            .collection('all_posts')
                            .doc(postId)
                            .update({
                          "privateChat": false,
                        });
                      }
                    }

                    Navigator.pop(context);
                  },
                  context: context,
                ),
              ),
        Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                Provider.of<PostChatServices>(context, listen: false).getOwnerId
            ? Container()
            : Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButtonWithABout(
                        path: "animations/message_sharing.json",
                        name: Provider.of<PostChatServices>(context,
                                        listen: false)
                                    .getMessageSharing ==
                                false
                            ? "Turn on message sharing"
                            : "Turn off message sharing",
                        onTap: () {
                          if (Provider.of<AuthServices>(context, listen: false)
                                  .getFinalUid ==
                              Provider.of<PostChatServices>(context,
                                      listen: false)
                                  .getOwnerId) {
                            if (Provider.of<PostChatServices>(context,
                                        listen: false)
                                    .getMessageSharing ==
                                false) {
                              Provider.of<PostChatServices>(context,
                                      listen: false)
                                  .messageSharing = true;
                              FirebaseFirestore.instance
                                  .collection('all_posts')
                                  .doc(postId)
                                  .update({
                                "messageSharing": true,
                              });
                            } else {
                              Provider.of<PostChatServices>(context,
                                      listen: false)
                                  .messageSharing = false;
                              FirebaseFirestore.instance
                                  .collection('all_posts')
                                  .doc(postId)
                                  .update({
                                "messageSharing": false,
                              });
                            }
                          }

                          Navigator.pop(context);
                        },
                        context: context,
                        description:
                            "No one other than will be able to send messages. It may take some time to implement the setting."),
              ),
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/joined_users.json",
            name: "Joined users",
            onTap: () {
              postJoinedUserWidget(
                context: context,
                postId: postId,
              );
            },
            context: context,
          ),
        ),
      ],
    );
  }

  postJoinedUserWidget({
    required BuildContext context,
    required postId,
  }) {
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.only(top: 50.0),
            child: Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              appBar: AppBar(
                iconTheme: IconThemeData(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
                automaticallyImplyLeading: false,
                centerTitle: true,
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .appBarColor,
                title: Text(
                  'Joined users',
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 25.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              body: FutureBuilder(
                future: FirebaseFirestore.instance
                    .collection('all_posts')
                    .doc(postId)
                    .collection('joined')
                    .get(),
                builder: ((context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return ListView.builder(
                        itemCount: 20,
                        itemBuilder: ((context, index) {
                          return Provider.of<SkeletonLoading>(context,
                                  listen: false)
                              .profileDetLoading(context: context);
                        }));
                  }
                  if (snapshot.hasError) {
                    Container(
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .errorScreen(
                              context: context, error: "Something went wrong."),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Provider.of<BasicCommonWidgets>(context,
                            listen: false)
                        .nothingHere(
                      message: "No joined user to show.",
                      context: context,
                    );
                  }

                  return ListView(
                    children:
                        snapshot.data!.docs.map((DocumentSnapshot document) {
                      bool removed = false;
                      Map<String, dynamic> data =
                          document.data()! as Map<String, dynamic>;
                      return Container(
                        child: StatefulBuilder(builder: (ctx, setState) {
                          return removed == true
                              ? Container()
                              : Provider.of<BasicCommonWidgets>(context,
                                      listen: false)
                                  .profileDetWidget(
                                  context: context,
                                  userId: data['uid'],
                                  trailing: Provider.of<PostChatServices>(
                                                  context,
                                                  listen: false)
                                              .getOwnerId ==
                                          Provider.of<AuthServices>(context,
                                                  listen: false)
                                              .getFinalUid
                                      ? Provider.of<AuthServices>(context,
                                                      listen: false)
                                                  .getFinalUid !=
                                              data['uid']
                                          ? Provider.of<Buttons>(context,
                                                  listen: false)
                                              .button3(
                                              context: context,
                                              onTap: () {
                                                setState(() {
                                                  removed = true;
                                                });
                                                Provider.of<PostChatServices>(
                                                        context,
                                                        listen: false)
                                                    .removeJoinedUser(
                                                  postId: postId,
                                                  context: context,
                                                  uid: data["uid"],
                                                );
                                              },
                                              text: "Remove",
                                            )
                                          : null
                                      : null,
                                );
                        }),
                      );
                    }).toList(),
                  );
                }),
              ),
            ),
          );
        });
  }

  groupChatMore({required BuildContext context, required id}) {
    return Provider.of<PostChatServices>(context, listen: false).getJoined ==
            false
        ? Container()
        : Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
            context: context,
            children: [
              Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                      Provider.of<GroupChatServices>(context, listen: false)
                          .getCreatorUid
                  ? Container()
                  : Container(
                      child: Provider.of<Buttons>(context, listen: false)
                          .animationButton(
                        path: "animations/share.json",
                        name: "Invite",
                        onTap: () {
                          Provider.of<DynamicLinkServices>(context,
                                  listen: false)
                              .buildGroupDynamicLink(
                            context: context,
                            id: id,
                            groupName: Provider.of<GroupChatServices>(context,
                                    listen: false)
                                .getGroupName,
                            groupCode: Provider.of<GroupChatServices>(context,
                                    listen: false)
                                .getCode,
                            displayPicture: Provider.of<GroupChatServices>(
                                    context,
                                    listen: false)
                                .getGroupDisplayPicture,
                          );
                        },
                        context: context,
                      ),
                    ),
              Provider.of<AuthServices>(context, listen: false).getFinalUid ==
                      Provider.of<GroupChatServices>(context, listen: false)
                          .getCreatorUid
                  ? Container(
                      child: Provider.of<Buttons>(context, listen: false)
                          .animationButton(
                        path: "animations/delete.json",
                        name: "Delete group",
                        onTap: () {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .alertBox(context: context, children: [
                            Text(
                              "Delete this group?",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.merriweather(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                                fontStyle: FontStyle.italic,
                                fontWeight: FontWeight.w700,
                                fontSize: 25.0,
                              ),
                            ),
                            const SizedBox(
                              height: 10.0,
                            ),
                            SizedBox(
                              height: 150.0,
                              width: 200.0,
                              child: Lottie.asset(
                                'animations/delete.json',
                              ),
                            ),
                            const SizedBox(
                              height: 10.0,
                            ),
                            Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .button2WithColor(
                                context: context,
                                onTap: () {
                                  Provider.of<GroupChatServices>(context,
                                          listen: false)
                                      .isDeleted = true;
                                  notifyListeners();
                                  FirebaseFirestore.instance
                                      .collection('groups')
                                      .doc(id)
                                      .update({
                                    "isDeleted": true,
                                  });
                                  Navigator.pop(context);
                                  Navigator.pop(context);
                                },
                                text: "Delete",
                                color: Colors.teal,
                              ),
                            ),
                            const SizedBox(
                              height: 10.0,
                            ),
                            Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .button2(
                                          context: context,
                                          onTap: () {
                                            Navigator.pop(context);
                                          },
                                          text: "Cancel"),
                            ),
                          ]);
                        },
                        context: context,
                      ),
                    )
                  : Container(
                      child: Provider.of<Buttons>(context, listen: false)
                          .animationButton(
                        path: "animations/log_out.json",
                        name: "Leave group chat",
                        onTap: () {
                          Provider.of<GroupChatServices>(context, listen: false)
                              .joined = false;
                          notifyListeners();
                          Provider.of<GroupChatServices>(context, listen: false)
                              .leaveGroupChat(
                            id: id,
                            context: context,
                          );
                          Navigator.pop(context);
                        },
                        context: context,
                      ),
                    ),
              Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/mute.json",
                  name: Provider.of<GroupChatServices>(context, listen: false)
                              .getMuted ==
                          false
                      ? "Mute"
                      : "Unmute",
                  onTap: () {
                    if (Provider.of<GroupChatServices>(context, listen: false)
                            .getMuted ==
                        false) {
                      Provider.of<GroupChatServices>(context, listen: false)
                          .muted = true;
                      FirebaseFirestore.instance
                          .collection('groups')
                          .doc(id)
                          .collection('joined_users')
                          .doc(Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid)
                          .update({
                        "muted": true,
                      });
                    } else {
                      Provider.of<GroupChatServices>(context, listen: false)
                          .muted = false;
                      FirebaseFirestore.instance
                          .collection('groups')
                          .doc(id)
                          .collection('joined_users')
                          .doc(Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid)
                          .update({
                        "muted": false,
                      });
                    }
                    Navigator.pop(context);
                  },
                  context: context,
                ),
              ),
              Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                      Provider.of<GroupChatServices>(context, listen: false)
                          .getCreatorUid
                  ? Container()
                  : Container(
                      child: Provider.of<Buttons>(context, listen: false)
                          .animationButtonWithABout(
                              path: "animations/message_sharing.json",
                              name: Provider.of<GroupChatServices>(context,
                                              listen: false)
                                          .getMessageSharing ==
                                      false
                                  ? "Turn on message sharing"
                                  : "Turn off message sharing",
                              onTap: () {
                                if (Provider.of<AuthServices>(context,
                                            listen: false)
                                        .getFinalUid ==
                                    Provider.of<GroupChatServices>(context,
                                            listen: false)
                                        .getCreatorUid) {
                                  if (Provider.of<GroupChatServices>(context,
                                              listen: false)
                                          .getMessageSharing ==
                                      false) {
                                    Provider.of<GroupChatServices>(context,
                                            listen: false)
                                        .messageSharing = true;
                                    FirebaseFirestore.instance
                                        .collection('groups')
                                        .doc(id)
                                        .update({
                                      "messageSharing": true,
                                    });
                                  } else {
                                    Provider.of<GroupChatServices>(context,
                                            listen: false)
                                        .messageSharing = false;
                                    FirebaseFirestore.instance
                                        .collection('groups')
                                        .doc(id)
                                        .update({
                                      "messageSharing": false,
                                    });
                                  }
                                }

                                Navigator.pop(context);
                              },
                              context: context,
                              description:
                                  "No one other than you will be able to send messages. It may take some time to implement the setting."),
                    ),
              Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/joined_users.json",
                  name: "Joined users",
                  onTap: () {
                    groupJoinedUserWidget(
                      context: context,
                      id: id,
                    );
                  },
                  context: context,
                ),
              ),
            ],
          );
  }

  groupJoinedUserWidget({
    required BuildContext context,
    required id,
  }) {
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.only(top: 50.0),
            child: Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              appBar: AppBar(
                iconTheme: IconThemeData(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
                automaticallyImplyLeading: false,
                centerTitle: true,
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .appBarColor,
                title: Text(
                  'Joined users',
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 25.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              body: FutureBuilder(
                future: FirebaseFirestore.instance
                    .collection('groups')
                    .doc(id)
                    .collection('joined_users')
                    .get(),
                builder: ((context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return ListView.builder(
                        itemCount: 20,
                        itemBuilder: ((context, index) {
                          return Provider.of<SkeletonLoading>(context,
                                  listen: false)
                              .profileDetLoading(context: context);
                        }));
                  }
                  if (snapshot.hasError) {
                    Container(
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .errorScreen(
                              context: context, error: "Something went wrong."),
                    );
                  }

                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return Provider.of<BasicCommonWidgets>(context,
                            listen: false)
                        .nothingHere(
                      message: "No joined user to show.",
                      context: context,
                    );
                  }

                  return ListView(
                    children:
                        snapshot.data!.docs.map((DocumentSnapshot document) {
                      bool removed = false;
                      Map<String, dynamic> data =
                          document.data()! as Map<String, dynamic>;
                      return Container(
                        child: StatefulBuilder(builder: (ctx, setState) {
                          return removed == true
                              ? Container()
                              : Provider.of<BasicCommonWidgets>(context,
                                      listen: false)
                                  .profileDetWidget(
                                  context: context,
                                  userId: data['uid'],
                                  trailing: Provider.of<GroupChatServices>(
                                                  context,
                                                  listen: false)
                                              .getCreatorUid ==
                                          Provider.of<AuthServices>(context,
                                                  listen: false)
                                              .getFinalUid
                                      ? Provider.of<AuthServices>(context,
                                                      listen: false)
                                                  .getFinalUid !=
                                              data['uid']
                                          ? Provider.of<Buttons>(context,
                                                  listen: false)
                                              .button3(
                                              context: context,
                                              onTap: () {
                                                setState(() {
                                                  removed = true;
                                                });
                                                Provider.of<GroupChatServices>(
                                                        context,
                                                        listen: false)
                                                    .removeJoinedUser(
                                                  id: id,
                                                  context: context,
                                                  uid: data["uid"],
                                                );
                                              },
                                              text: "Remove",
                                            )
                                          : null
                                      : null,
                                );
                        }),
                      );
                    }).toList(),
                  );
                }),
              ),
            ),
          );
        });
  }

  editGroupWidget({required BuildContext context, required id}) {
    textFieldController.groupNameController = TextEditingController(
        text: Provider.of<GroupChatServices>(context, listen: false)
            .getGroupName);
    textFieldController.groupDescriptionController = TextEditingController(
        text: Provider.of<GroupChatServices>(context, listen: false)
            .getGroupDescription);
    textFieldController.groupCodeController = TextEditingController(
        text: Provider.of<GroupChatServices>(context, listen: false).getCode);
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.only(top: 50.0),
            child: Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              appBar: AppBar(
                iconTheme: IconThemeData(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
                automaticallyImplyLeading: false,
                centerTitle: true,
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .appBarColor,
                title: Text(
                  'Edit group',
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 25.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 20.0),
                      MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            Provider.of<BasicCommonWidgets>(context,
                                    listen: false)
                                .alert(
                              context: context,
                              text:
                                  "We're making some improvements to how you update your group picture, so it's temporarily unavailable. We'll bring it back soon, even better than before!",
                              onTap: () {
                                Navigator.pop(context);
                              },
                              buttonName: "Back",
                            );
                          },
                          child: Container(
                            child: Provider.of<BasicCommonWidgets>(context,
                                    listen: false)
                                .profilePicWidgetWithoutImageViewAndBadge(
                              context: context,
                              url: Provider.of<GroupChatServices>(context,
                                      listen: false)
                                  .getGroupDisplayPicture,
                              radius: 80.0,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child: Provider.of<TextFields>(context, listen: false)
                            .inputField(
                          context: context,
                          controller: textFieldController.groupNameController,
                          label: "Group name",
                          keyboardType: TextInputType.name,
                          obscureText: false,
                          textCapitalization: TextCapitalization.words,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child: Provider.of<TextFields>(context, listen: false)
                            .multiLineTextField(
                          context: context,
                          controller:
                              textFieldController.groupDescriptionController,
                          label: "Group description",
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child: Provider.of<TextFields>(context, listen: false)
                            .numOnlyInputField(
                          context: context,
                          controller: textFieldController.groupCodeController,
                          label: "Group PIN",
                        ),
                      ),
                      Text(
                        "Anyone with invitation link and this code can join the group.",
                        style: TextStyle(
                          fontSize: 12.0,
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Container(
                        child: Provider.of<Buttons>(context, listen: false)
                            .button2(
                          context: context,
                          onTap: () async {
                            if (textFieldController
                                    .groupNameController.text.isNotEmpty &&
                                textFieldController
                                        .groupCodeController.text.length >=
                                    6 &&
                                textFieldController
                                        .groupNameController.text.length <=
                                    25) {
                              FirebaseFirestore.instance
                                  .collection('groups')
                                  .doc(id)
                                  .update({
                                "group_name": textFieldController
                                    .groupNameController.text,
                                "group_description": textFieldController
                                    .groupDescriptionController.text,
                                "group_code": textFieldController
                                    .groupCodeController.text,
                              });
                              Provider.of<GroupChatServices>(context,
                                          listen: false)
                                      .groupName =
                                  textFieldController.groupNameController.text;

                              Provider.of<GroupChatServices>(context,
                                          listen: false)
                                      .groupDescription =
                                  textFieldController
                                      .groupDescriptionController.text;

                              Provider.of<GroupChatServices>(context,
                                          listen: false)
                                      .code =
                                  textFieldController.groupCodeController.text;
                              notifyListeners();
                              Navigator.pop(context);
                            } else {
                              if (textFieldController
                                  .groupNameController.text.isEmpty) {
                                Provider.of<BasicCommonWidgets>(context,
                                        listen: false)
                                    .errorAlert(
                                  context: context,
                                  error: "Enter a group name",
                                );
                              } else if (textFieldController
                                      .groupNameController.text.length >
                                  25) {
                                Provider.of<BasicCommonWidgets>(context,
                                        listen: false)
                                    .errorAlert(
                                  context: context,
                                  error:
                                      "Group name cannot be more than 25 characters",
                                );
                              } else if (textFieldController
                                      .groupCodeController.text.length <
                                  6) {
                                Provider.of<BasicCommonWidgets>(context,
                                        listen: false)
                                    .errorAlert(
                                  context: context,
                                  error:
                                      "Group code should be atleast 6 characters long",
                                );
                              }
                            }
                          },
                          text: "Save",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  createGroupWidget({required BuildContext context}) {
    return showModalBottomSheet(
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        context: context,
        builder: (BuildContext context) {
          return Padding(
            padding: const EdgeInsets.only(top: 50.0),
            child: Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              appBar: AppBar(
                iconTheme: IconThemeData(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
                automaticallyImplyLeading: false,
                centerTitle: true,
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .appBarColor,
                title: Text(
                  'New group',
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 25.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(
                      Icons.close,
                    ),
                  ),
                ],
              ),
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 150.0,
                        width: 200.0,
                        child: Lottie.asset(
                          'animations/group_chat.json',
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child: Provider.of<TextFields>(context, listen: false)
                            .inputField(
                          context: context,
                          controller: textFieldController.groupNameController,
                          label: "Group name",
                          keyboardType: TextInputType.name,
                          obscureText: false,
                          textCapitalization: TextCapitalization.words,
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child: Provider.of<TextFields>(context, listen: false)
                            .multiLineTextField(
                          context: context,
                          controller:
                              textFieldController.groupDescriptionController,
                          label: "Group description",
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child: Provider.of<TextFields>(context, listen: false)
                            .numOnlyInputField(
                          context: context,
                          controller: textFieldController.groupCodeController,
                          label: "Group PIN",
                        ),
                      ),
                      Text(
                        "Anyone with invitation link and this code can join the group.",
                        style: TextStyle(
                          fontSize: 12.0,
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                        ),
                      ),
                      Text(
                        "You can change the code later.",
                        style: TextStyle(
                          fontSize: 12.0,
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                        ),
                      ),
                      const SizedBox(height: 20.0),
                      Container(
                        child: Provider.of<Buttons>(context, listen: false)
                            .button2(
                          context: context,
                          onTap: () {
                            Provider.of<ChatServices>(context, listen: false)
                                .createGroup(
                              context: context,
                              groupNameController:
                                  textFieldController.groupNameController,
                              groupDescriptionController: textFieldController
                                  .groupDescriptionController,
                              groupCodeController:
                                  textFieldController.groupCodeController,
                            );
                          },
                          text: "Create",
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
  }

  profileSuggestionWidget({
    required BuildContext context,
    required TextEditingController controller,
  }) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .suggestionBox(
      context: context,
      suggestionWidget:
          Consumer<SpecialTextFields>(builder: (context, specialTextFields, _) {
        return specialTextFields.getProfilesSnapshotData == null
            ? Center(
                child: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .loadinganimation(context),
              )
            : Expanded(
                child: ListView(
                  children: specialTextFields.getProfilesSnapshotData!.docs
                      .map((DocumentSnapshot document) {
                    Map<String, dynamic> data =
                        document.data()! as Map<String, dynamic>;
                    return Provider.of<ProfileWidgets>(context, listen: false)
                        .recommendedProfile(
                      context: context,
                      url: data["profilePic"],
                      name: data["name"],
                      username: data["username"],
                      authenticated: data["authenticated"],
                      verified: data["verified"],
                      toProfile: () {
                        List<String> words = controller.text.split(' ');
                        words.removeLast();
                        controller.text = words.join(' ');
                        controller.text += " @${data["username"]} ";
                      },
                    ) as Widget;
                  }).toList(),
                ),
              );
      }),
    );
  }

  privateChatListTile({
    required BuildContext context,
    required String userId,
    required String displayText,
    required trailing,
  }) {
    return FutureBuilder<DocumentSnapshot>(
        future:
            FirebaseFirestore.instance.collection('users').doc(userId).get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Provider.of<SkeletonLoading>(context, listen: false)
                .profileDetLoading(context: context);
          }

          final userName = snapshot.data!['username'];
          final profilePic = snapshot.data!['profilePic'];
          final authenticated = snapshot.data!['authenticated'];
          final verified = snapshot.data!['verified'];

          return ListTile(
            onTap: () {
              Provider.of<PrivateChatServices>(context, listen: false)
                  .toPrivateChat(
                context: context,
                uid: userId,
              );
            },
            leading: Provider.of<BasicCommonWidgets>(context, listen: false)
                .profilePicWidget(
              context: context,
              url: profilePic,
              radius: 25.0,
              toProfile: () {
                context.pushNamed(RouteConstants.profile, params: {
                  'username': userName.toString().trim(),
                });
              },
              showButton: true,
              authenticated: authenticated,
              verified: verified,
            ),
            title: Text(
              userName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
                fontSize: 15.0,
              ),
            ),
            subtitle: Text(
              displayText,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            trailing: trailing,
          );
        });
  }

  bottomOptions({
    required BuildContext context,
    required optionName,
    required onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          // margin: const EdgeInsets.symmetric(horizontal: 8.0),
          height: 50.0,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.0),
            border: Border.all(
              color: Provider.of<ThemeServices>(context, listen: false)
                  .indicatorColor,
            ),
          ),
          child: Center(
            child: Text(
              optionName,
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
                overflow: TextOverflow.ellipsis,
                fontSize: 18.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  selectMediaWidget({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: 'animations/gallery.json',
            name: "Image",
            onTap: () {
              if (kIsWeb) {
                Provider.of<MediaUpload>(context, listen: false)
                    .pickImageFileWeb(context: context);
              } else {
                Provider.of<MediaUpload>(context, listen: false)
                    .pickImageFile(context: context);
              }

              Navigator.pop(context);
            },
            context: context,
          ),
        ),
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: 'animations/video.json',
            name: "Video",
            onTap: () {
              if (kIsWeb) {
                Provider.of<MediaUpload>(context, listen: false)
                    .pickVideoFileWeb(context: context);
              } else {
                Provider.of<MediaUpload>(context, listen: false)
                    .pickVideoFile(context: context);
              }
              Navigator.pop(context);
            },
            context: context,
          ),
        ),
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: 'animations/document.json',
            name: "Document",
            onTap: () {
              if (kIsWeb) {
                Provider.of<MediaUpload>(context, listen: false)
                    .pickDocumentFileWeb(context: context);
              } else {
                Provider.of<MediaUpload>(context, listen: false)
                    .pickDocumentFile(context: context);
              }
              Navigator.pop(context);
            },
            context: context,
          ),
        ),
      ],
    );
  }

  replyWidget({
    required BuildContext context,
    required cancelReply,
    required message,
    required mediaUrl,
    required mediaType,
  }) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: 300.0,
      ),
      margin: const EdgeInsets.all(8.0),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        border: Border.all(
          color: Colors.teal,
        ),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: ListView(
        shrinkWrap: true,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              IconButton(
                onPressed: cancelReply,
                icon: Icon(
                  Icons.clear,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
            ],
          ),
          mediaUrl == []
              ? Container()
              : Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Provider.of<MessageWidgets>(context, listen: false)
                        .mediaHandler(
                      context: context,
                      mediaType: mediaType,
                      mediaUrl: mediaUrl,
                      borderColor: Colors.teal,
                    )
                  ],
                ),
          const SizedBox(height: 5.0),
          message == null
              ? Container()
              : Text(
                  message.toString(),
                  maxLines: 3,
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 16.0,
                  ),
                )
        ],
      ),
    );
  }

  bottomWritingSpace({
    required BuildContext context,
    required TextEditingController controller,
    required hintText,
    required onKey,
    required sendMessage,
  }) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
        ),
        color:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      ),
      child: Row(
        children: [
          Container(
            height: 50.0,
          ),
          Consumer<PostChatServices>(builder: (context, postChatServices, _) {
            return postChatServices.getReplying == true
                ? Container()
                : IconButton(
                    onPressed: () {
                      if (postChatServices.getReplying == false) {
                        selectMediaWidget(context: context);
                      }
                    },
                    icon: Icon(
                      Icons.attach_file,
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                    ),
                  );
          }),
          Expanded(
            child: Container(
              constraints: const BoxConstraints(
                maxHeight: 150.0,
              ),
              margin: const EdgeInsets.all(5.0),
              padding: const EdgeInsets.symmetric(vertical: 2.0),
              child: Provider.of<SpecialTextFields>(context, listen: false)
                  .chatTextField(
                context: context,
                controller: controller,
                hintText: hintText,
                onKey: onKey,
              ),
            ),
          ),
          IconButton(
            onPressed: sendMessage,
            icon: Icon(
              Icons.send,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
        ],
      ),
    );
  }

  groupChatListTile({
    required BuildContext context,
    required String id,
    required myLastInteraction,
  }) {
    return FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance.collection('groups').doc(id).get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Provider.of<SkeletonLoading>(context, listen: false)
                .profileDetLoading(context: context);
          }

          if (snapshot.hasError) {
            return Provider.of<BasicCommonWidgets>(context, listen: false)
                .errorAlert(
              context: context,
              error: "Something went wrong",
            );
          }

          if (snapshot.hasData && !snapshot.data!.exists) {
            return Provider.of<BasicCommonWidgets>(context, listen: false)
                .errorAlert(
              context: context,
              error: "Document does not exist",
            );
          }

          final groupName = snapshot.data!['group_name'];
          final displayPicture = snapshot.data!['group_display_picture'];
          final displayMessage = snapshot.data!['display_message'];

          return ListTile(
            onTap: () {
              Provider.of<GroupChatServices>(context, listen: false)
                  .updateMyJoinedGroupLastInteration(
                context: context,
                id: id,
              );

              context.pushNamed(RouteConstants.groupChat, params: {
                'id': id,
              });
            },
            leading: Provider.of<BasicCommonWidgets>(context, listen: false)
                .profilePicWidget(
              context: context,
              url: displayPicture,
              radius: 25.0,
              toProfile: () {},
              showButton: false,
              authenticated: false,
              verified: false,
            ),
            title: Text(
              groupName,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
                fontSize: 15.0,
              ),
            ),
            subtitle: Text(
              displayMessage,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            trailing: DateTime.fromMicrosecondsSinceEpoch(snapshot
                        .data!['last_interaction'].microsecondsSinceEpoch)
                    .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                        myLastInteraction.microsecondsSinceEpoch))
                ? Icon(
                    Icons.mark_unread_chat_alt,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  )
                : null,
          );
        });
  }

  groupInfo({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .alertBox(context: context, children: [
      Container(
        child: Provider.of<BasicCommonWidgets>(context, listen: false)
            .profilePicWidgetWithoutImageViewAndBadge(
          context: context,
          url: Provider.of<GroupChatServices>(context, listen: false)
              .getGroupDisplayPicture,
          radius: 80.0,
        ),
      ),
      const SizedBox(height: 10.0),
      Text(
        Provider.of<GroupChatServices>(context, listen: false).getGroupName!,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
          fontWeight: FontWeight.w700,
          fontSize: 25.0,
        ),
      ),
      const SizedBox(height: 10.0),
      SizedBox(
        width: 400.0,
        child: Text(
          Provider.of<GroupChatServices>(context, listen: false)
              .getGroupDescription!,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
        ),
      ),
    ]);
  }

  chatMediaPreview({required String id, required sendMedia}) {
    return Consumer<MediaUpload>(builder: (context, mediaUpload, _) {
      return mediaUpload.getMediaType == null
          ? Container()
          : Container(
              //constraints: const BoxConstraints(maxHeight: 300.0),
              padding: const EdgeInsets.all(8.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.0),
                border: Border.all(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                ),
                color: Provider.of<ThemeServices>(context, listen: false)
                    .backgroundColor,
              ),

              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  mediaUpload.getMediaType == "image"
                      ? Container(
                          constraints: BoxConstraints(
                            maxHeight: 400.0,
                            maxWidth: MediaQuery.of(context).size.width * 0.5,
                          ),
                          child: MouseRegion(
                            cursor: SystemMouseCursors.click,
                            child: kIsWeb
                                ? mediaUpload.getMediaFileBytes.length > 1
                                    ? ListView.builder(
                                        itemCount: mediaUpload
                                            .getMediaFileBytes.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ImageViewer(
                                              child: Image(
                                                image: MemoryImage(mediaUpload
                                                    .getMediaFileBytes[index]),
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : ImageViewer(
                                        child: Image(
                                          image: MemoryImage(
                                            mediaUpload.getMediaFileBytes[0],
                                          ),
                                        ),
                                      )
                                : mediaUpload.getMediaFiles.length > 1
                                    ? ListView.builder(
                                        itemCount:
                                            mediaUpload.getMediaFiles.length,
                                        itemBuilder: (context, index) {
                                          return Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: ImageViewer(
                                              child: Image(
                                                image: FileImage(
                                                  mediaUpload
                                                      .getMediaFiles[index],
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : ImageViewer(
                                        child: Image(
                                          image: FileImage(
                                            mediaUpload.getMediaFiles[0],
                                          ),
                                        ),
                                      ),
                          ),
                        )
                      : mediaUpload.getMediaType == "video"
                          ? Container(
                              constraints: BoxConstraints(
                                maxHeight: 400.0,
                                maxWidth:
                                    MediaQuery.of(context).size.width * 0.5,
                              ),
                              child: kIsWeb
                                  ? mediaUpload.getMediaFileBytes.length > 1
                                      ? ListView.builder(
                                          itemCount: mediaUpload
                                              .getMediaFileBytes.length,
                                          itemBuilder: (context, index) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: VideoPlayerView(
                                                dataSourceType:
                                                    DataSource.uint8List,
                                                uint8List: mediaUpload
                                                    .getMediaFileBytes[index],
                                                url: "",
                                              ),
                                            );
                                          },
                                        )
                                      : VideoPlayerView(
                                          dataSourceType: DataSource.uint8List,
                                          uint8List:
                                              mediaUpload.getMediaFileBytes[0],
                                          url: "",
                                        )
                                  : mediaUpload.getMediaFiles.length > 1
                                      ? ListView.builder(
                                          itemCount:
                                              mediaUpload.getMediaFiles.length,
                                          itemBuilder: (context, index) {
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: VideoPlayerView(
                                                dataSourceType: DataSource.file,
                                                filePath: mediaUpload
                                                    .getMediaPath[index],
                                                url: '',
                                              ),
                                            );
                                          },
                                        )
                                      : VideoPlayerView(
                                          dataSourceType: DataSource.file,
                                          filePath: mediaUpload.getMediaPath[0],
                                          url: '',
                                        ),
                            )
                          : mediaUpload.getMediaType == "document"
                              ? Container(
                                  constraints: BoxConstraints(
                                    maxHeight: 400.0,
                                    maxWidth:
                                        MediaQuery.of(context).size.width * 0.5,
                                  ),
                                  child: Provider.of<Buttons>(context,
                                          listen: false)
                                      .animationButton(
                                    path: "animations/document.json",
                                    name: "document",
                                    onTap: () {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          backgroundColor:
                                              Provider.of<ThemeServices>(
                                                      context,
                                                      listen: false)
                                                  .backgroundColor,
                                          content: Text(
                                            kIsWeb
                                                ? "${mediaUpload.getMediaFileBytes.length} document files selected"
                                                : "${mediaUpload.getMediaFiles.length} document files selected",
                                            style: TextStyle(
                                              color: Provider.of<ThemeServices>(
                                                      context,
                                                      listen: false)
                                                  .textColor,
                                            ),
                                          ),
                                          duration: const Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    context: context,
                                  ),
                                )
                              : Container(),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      mediaUpload.getMediaUploading == false
                          ? Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .button3(
                                          context: context,
                                          onTap: sendMedia,
                                          text: "Send"),
                            )
                          : Container(),
                      const SizedBox(height: 5.0),
                      mediaUpload.getMediaUploading == false
                          ? Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .button3(
                                          context: context,
                                          onTap: () {
                                            mediaUpload.clearMedia();
                                          },
                                          text: "Cancel"),
                            )
                          : Text(
                              kIsWeb
                                  ? mediaUpload.uploadedFiles !=
                                          mediaUpload.mediaFileBytes.length
                                      ? "Uploaded: ${mediaUpload.uploadedFiles} of ${mediaUpload.mediaFileBytes.length}"
                                      : "Uploaded!"
                                  : mediaUpload.uploadedFiles !=
                                          mediaUpload.mediaFiles.length
                                      ? "Uploaded: ${mediaUpload.uploadedFiles} of ${mediaUpload.mediaFiles.length}"
                                      : "Uploaded!",
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ],
                  ),
                ],
              ),
            );
    });
  }

  privateChatMore({required BuildContext context, required id}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/mute.json",
            name: Provider.of<PrivateChatServices>(context, listen: false)
                        .getMuted ==
                    false
                ? "Mute"
                : "Unmute",
            onTap: () {
              if (Provider.of<PrivateChatServices>(context, listen: false)
                      .getMuted ==
                  false) {
                Provider.of<PrivateChatServices>(context, listen: false).muted =
                    true;
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(Provider.of<AuthServices>(context, listen: false)
                        .getFinalUid)
                    .collection("conversations")
                    .doc(id)
                    .update({
                  "muted": true,
                });
              } else {
                Provider.of<PrivateChatServices>(context, listen: false).muted =
                    false;
                FirebaseFirestore.instance
                    .collection('users')
                    .doc(Provider.of<AuthServices>(context, listen: false)
                        .getFinalUid)
                    .collection("conversations")
                    .doc(id)
                    .update({
                  "muted": false,
                });
              }
              Navigator.pop(context);
            },
            context: context,
          ),
        ),
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/hide.json",
            name: "Hide chat",
            onTap: () {
              FirebaseFirestore.instance
                  .collection("users")
                  .doc(Provider.of<AuthServices>(context, listen: false)
                      .getFinalUid)
                  .collection("conversations")
                  .doc(id)
                  .update({
                "isDeleted": true,
              });
              Navigator.pop(context);
              Navigator.pop(context);
            },
            context: context,
          ),
        ),
      ],
    );
  }
}
