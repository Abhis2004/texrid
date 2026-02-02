import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/chat/message_widgets.dart';
import 'package:texrid/chat/post_chat_services.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';
import '../report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import '../services/responsive_layout.dart';
import '../text_field/special_text_fields.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';
import 'chat_widgets.dart';
import 'media_upload.dart';

class PostChat extends StatefulWidget {
  final String id;
  const PostChat({
    Key? key,
    required this.id,
  }) : super(key: key);

  @override
  _PostChatState createState() => _PostChatState();
}

class _PostChatState extends State<PostChat> {
  final textFieldConstant = TextFieldEditorConstant();
  // String previousMessageSenderUid = "";
  @override
  void initState() {
    Provider.of<MediaUpload>(context, listen: false).clearMedia();
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBBlist(context: context);
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBUList(context: context);
    Provider.of<PostChatServices>(context, listen: false)
        .getOidPc(context: context, postId: widget.id);
    // Provider.of<PostChatServices>(context, listen: false)
    //     .fetchData(id: widget.id);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
        mobileBody: mobileBody(), desktopBody: desktopBody());
  }

  mobileBody() {
    return body();
  }

  body() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('all_posts')
          .doc(widget.id)
          .collection('chat')
          .orderBy('sending_time', descending: true)
          .snapshots(),
      builder: ((context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return waiting();
        }

        return Consumer5<PostChatServices, ReportBlockAndSuggestionsServices,
                AuthServices, MessageWidgets, ChatWidgets>(
            builder: (context,
                postChatServices,
                reportBlockAndSuggestionsServices,
                authServices,
                messageWidgets,
                chatWidgets,
                _) {
          if (snapshot.connectionState == ConnectionState.waiting ||
              postChatServices.getOwnerId == null ||
              postChatServices.getPrivateChat == null ||
              postChatServices.getPostExist == null ||
              postChatServices.getJoined == null ||
              postChatServices.getMessageSharing == null ||
              postChatServices.getJoinRequestSent == null) {
            return waiting();
          }

          if (postChatServices.getPostExist == false) {
            return alert(
                message:
                    "The post was removed by its owner or texrid removed that for some reason.");
          }

          if (reportBlockAndSuggestionsServices.getBlockedByUserList
                  .contains(postChatServices.getOwnerId) ||
              reportBlockAndSuggestionsServices.getBlockedUserList
                  .contains(postChatServices.getOwnerId)) {
            return alert(message: "Can't access this page.");
          }

          if (postChatServices.getJoined == false &&
              postChatServices.getPrivateChat == true &&
              postChatServices.getOwnerId != authServices.getFinalUid) {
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
                  'teXrid messenger',
                  style: GoogleFonts.merriweather(
                    fontSize: 25.0,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                ),
              ),
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              body: Center(
                child: Column(
                  children: [
                    const SizedBox(
                      height: 20.0,
                    ),
                    SizedBox(
                      height: 150.0,
                      width: 200.0,
                      child: Lottie.asset(
                        'animations/alert.json',
                      ),
                    ),
                    Container(
                      width: 450.0,
                      padding: const EdgeInsets.all(8.0),
                      child: Center(
                        child: Text(
                          "This is a private chat.",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                            fontSize: 16.0,
                          ),
                        ),
                      ),
                    ),
                    authServices.getFinalUid == null
                        ? Container(
                            child: Provider.of<Buttons>(context, listen: false)
                                .button2(
                                    context: context,
                                    onTap: () {
                                      context.pushNamed(RouteConstants.login);
                                    },
                                    text: "Sign in"),
                          )
                        : Container(
                            child: Provider.of<Buttons>(context, listen: false)
                                .button2(
                              context: context,
                              onTap: () {
                                if (postChatServices.getJoinRequestSent ==
                                    true) {
                                  postChatServices.unsendJoinRequest(
                                      context: context, postId: widget.id);
                                } else if (postChatServices
                                        .getJoinRequestSent ==
                                    false) {
                                  postChatServices.sendJoinRequest(
                                      context: context, postId: widget.id);
                                }
                              },
                              text: postChatServices.getJoinRequestSent == true
                                  ? "Unsend join request"
                                  : "Send join request",
                            ),
                          ),
                  ],
                ),
              ),
            );
          }

          return Scaffold(
            backgroundColor: Provider.of<ThemeServices>(context, listen: false)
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
              centerTitle: true,
              title: Text(
                'teXrid messenger',
                style: GoogleFonts.merriweather(
                  fontSize: 25.0,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    chatWidgets.postChatMore(
                        context: context, postId: widget.id);
                    // if (postChatServices.getJoined == true) {
                    //   context.pushNamed(RouteConstants.postInfo, params: {
                    //     'id': widget.id,
                    //   });
                    // }
                  },
                  icon: Icon(
                    Icons.more_vert,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                )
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
                          // bool showProfilePic =
                          //     data['sender_uid'] != previousMessageSenderUid
                          //         ? true
                          //         : false;
                          // previousMessageSenderUid = data['sender_uid'];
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
                                        repliedMessage: data['replied_message'],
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
                                          print("replying");
                                          if (authServices.getFinalUid !=
                                              null) {
                                            var listM =
                                                data['mentioned_users_map']
                                                    .values
                                                    .toList();
                                            postChatServices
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
                                            postChatServices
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
                                        repliedMessage: data['replied_message'],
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
                                          postChatServices.deleteMessage(
                                            postId: widget.id,
                                            messageId: data['message_id'],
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
                                            postChatServices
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
                                            postChatServices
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
                                // messageWidgets.mCall(
                                //   delete: () {
                                //     postChatServices.deleteMessage(
                                //       postId: widget.id,
                                //       messageId: data['message_id'],
                                //     );
                                //     Navigator.pop(context);
                                //   },
                                //   reply: () {
                                //     print("replying");
                                //     if (authServices.getFinalUid != null) {
                                //       var listM = data['mentioned_users_map']
                                //           .values
                                //           .toList();
                                //       postChatServices.getReplyingMessageDetail(
                                //         rMessageMentions: listM,
                                //         gtReplyingOnMessageType:
                                //             data['message_type'],
                                //         gtReplyingOnMessage: data['message'],
                                //         gtReplyingOnMessageId:
                                //             data['message_id'],
                                //         gtReplyingToUid: data['sender_uid'],
                                //         gtGepliedDownloadUrls:
                                //             data['media_url'],
                                //       );
                                //       Navigator.pop(context);
                                //     }
                                //   },
                                //   repliedMessageReply: () {
                                //     print("replying");
                                //     if (authServices.getFinalUid != null) {
                                //       var listM = data[
                                //               'replied_message_mentioned_users_map']
                                //           .values
                                //           .toList();
                                //       postChatServices.getReplyingMessageDetail(
                                //         rMessageMentions: listM,
                                //         gtReplyingOnMessageType:
                                //             data['replied_message_type'],
                                //         gtReplyingOnMessage:
                                //             data['replied_message'],
                                //         gtReplyingOnMessageId:
                                //             data['replied_message_id'],
                                //         gtReplyingToUid: data['replied_to_uid'],
                                //         gtGepliedDownloadUrls:
                                //             data['replied_media_url'],
                                //       );
                                //       Navigator.pop(context);
                                //     }
                                //   },
                                //   context: context,
                                //   senderUid: data['sender_uid'],
                                //   repliedMessageId: data['replied_message_id'],
                                //   messageType: data['message_type'],
                                //   message: data['message'],
                                //   repliedMessageType:
                                //       data['replied_message_type'],
                                //   isDeleted: data['isDeleted'],
                                //   isRepliedMessageDeleted:
                                //       data['isRepliedMessageDeleted'],
                                //   repliedToUid: data['replied_to_uid'],
                                //   rMessage: data['replied_message'],
                                // ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 10.0),

                    ///bottom writing space
                    Consumer2<MediaUpload, SpecialTextFields>(
                        builder: (context, mediaUpload, specialTextFields, _) {
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: authServices.getFinalUid == null
                            ? chatWidgets.bottomOptions(
                                context: context,
                                optionName: "Sign In",
                                onTap: () {
                                  context.pushNamed(RouteConstants.login);
                                })
                            : postChatServices.getJoined == false
                                ? chatWidgets.bottomOptions(
                                    context: context,
                                    optionName: "Join post chat",
                                    onTap: () {
                                      postChatServices.joinPostChat(
                                          context: context, postId: widget.id);
                                    })
                                : postChatServices.getMessageSharing == false &&
                                        authServices.getFinalUid !=
                                            postChatServices.getOwnerId
                                    ? chatWidgets.bottomOptions(
                                        context: context,
                                        optionName:
                                            "Admin disabled message shaing.",
                                        onTap: () {})
                                    : mediaUpload.getMediaPicked == true
                                        ? Container(
                                            child: chatWidgets.chatMediaPreview(
                                                id: widget.id,
                                                sendMedia: () {
                                                  if (kIsWeb) {
                                                    mediaUpload
                                                        .sendPostMediaWeb(
                                                      context: context,
                                                      postId: widget.id,
                                                    );
                                                  } else {
                                                    mediaUpload.sendPostMedia(
                                                      context: context,
                                                      postId: widget.id,
                                                    );
                                                  }
                                                }),
                                          )
                                        : Column(
                                            children: [
                                              postChatServices.getReplying ==
                                                      false
                                                  ? Container()
                                                  : chatWidgets.replyWidget(
                                                      context: context,
                                                      cancelReply: () {
                                                        postChatServices
                                                            .cancelReplying();
                                                      },
                                                      message: postChatServices
                                                          .getReplyingOnMessage,
                                                      mediaUrl: postChatServices
                                                          .getRepliedDownloadUrls,
                                                      mediaType: postChatServices
                                                          .getRepliedMediaType,
                                                    ),

                                              ///replying

                                              specialTextFields
                                                          .getShowMentionSuggestions ==
                                                      true
                                                  ? chatWidgets
                                                      .profileSuggestionWidget(
                                                      context: context,
                                                      controller:
                                                          textFieldConstant
                                                              .postChatController,
                                                    )
                                                  : Container(),

                                              ///mention suggestions

                                              Container(
                                                child: chatWidgets
                                                    .bottomWritingSpace(
                                                  context: context,
                                                  controller: textFieldConstant
                                                      .postChatController,
                                                  hintText:
                                                      "Write your thought...",
                                                  sendMessage: () {
                                                    if (reportBlockAndSuggestionsServices
                                                            .getBlockedByUserList
                                                            .contains(
                                                                postChatServices
                                                                    .getOwnerId) ||
                                                        reportBlockAndSuggestionsServices
                                                            .getBlockedUserList
                                                            .contains(
                                                                postChatServices
                                                                    .getOwnerId) ||
                                                        authServices
                                                                .getFinalUid ==
                                                            null ||
                                                        postChatServices
                                                                .getMessageSharing ==
                                                            false ||
                                                        postChatServices
                                                                .getJoined ==
                                                            false) {
                                                      Provider.of<BasicCommonWidgets>(
                                                              context,
                                                              listen: false)
                                                          .errorAlert(
                                                              context: context,
                                                              error:
                                                                  "Can't send the message.");
                                                    } else {
                                                      postChatServices.send(
                                                        context: context,
                                                        postId: widget.id,
                                                        chatFieldController:
                                                            textFieldConstant
                                                                .postChatController,
                                                      );
                                                    }
                                                    postChatServices
                                                        .checkOnEachMessage(
                                                            context: context,
                                                            postId: widget.id);
                                                  },
                                                  onKey: (FocusNode node,
                                                      RawKeyEvent evt) {
                                                    if (!evt.isShiftPressed &&
                                                        evt.logicalKey
                                                                .keyLabel ==
                                                            'Enter') {
                                                      if (evt
                                                          is RawKeyDownEvent) {
                                                        if (reportBlockAndSuggestionsServices.getBlockedByUserList.contains(postChatServices.getOwnerId) ||
                                                            reportBlockAndSuggestionsServices
                                                                .getBlockedUserList
                                                                .contains(
                                                                    postChatServices
                                                                        .getOwnerId) ||
                                                            authServices
                                                                    .getFinalUid ==
                                                                null ||
                                                            postChatServices
                                                                    .getMessageSharing ==
                                                                false ||
                                                            postChatServices
                                                                    .getJoined ==
                                                                false) {
                                                          Provider.of<BasicCommonWidgets>(
                                                                  context,
                                                                  listen: false)
                                                              .errorAlert(
                                                                  context:
                                                                      context,
                                                                  error:
                                                                      "Can't send the message.");
                                                        } else {
                                                          postChatServices.send(
                                                            context: context,
                                                            postId: widget.id,
                                                            chatFieldController:
                                                                textFieldConstant
                                                                    .postChatController,
                                                          );
                                                        }
                                                        postChatServices
                                                            .checkOnEachMessage(
                                                                context:
                                                                    context,
                                                                postId:
                                                                    widget.id);
                                                      }
                                                      return KeyEventResult
                                                          .handled;
                                                    } else {
                                                      return KeyEventResult
                                                          .ignored;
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
      }),
    );
  }

  alert({required String message}) {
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
      body: Provider.of<BasicCommonWidgets>(context, listen: false)
          .alertScreen(context: context, text: message),
    );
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

  desktopBody() {
    return body();
  }
}
