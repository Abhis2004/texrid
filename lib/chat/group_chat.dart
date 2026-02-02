import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:texrid/chat/chat_widgets.dart';
import 'package:texrid/chat/group_chat_services.dart';
import 'package:texrid/chat/message_widgets.dart';
import 'package:texrid/text_field/special_text_fields.dart';
import 'package:texrid/text_field/text_fields.dart';
import 'package:texrid/widgets/buttons.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import 'media_upload.dart';

class GroupChat extends StatefulWidget {
  final String id;
  const GroupChat({super.key, required this.id});

  @override
  State<GroupChat> createState() => _GroupChatState();
}

class _GroupChatState extends State<GroupChat> {
  final textFieldController = TextFieldEditorConstant();
  @override
  void initState() {
    Provider.of<MediaUpload>(context, listen: false).clearMedia();
    Provider.of<GroupChatServices>(context, listen: false)
        .getGroupDetails(context: context, id: widget.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Provider.of<AuthServices>(context, listen: false).getFinalUid == null
        ? Scaffold(
            backgroundColor: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
            body: Center(
              child: SingleChildScrollView(
                child: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .signInToaccessScreen(
                        context: context,
                        onSingIn: () {
                          context.pushNamed(RouteConstants.login);
                        }),
              ),
            ),
          )
        : ResponsiveLayout(
            mobileBody: mobileBody(), desktopBody: desktopBody());
  }

  mobileBody() {
    return body(desktop: false);
  }

  desktopBody() {
    return body(desktop: true);
  }

  waiting() {
    return Scaffold(
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        automaticallyImplyLeading: kIsWeb ? false : true,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        centerTitle: true,
        title: Text(
          'teXrid messenger',
          style: GoogleFonts.merriweather(
            fontSize: 25.0,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w700,
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
        ),
      ),
      body: Center(
        child: Provider.of<BasicCommonWidgets>(context, listen: false)
            .loadinganimation(context),
      ),
    );
  }

  bool left = false;

  groupDeletedalert({required String message}) {
    return Scaffold(
      appBar: AppBar(
        iconTheme: IconThemeData(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        automaticallyImplyLeading: kIsWeb ? false : true,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        centerTitle: true,
        title: Text(
          'teXrid messenger',
          style: GoogleFonts.merriweather(
            fontSize: 25.0,
            fontStyle: FontStyle.italic,
            fontWeight: FontWeight.w700,
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
        ),
      ),
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      body: Column(
        children: [
          Provider.of<BasicCommonWidgets>(context, listen: false)
              .alertScreen(context: context, text: message),
          const SizedBox(height: 10.0),
          StatefulBuilder(builder: (context, setState) {
            return left == true
                ? Container()
                : Provider.of<Buttons>(context, listen: false).button2(
                    context: context,
                    onTap: () {
                      if (Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid ==
                          Provider.of<GroupChatServices>(context, listen: false)
                              .getCreatorUid) {
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .collection("conversations")
                            .doc(widget.id)
                            .update({
                          "isDeleted": true,
                        });
                      } else {
                        Provider.of<GroupChatServices>(context, listen: false)
                            .leaveGroupChat(
                          context: context,
                          id: widget.id,
                        );
                      }
                      setState(() {
                        left = true;
                      });
                    },
                    text: "Leave",
                  );
          }),
        ],
      ),
    );
  }

  body({required desktop}) {
    return StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('groups')
            .doc(widget.id)
            .collection('chat')
            .orderBy('sending_time', descending: true)
            .snapshots(),
        builder: ((context, snapshot) {
          return Consumer4<GroupChatServices, AuthServices, MessageWidgets,
                  ChatWidgets>(
              builder: (context, groupChatServices, authServices,
                  messageWidgets, chatWidgets, _) {
            if (snapshot.connectionState == ConnectionState.waiting ||
                groupChatServices.getJoined == null ||
                groupChatServices.getCreatorUid == null ||
                groupChatServices.getIsDeleted == null ||
                groupChatServices.getMessageSharing == null ||
                groupChatServices.getCode == null) {
              return waiting();
            }

            if (groupChatServices.getIsDeleted == true) {
              return groupDeletedalert(
                  message:
                      "The group was removed by its owner or texrid removed that for some reason.");
            }

            if (groupChatServices.getJoined == false) {
              return Scaffold(
                appBar: AppBar(
                  iconTheme: IconThemeData(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                  automaticallyImplyLeading: kIsWeb ? false : true,
                  backgroundColor:
                      Provider.of<ThemeServices>(context, listen: false)
                          .appBarColor,
                  centerTitle: true,
                  title: Text(
                    'Group PIN',
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontSize: 25.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 400.0,
                          child: Provider.of<TextFields>(context, listen: false)
                              .numOnlyInputField(
                            context: context,
                            controller: textFieldController.groupCodeController,
                            label: "Enter group PIN",
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Container(
                          child: Provider.of<Buttons>(context, listen: false)
                              .button2(
                            context: context,
                            onTap: () {
                              if (textFieldController.groupCodeController.text
                                      .trim() ==
                                  groupChatServices.getCode.toString().trim()) {
                                groupChatServices.joinGroup(
                                    context: context, id: widget.id);
                                textFieldController.groupCodeController.clear();
                              } else {
                                Provider.of<BasicCommonWidgets>(context,
                                        listen: false)
                                    .errorAlert(
                                        context: context, error: "Wrong code!");
                              }
                            },
                            text: 'Join',
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }

            return Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              appBar: AppBar(
                iconTheme: IconThemeData(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
                automaticallyImplyLeading: kIsWeb ? false : true,
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .appBarColor,
                centerTitle: desktop == true ? true : false,
                leading: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Center(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .profilePicWidget(
                      context: context,
                      url: groupChatServices.getGroupDisplayPicture,
                      radius: 20.0,
                      toProfile: () {},
                      showButton: false,
                      authenticated: false,
                      verified: false,
                    ),
                  ),
                ),
                title: Text(
                  groupChatServices.getGroupName!,
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 20.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      Provider.of<ChatWidgets>(context, listen: false)
                          .groupInfo(context: context);
                    },
                    icon: Icon(
                      Icons.info_outline,
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                    ),
                  ),
                  Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid ==
                          Provider.of<GroupChatServices>(context, listen: false)
                              .getCreatorUid
                      ? IconButton(
                          onPressed: () {
                            chatWidgets.editGroupWidget(
                                context: context, id: widget.id);
                          },
                          icon: Icon(
                            Icons.edit,
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                        )
                      : Container(),
                  IconButton(
                    onPressed: () {
                      chatWidgets.groupChatMore(
                          context: context, id: widget.id);
                    },
                    icon: Icon(
                      Icons.more_vert,
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                    ),
                  ),
                ],
              ),
              body: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: ListView(
                          reverse: true,
                          children: snapshot.data!.docs
                              .map((DocumentSnapshot document) {
                            Map<String, dynamic> data =
                                document.data()! as Map<String, dynamic>;

                            return Column(
                              crossAxisAlignment:
                                  authServices.getFinalUid != data['sender_uid']
                                      ? CrossAxisAlignment.start
                                      : CrossAxisAlignment.end,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(4.0),
                                  child: authServices.getFinalUid !=
                                          data['sender_uid']
                                      ? messageWidgets.othersMessageWidget(
                                          repliedMessage:
                                              data['replied_message'],
                                          repliedMediaType:
                                              data['replied_media_type'],
                                          repliedMediaUrl:
                                              data['replied_media_url'],
                                          mediaType: data['media_type'],
                                          context: context,
                                          isDeleted: data['isDeleted'],
                                          isRepliedMessageDeleted:
                                              data['isRepliedMessageDeleted'],
                                          repliedToUid: data['replied_to_uid'],
                                          mediaUrl: data['media_url'],
                                          message: data['message'],
                                          senderUid: data['sender_uid'],
                                          repliedMessageId:
                                              data['replied_message_id'],
                                          reply: () {
                                            if (authServices.getFinalUid !=
                                                null) {
                                              var listM =
                                                  data['mentioned_users_map']
                                                      .values
                                                      .toList();
                                              groupChatServices
                                                  .getReplyingMessageDetail(
                                                rMessageMentions: listM,
                                                gtReplyingOnMessage:
                                                    data['message'],
                                                gtReplyingOnMessageId:
                                                    data['message_id'],
                                                gtReplyingToUid:
                                                    data['sender_uid'],
                                                gtGepliedDownloadUrls:
                                                    data['media_url'],
                                                gtMediaType: data['media_type'],
                                              );
                                              Navigator.pop(context);
                                            }
                                          },
                                          repliedMessageReply: () {
                                            if (authServices.getFinalUid !=
                                                null) {
                                              var listM = data[
                                                      'replied_message_mentioned_users_map']
                                                  .values
                                                  .toList();
                                              groupChatServices
                                                  .getReplyingMessageDetail(
                                                rMessageMentions: listM,
                                                gtReplyingOnMessage:
                                                    data['replied_message'],
                                                gtReplyingOnMessageId:
                                                    data['replied_message_id'],
                                                gtReplyingToUid:
                                                    data['replied_to_uid'],
                                                gtGepliedDownloadUrls:
                                                    data['replied_media_url'],
                                                gtMediaType:
                                                    data['replied_media_type'],
                                              );
                                              Navigator.pop(context);
                                            }
                                          },
                                        )
                                      : messageWidgets.myMessageWidget(
                                          repliedMessage:
                                              data['replied_message'],
                                          repliedMediaType:
                                              data['replied_media_type'],
                                          repliedMediaUrl:
                                              data['replied_media_url'],
                                          mediaType: data['media_type'],
                                          context: context,
                                          isDeleted: data['isDeleted'],
                                          isRepliedMessageDeleted:
                                              data['isRepliedMessageDeleted'],
                                          repliedToUid: data['replied_to_uid'],
                                          mediaUrl: data['media_url'],
                                          message: data['message'],
                                          senderUid: data['sender_uid'],
                                          repliedMessageId:
                                              data['replied_message_id'],
                                          delete: () {
                                            groupChatServices.deleteMessage(
                                              postId: widget.id,
                                              messageId: data['message_id'],
                                              context: context,
                                            );
                                            Navigator.pop(context);
                                          },
                                          reply: () {
                                            if (authServices.getFinalUid !=
                                                null) {
                                              var listM =
                                                  data['mentioned_users_map']
                                                      .values
                                                      .toList();
                                              groupChatServices
                                                  .getReplyingMessageDetail(
                                                rMessageMentions: listM,
                                                gtReplyingOnMessage:
                                                    data['message'],
                                                gtReplyingOnMessageId:
                                                    data['message_id'],
                                                gtReplyingToUid:
                                                    data['sender_uid'],
                                                gtGepliedDownloadUrls:
                                                    data['media_url'],
                                                gtMediaType: data['media_type'],
                                              );
                                              Navigator.pop(context);
                                            }
                                          },
                                          repliedMessageReply: () {
                                            if (authServices.getFinalUid !=
                                                null) {
                                              var listM = data[
                                                      'replied_message_mentioned_users_map']
                                                  .values
                                                  .toList();
                                              groupChatServices
                                                  .getReplyingMessageDetail(
                                                rMessageMentions: listM,
                                                gtReplyingOnMessage:
                                                    data['replied_message'],
                                                gtReplyingOnMessageId:
                                                    data['replied_message_id'],
                                                gtReplyingToUid:
                                                    data['replied_to_uid'],
                                                gtGepliedDownloadUrls:
                                                    data['replied_media_url'],
                                                gtMediaType:
                                                    data['replied_media_type'],
                                              );
                                              Navigator.pop(context);
                                            }
                                          },
                                        ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Consumer2<MediaUpload, SpecialTextFields>(
                          builder: (context, mediaUpload, specialTextFields, _) {
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: groupChatServices.getMessageSharing == false &&
                                  authServices.getFinalUid !=
                                      groupChatServices.creatorUid
                              ? chatWidgets.bottomOptions(
                                  context: context,
                                  optionName: "Admin disabled message shaing.",
                                  onTap: () {})
                              : mediaUpload.getMediaPicked == true
                                  ? Container(
                                      child: chatWidgets.chatMediaPreview(
                                          id: widget.id,
                                          sendMedia: () {
                                            if (kIsWeb) {
                                              mediaUpload.sendGroupMediaWeb(
                                                context: context,
                                                id: widget.id,
                                              );
                                            } else {
                                              mediaUpload.sendGroupMedia(
                                                context: context,
                                                id: widget.id,
                                              );
                                            }
                                          }),
                                    )
                                  : Column(
                                      children: [
                                        groupChatServices.getReplying == false
                                            ? Container()
                                            : chatWidgets.replyWidget(
                                                context: context,
                                                cancelReply: () {
                                                  groupChatServices
                                                      .cancelReplying();
                                                },
                                                message: groupChatServices
                                                    .getReplyingOnMessage,
                                                mediaUrl: groupChatServices
                                                    .getRepliedDownloadUrls,
                                                mediaType: groupChatServices
                                                    .getRepliedMediaType,
                                              ),

                                        ///replying

                                        specialTextFields.getShowMentionSuggestions ==
                                                true
                                            ? chatWidgets
                                                .profileSuggestionWidget(
                                                context: context,
                                                controller: textFieldController
                                                    .postChatController,
                                              )
                                            : Container(),

                                        ///mention suggestions

                                        Container(
                                          child: chatWidgets.bottomWritingSpace(
                                            context: context,
                                            controller: textFieldController
                                                .postChatController,
                                            hintText: "Message",
                                            sendMessage: () {
                                              if (authServices.getFinalUid ==
                                                      null ||
                                                  groupChatServices
                                                          .getMessageSharing ==
                                                      false) {
                                                Provider.of<BasicCommonWidgets>(
                                                        context,
                                                        listen: false)
                                                    .errorAlert(
                                                        context: context,
                                                        error:
                                                            "Can't send the message.");
                                              } else {
                                                groupChatServices.send(
                                                  context: context,
                                                  postId: widget.id,
                                                  chatFieldController:
                                                      textFieldController
                                                          .postChatController,
                                                );
                                              }
                                              groupChatServices
                                                  .checkOnEachMessage(
                                                      context: context,
                                                      id: widget.id);
                                            },
                                            onKey: (FocusNode node,
                                                RawKeyEvent evt) {
                                              if (!evt.isShiftPressed &&
                                                  evt.logicalKey.keyLabel ==
                                                      'Enter') {
                                                if (evt is RawKeyDownEvent) {
                                                  if (authServices
                                                              .getFinalUid ==
                                                          null ||
                                                      groupChatServices
                                                              .getMessageSharing ==
                                                          false) {
                                                    Provider.of<BasicCommonWidgets>(
                                                            context,
                                                            listen: false)
                                                        .errorAlert(
                                                            context: context,
                                                            error:
                                                                "Can't send the message.");
                                                  } else {
                                                    groupChatServices.send(
                                                      context: context,
                                                      postId: widget.id,
                                                      chatFieldController:
                                                          textFieldController
                                                              .postChatController,
                                                    );
                                                  }
                                                  groupChatServices
                                                      .checkOnEachMessage(
                                                          context: context,
                                                          id: widget.id);
                                                }
                                                return KeyEventResult.handled;
                                              } else {
                                                return KeyEventResult.ignored;
                                              }
                                            },
                                          ),
                                        ),
                                      ],
                                    ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            );
          });
        }));
  }

}
