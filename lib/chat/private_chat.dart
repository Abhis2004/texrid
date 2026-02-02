import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:texrid/chat/media_upload.dart';
import 'package:texrid/chat/private_chat_services.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../text_field/special_text_fields.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import 'chat_widgets.dart';
import 'message_widgets.dart';

class PrivateChat extends StatefulWidget {
  final String id;
  const PrivateChat({
    Key? key,
    required this.id,
  }) : super(key: key);

  @override
  _PrivateChatState createState() => _PrivateChatState();
}

class _PrivateChatState extends State<PrivateChat> {
  final textFieldController = TextFieldEditorConstant();
  @override
  void initState() {
    Provider.of<MediaUpload>(context, listen: false).clearMedia();
    Provider.of<PrivateChatServices>(context, listen: false)
        .removeSubstring(context: context, id: widget.id);
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBBlist(context: context);
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBUList(context: context);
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
    return body();
  }

  desktopBody() {
    return body();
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

  body() {
    return StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .collection("conversations")
            .doc(widget.id)
            .collection('chat')
            .orderBy('sending_time', descending: true)
            .snapshots(),
        builder: ((context, snapshot) {
          return Consumer4<PrivateChatServices, AuthServices, MessageWidgets,
                  ChatWidgets>(
              builder: (context, privateChatServices, authServices,
                  messageWidgets, chatWidgets, _) {
            if (snapshot.connectionState == ConnectionState.waiting ||
                privateChatServices.getMuted == null ||
                privateChatServices.getOUserMuted == null ||
                privateChatServices.getUsername == null ||
                privateChatServices.getToken == null ||
                privateChatServices.getDisplayPicture == null) {
              return waiting();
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
                centerTitle: false,
                leading: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Center(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .profilePicWidget(
                      context: context,
                      url: privateChatServices.displayPicture,
                      radius: 20.0,
                      toProfile: () {
                        context.pushNamed(RouteConstants.profile, params: {
                          'username':
                              privateChatServices.getUsername.toString().trim(),
                        });
                      },
                      showButton: true,
                      authenticated: false,
                      verified: false,
                    ),
                  ),
                ),
                title: Text(
                  privateChatServices.getUsername!.toString(),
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
                      chatWidgets.privateChatMore(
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
                                              privateChatServices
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
                                              privateChatServices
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
                                            privateChatServices.deleteMessage(
                                              id: widget.id,
                                              docId: data['message_id'],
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
                                              privateChatServices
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
                                              privateChatServices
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
                      Consumer3<MediaUpload, SpecialTextFields,
                              ReportBlockAndSuggestionsServices>(
                          builder: (context, mediaUpload, specialTextFields,
                              reportBlockAndSuggestionsServices, _) {
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: mediaUpload.getMediaPicked == true
                              ? Container(
                                  child: chatWidgets.chatMediaPreview(
                                      id: widget.id,
                                      sendMedia: () {
                                        if (kIsWeb) {
                                          mediaUpload.sendPrivateChatMediaWeb(
                                            context: context,
                                            id: widget.id,
                                          );
                                        } else {
                                          mediaUpload.sendPrivateChatMedia(
                                            context: context,
                                            id: widget.id,
                                          );
                                        }
                                      }),
                                )
                              : Column(
                                  children: [
                                    privateChatServices.getReplying == false
                                        ? Container()
                                        : chatWidgets.replyWidget(
                                            context: context,
                                            cancelReply: () {
                                              privateChatServices
                                                  .cancelReplying();
                                            },
                                            message: privateChatServices
                                                .getReplyingOnMessage,
                                            mediaUrl: privateChatServices
                                                .getRepliedDownloadUrls,
                                            mediaType: privateChatServices
                                                .getRepliedMediaType,
                                          ),

                                    ///replying

                                    specialTextFields.getShowMentionSuggestions == true
                                        ? chatWidgets.profileSuggestionWidget(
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
                                          if (reportBlockAndSuggestionsServices
                                                  .getBlockedByUserList
                                                  .contains(privateChatServices
                                                      .getOUid) ||
                                              reportBlockAndSuggestionsServices
                                                  .getBlockedUserList
                                                  .contains(privateChatServices
                                                      .getOUid) ||
                                              authServices.getFinalUid ==
                                                  null) {
                                            Provider.of<BasicCommonWidgets>(
                                                    context,
                                                    listen: false)
                                                .errorAlert(
                                                    context: context,
                                                    error:
                                                        "Can't send the message.");
                                          } else {
                                            privateChatServices.send(
                                              context: context,
                                              postId: widget.id,
                                              chatFieldController:
                                                  textFieldController
                                                      .postChatController,
                                            );
                                          }
                                          privateChatServices
                                              .checkOnEachMessage(
                                                  context: context);
                                        },
                                        onKey:
                                            (FocusNode node, RawKeyEvent evt) {
                                          if (!evt.isShiftPressed &&
                                              evt.logicalKey.keyLabel ==
                                                  'Enter') {
                                            if (evt is RawKeyDownEvent) {
                                              if (reportBlockAndSuggestionsServices
                                                      .getBlockedByUserList
                                                      .contains(
                                                          privateChatServices
                                                              .getOUid) ||
                                                  reportBlockAndSuggestionsServices
                                                      .getBlockedUserList
                                                      .contains(
                                                          privateChatServices
                                                              .getOUid) ||
                                                  authServices.getFinalUid ==
                                                      null) {
                                                Provider.of<BasicCommonWidgets>(
                                                        context,
                                                        listen: false)
                                                    .errorAlert(
                                                        context: context,
                                                        error:
                                                            "Can't send the message.");
                                              } else {
                                                privateChatServices.send(
                                                  context: context,
                                                  postId: widget.id,
                                                  chatFieldController:
                                                      textFieldController
                                                          .postChatController,
                                                );
                                              }
                                              privateChatServices
                                                  .checkOnEachMessage(
                                                      context: context);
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
