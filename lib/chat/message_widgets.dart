import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hash_at_links_detector/hash_at_links_detector.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/offensive_words_filter/bad_words.dart' as bWord;
import 'package:texrid/widgets/buttons.dart';
import 'package:texrid/widgets/image_viewer.dart';
import '../routes/route_constants.dart';
import '../theme/theme_services.dart';
import '../video_player/video_player.dart';

class MessageWidgets with ChangeNotifier {
  final filter = bWord.Filter();

  more({
    required BuildContext context,
    required message,
    required String senderUid,
    required reply,
    required bool isReplyMessage,
    required delete,
  }) {
    return Provider.of<AuthServices>(context, listen: false).getFinalUid == null
        ? Container()
        : IconButton(
            onPressed: () {
              Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
                context: context,
                children: [
                  Container(
                    child: Provider.of<Buttons>(context, listen: false)
                        .animationButton(
                      path: "animations/reply.json",
                      name: "Reply",
                      onTap: reply,
                      context: context,
                    ),
                  ),
                  message != null
                      ? Container(
                          child: Provider.of<Buttons>(context, listen: false)
                              .animationButton(
                            path: "animations/copy.json",
                            name: "Copy",
                            onTap: () async {
                              await Clipboard.setData(
                                ClipboardData(
                                  text: message,
                                ),
                              );
                              Navigator.pop(context);
                            },
                            context: context,
                          ),
                        )
                      : Container(),
                  senderUid !=
                          Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid
                      ? Container()
                      : isReplyMessage == true
                          ? Container()
                          : Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .animationButton(
                                path: "animations/delete.json",
                                name: "Delete",
                                onTap: delete,
                                context: context,
                              ),
                            ),
                ],
              );
            },
            icon: Icon(
              Icons.more_horiz,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          );
  }

  profilePic({
    required BuildContext context,
    required String uid,
  }) {
    return FutureBuilder(
      future: FirebaseFirestore.instance.collection("users").doc(uid).get(),
      builder: ((context, snapshot) {
        // if (showProfilePic == false) {
        //   return uid !=
        //           Provider.of<AuthServices>(context, listen: false).getFinalUid
        //       ? const CircleAvatar(
        //           radius: 20.0,
        //           backgroundColor: Colors.transparent,
        //           foregroundColor: Colors.transparent,
        //         )
        //       : Container();
        // }

        if (snapshot.connectionState == ConnectionState.done) {
          final username = snapshot.data!['username'];
          //final name = snapshot.data!['name'];
          final profilePic = snapshot.data!['profilePic'];
          final authenticated = snapshot.data!['authenticated'];
          final verified = snapshot.data!['verified'];
          return MouseRegion(
            cursor: SystemMouseCursors.click,
            child: Provider.of<BasicCommonWidgets>(context, listen: false)
                .profilePicWidget(
              context: context,
              url: profilePic,
              radius: 20.0,
              toProfile: () {
                context.pushNamed(RouteConstants.profile, params: {
                  'username': username.toString().trim(),
                });
              },
              showButton: true,
              authenticated: authenticated,
              verified: verified,
            ),
          );
        }

        return CircleAvatar(
          radius: 20.0,
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .backgroundColor,
          child: Icon(
            Icons.person,
            size: 30.0,
            color: Provider.of<ThemeServices>(context, listen: false)
                .indicatorColor,
          ),
        );
      }),
    );
  }

  mediaHandler({
    required BuildContext context,
    required mediaType,
    required mediaUrl,
    required borderColor,
  }) {
    return mediaType == 'image'
        ? Container(
            constraints: const BoxConstraints(maxHeight: 400.0),
            child: imageWidget(
              context: context,
              borderColor: borderColor,
              size: 0.6,
              url: mediaUrl[0],
            ),
          )
        : mediaType == 'video'
            ? Container(
                constraints: const BoxConstraints(maxHeight: 400.0),
                child: videoWidget(
                  context: context,
                  borderColor: borderColor,
                  size: 0.6,
                  url: mediaUrl[0],
                ),
              )
            : mediaType == 'document'
                ? SizedBox(
                    height: 70.0,
                    child: documentWidget(
                      context: context,
                      borderColor: borderColor,
                      size: 0.6,
                      url: mediaUrl[0],
                    ),
                  )
                : Container();
  }

  myMessageWidget({
    required BuildContext context,
    required bool isDeleted,
    required isRepliedMessageDeleted,
    required repliedToUid,
    required mediaUrl,
    required message,
    required senderUid,
    required repliedMessageId,
    required reply,
    required delete,
    required mediaType,
    required repliedMediaUrl,
    required repliedMediaType,
    required repliedMessage,
    required repliedMessageReply,
  }) {
    return isDeleted == true
        ? Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0),
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
                  border: Border.all(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .indicatorColor,
                      width: 2.0),
                ),
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Message deleted',
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 13.0,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                ),
              ),
            ],
          )
        : Column(
            children: [
              repliedMessageId == null
                  ? Container()
                  : isRepliedMessageDeleted == true
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Container(
                              constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.5),
                              decoration: BoxDecoration(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .backgroundColor,
                                borderRadius: BorderRadius.circular(12.0),
                                border:
                                    Border.all(color: Colors.teal, width: 2.0),
                              ),
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                'Message deleted',
                                style: GoogleFonts.sourceCodePro(
                                  fontSize: 13.0,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                              ),
                            ),
                            const SizedBox(width: 5.0),
                            Container(
                              child: profilePic(
                                context: context,
                                uid: repliedToUid,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            repliedMediaUrl == null
                                ? Container()
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      more(
                                        context: context,
                                        message: repliedMessage,
                                        senderUid: repliedToUid,
                                        reply: repliedMessageReply,
                                        isReplyMessage: true,
                                        delete: () {},
                                      ),
                                      const SizedBox(width: 5.0),
                                      mediaHandler(
                                        context: context,
                                        mediaType: repliedMediaType,
                                        mediaUrl: repliedMediaUrl,
                                        borderColor: Colors.teal,
                                      ),
                                      const SizedBox(width: 5.0),
                                      profilePic(
                                          context: context, uid: repliedToUid),
                                    ],
                                  ),
                            repliedMessage == null
                                ? Container()
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      more(
                                        context: context,
                                        message: repliedMessage,
                                        senderUid: repliedToUid,
                                        reply: repliedMessageReply,
                                        isReplyMessage: true,
                                        delete: () {},
                                      ),
                                      const SizedBox(width: 5.0),
                                      textWidget(
                                        context: context,
                                        borderColor: Colors.teal,
                                        size: 0.6,
                                        message: repliedMessage,
                                      ),
                                      const SizedBox(width: 5.0),
                                      profilePic(
                                          context: context, uid: repliedToUid),
                                    ],
                                  ),
                          ],
                        ),
              mediaUrl == null
                  ? Container()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        more(
                          context: context,
                          message: message,
                          senderUid: senderUid,
                          reply: reply,
                          isReplyMessage: false,
                          delete: delete,
                        ),
                        const SizedBox(width: 5.0),
                        mediaHandler(
                          context: context,
                          mediaType: mediaType,
                          mediaUrl: mediaUrl,
                          borderColor:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .indicatorColor,
                        ),
                      ],
                    ),
              //   const SizedBox(height: 5.0),
              message == null
                  ? Container()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        more(
                          context: context,
                          message: message,
                          senderUid: senderUid,
                          reply: reply,
                          isReplyMessage: false,
                          delete: delete,
                        ),
                        const SizedBox(width: 5.0),
                        textWidget(
                          context: context,
                          borderColor:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .indicatorColor,
                          size: 0.6,
                          message: message,
                        ),
                      ],
                    ),
            ],
          );
  }

  othersMessageWidget({
    required BuildContext context,
    required bool isDeleted,
    required isRepliedMessageDeleted,
    required repliedToUid,
    required mediaUrl,
    required message,
    required senderUid,
    required repliedMessageId,
    required reply,
    required mediaType,
    required repliedMediaUrl,
    required repliedMediaType,
    required repliedMessage,
    required repliedMessageReply,
  }) {
    return isDeleted == true
        ? Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              profilePic(context: context, uid: senderUid),
              const SizedBox(width: 5.0),
              Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.6,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.0),
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
                  border: Border.all(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      width: 2.0),
                ),
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  'Message deleted',
                  style: GoogleFonts.sourceCodePro(
                    fontSize: 13.0,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                ),
              ),
            ],
          )
        : Column(
            children: [
              repliedMessageId == null
                  ? Container()
                  : isRepliedMessageDeleted == true
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            profilePic(
                              context: context,
                              uid: repliedToUid,
                            ),
                            const SizedBox(width: 5.0),
                            Container(
                              constraints: BoxConstraints(
                                  maxWidth:
                                      MediaQuery.of(context).size.width * 0.5),
                              decoration: BoxDecoration(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .backgroundColor,
                                borderRadius: BorderRadius.circular(12.0),
                                border:
                                    Border.all(color: Colors.teal, width: 2.0),
                              ),
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                'Message deleted',
                                style: GoogleFonts.sourceCodePro(
                                  fontSize: 13.0,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            repliedMediaUrl == null
                                ? Container()
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      profilePic(
                                          context: context, uid: repliedToUid),
                                      const SizedBox(width: 5.0),
                                      mediaHandler(
                                        context: context,
                                        mediaType: repliedMediaType,
                                        mediaUrl: repliedMediaUrl,
                                        borderColor: Colors.teal,
                                      ),
                                      const SizedBox(width: 5.0),
                                      more(
                                        context: context,
                                        message: repliedMessage,
                                        senderUid: repliedToUid,
                                        reply: repliedMessageReply,
                                        isReplyMessage: true,
                                        delete: () {},
                                      ),
                                    ],
                                  ),
                            repliedMessage == null
                                ? Container()
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      profilePic(
                                          context: context, uid: repliedToUid),
                                      const SizedBox(width: 5.0),
                                      textWidget(
                                        context: context,
                                        borderColor: Colors.teal,
                                        size: 0.6,
                                        message: repliedMessage,
                                      ),
                                      const SizedBox(width: 5.0),
                                      more(
                                        context: context,
                                        message: repliedMessage,
                                        senderUid: repliedToUid,
                                        reply: repliedMessageReply,
                                        isReplyMessage: true,
                                        delete: () {},
                                      ),
                                    ],
                                  ),
                          ],
                        ),
              mediaUrl == null
                  ? Container()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        profilePic(context: context, uid: senderUid),
                        const SizedBox(width: 5.0),
                        mediaHandler(
                          context: context,
                          mediaType: mediaType,
                          mediaUrl: mediaUrl,
                          borderColor:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                        ),
                        const SizedBox(width: 5.0),
                        more(
                          context: context,
                          message: message,
                          senderUid: senderUid,
                          reply: reply,
                          isReplyMessage: false,
                          delete: () {},
                        ),
                      ],
                    ),
              //   const SizedBox(height: 5.0),
              message == null
                  ? Container()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        profilePic(context: context, uid: senderUid),
                        const SizedBox(width: 5.0),
                        textWidget(
                          context: context,
                          borderColor:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                          size: 0.6,
                          message: message,
                        ),
                        const SizedBox(width: 5.0),
                        more(
                          context: context,
                          message: message,
                          senderUid: senderUid,
                          reply: reply,
                          isReplyMessage: false,
                          delete: () {},
                        ),
                      ],
                    ),
            ],
          );
  }

  textWidget({
    required BuildContext context,
    required Color borderColor,
    required String message,
    required double size,
  }) {
    return Container(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * size),
      decoration: BoxDecoration(
        color:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: borderColor, width: 2.0),
      ),
      padding: const EdgeInsets.all(8.0),
      child: Provider.of<BasicCommonServices>(context, listen: false)
                      .getSafeModeBool ==
                  true &&
              filter.isProfane(message)
          ? Text(
              'This message contains profane words. Turn off safe mode to see the message.',
              style: GoogleFonts.sourceCodePro(
                fontSize: 13.0,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            )
          : CustomSmartText(
              disableAt: false,
              onTagClick: (tag) {
                print(tag);
                context.pushNamed(RouteConstants.hashtag,
                    params: {'hashtag': tag});
              },
              onUrlClicked: (link) async {
                Provider.of<BasicCommonServices>(context, listen: false)
                    .launchUrls(link: link);
              },
              onAtClick: (at) {
                print('before > $at');
                String un = at.replaceAll(RegExp('@'), '');
                print('after > $un');
                context.pushNamed(RouteConstants.profile, params: {
                  'username': un.trim(),
                });
              },
              text: message,
              style: TextStyle(
                fontSize: 16.0,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
    );
  }

  imageWidget({
    required BuildContext context,
    required Color borderColor,
    required double size,
    required url,
  }) {
    return Container(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * size),
      decoration: BoxDecoration(
        color:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: borderColor, width: 2.0),
      ),
      padding: const EdgeInsets.all(8.0),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 300.0),
          child: ImageViewer(
            child: CachedNetworkImage(
              // height: 150.0,
              // width: 250.0,
              imageUrl: url,
              placeholder: (context, url) =>
                  Provider.of<BasicCommonWidgets>(context, listen: false)
                      .loadinganimation(context),
              errorWidget: (context, url, error) => Icon(
                Icons.error,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  videoWidget({
    required BuildContext context,
    required Color borderColor,
    required double size,
    required url,
  }) {
    return Container(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * size),
      decoration: BoxDecoration(
        color:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: borderColor, width: 2.0),
      ),
      padding: const EdgeInsets.all(8.0),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 300.0),
          child: VideoPlayerView(
            dataSourceType: DataSource.network,
            url: url,
          ),
        ),
      ),
    );
  }

  documentWidget({
    required BuildContext context,
    required Color borderColor,
    required double size,
    required url,
  }) {
    return Container(
      constraints:
          BoxConstraints(maxWidth: MediaQuery.of(context).size.width * size),
      decoration: BoxDecoration(
        color:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: borderColor, width: 2.0),
      ),
      padding: const EdgeInsets.all(8.0),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: SizedBox(
          height: 50.0,
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/document.json",
            name: "document",
            onTap: () {
              Provider.of<BasicCommonServices>(context, listen: false)
                  .launchUrls(link: url);
            },
            context: context,
          ),
        ),
      ),
    );
  }

  // mDelMessageWidget({
  //   required context,
  //   required senderUid,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.end,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       Container(
  //         constraints: BoxConstraints(
  //           maxWidth: MediaQuery.of(context).size.width * 0.6,
  //         ),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(12.0),
  //           color: Provider.of<ThemeServices>(context, listen: false)
  //               .backgroundColor,
  //           border: Border.all(
  //               color: Provider.of<ThemeServices>(context, listen: false)
  //                   .indicatorColor,
  //               width: 2.0),
  //         ),
  //         padding: const EdgeInsets.all(8.0),
  //         child: Text(
  //           'Message deleted',
  //           style: GoogleFonts.sourceCodePro(
  //             fontSize: 13.0,
  //             color:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // mDelRepliedTxtMessage({
  //   required BuildContext context,
  //   required String repliedToUid,
  //   required message,
  //   required senderUid,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           Container(
  //             constraints: BoxConstraints(
  //                 maxWidth: MediaQuery.of(context).size.width * 0.5),
  //             decoration: BoxDecoration(
  //               color: Provider.of<ThemeServices>(context, listen: false)
  //                   .backgroundColor,
  //               borderRadius: BorderRadius.circular(12.0),
  //               border: Border.all(color: Colors.teal, width: 2.0),
  //             ),
  //             padding: const EdgeInsets.all(8.0),
  //             child: Text(
  //               'Message deleted',
  //               style: GoogleFonts.sourceCodePro(
  //                 fontSize: 13.0,
  //                 color: Provider.of<ThemeServices>(context, listen: false)
  //                     .textColor,
  //               ),
  //             ),
  //           ),
  //           const SizedBox(width: 5.0),
  //           Container(
  //             child: profilePic(
  //               context: context,
  //               uid: repliedToUid,
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor: Provider.of<ThemeServices>(context, listen: false)
  //                 .indicatorColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // mRepliedToImgByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //           const SizedBox(width: 5.0),
  //           imageWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.5,
  //             url: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //               context: context,
  //               borderColor: Provider.of<ThemeServices>(context, listen: false)
  //                   .indicatorColor,
  //               message: message,
  //               size: 0.6),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // mRepliedToVidByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //           const SizedBox(width: 5.0),
  //           videoWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.5,
  //             url: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //               context: context,
  //               borderColor: Provider.of<ThemeServices>(context, listen: false)
  //                   .indicatorColor,
  //               message: message,
  //               size: 0.6),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // mRepliedToTxtByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             message: rMessage,
  //             size: 0.5,
  //           ),
  //           const SizedBox(width: 5.0),
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor: Provider.of<ThemeServices>(context, listen: false)
  //                 .indicatorColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // mRepliedToDocumentByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //           const SizedBox(width: 5.0),
  //           documentWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.2,
  //             url: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.end,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //               context: context,
  //               borderColor: Provider.of<ThemeServices>(context, listen: false)
  //                   .indicatorColor,
  //               message: message,
  //               size: 0.6),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // mImgMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.end,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //       const SizedBox(width: 5.0),
  //       imageWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).indicatorColor,
  //         size: 0.6,
  //         url: message,
  //       ),
  //     ],
  //   );
  // }

  // mVidMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.end,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //       const SizedBox(width: 5.0),
  //       videoWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).indicatorColor,
  //         size: 0.6,
  //         url: message,
  //       ),
  //     ],
  //   );
  // }

  // mTxtMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.end,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //       const SizedBox(width: 5.0),
  //       textWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).indicatorColor,
  //         size: 0.6,
  //         message: message,
  //       ),
  //     ],
  //   );
  // }

  // mDocumentMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.end,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //       const SizedBox(width: 5.0),
  //       documentWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).indicatorColor,
  //         size: 0.2,
  //         url: message,
  //       ),
  //     ],
  //   );
  // }

  // delMessageWidget({
  //   required context,
  //   required senderUid,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.start,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       profilePic(
  //         context: context,
  //         uid: senderUid,
  //       ),
  //       const SizedBox(width: 5.0),
  //       Container(
  //         constraints: BoxConstraints(
  //           maxWidth: MediaQuery.of(context).size.width * 0.6,
  //         ),
  //         decoration: BoxDecoration(
  //           borderRadius: BorderRadius.circular(12.0),
  //           color: Provider.of<ThemeServices>(context, listen: false)
  //               .backgroundColor,
  //           border: Border.all(
  //               color: Provider.of<ThemeServices>(context, listen: false)
  //                   .textColor,
  //               width: 2.0),
  //         ),
  //         padding: const EdgeInsets.all(8.0),
  //         child: Text(
  //           'Message deleted',
  //           style: GoogleFonts.sourceCodePro(
  //             fontSize: 13.0,
  //             color:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // delRepliedTxtMessage({
  //   required BuildContext context,
  //   required String repliedToUid,
  //   required message,
  //   required senderUid,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           Container(
  //             child: profilePic(
  //               context: context,
  //               uid: repliedToUid,
  //             ),
  //           ),
  //           const SizedBox(width: 5.0),
  //           Container(
  //             constraints: BoxConstraints(
  //                 maxWidth: MediaQuery.of(context).size.width * 0.5),
  //             decoration: BoxDecoration(
  //               color: Provider.of<ThemeServices>(context, listen: false)
  //                   .backgroundColor,
  //               borderRadius: BorderRadius.circular(12.0),
  //               border: Border.all(color: Colors.teal, width: 2.0),
  //             ),
  //             padding: const EdgeInsets.all(8.0),
  //             child: Text(
  //               'Message deleted',
  //               style: GoogleFonts.sourceCodePro(
  //                 fontSize: 13.0,
  //                 color: Provider.of<ThemeServices>(context, listen: false)
  //                     .textColor,
  //               ),
  //             ),
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: senderUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // repliedToImgByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           imageWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.5,
  //             url: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: senderUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // repliedToVidByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           videoWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.5,
  //             url: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: senderUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // repliedToTxtByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.5,
  //             message: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: senderUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // repliedToDocumentByTxtMessage({
  //   required BuildContext context,
  //   required rMessage,
  //   required repliedToUid,
  //   required senderUid,
  //   required message,
  //   required repliedMessageType,
  //   required messageType,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   return Column(
  //     children: [
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: repliedToUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           documentWidget(
  //             context: context,
  //             borderColor: Colors.teal,
  //             size: 0.2,
  //             url: rMessage,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: rMessage,
  //             senderUid: repliedToUid,
  //             messageType: repliedMessageType,
  //             reply: repliedMessageReply,
  //             isReplyMessage: true,
  //             delete: () {},
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 5.0),
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.start,
  //         crossAxisAlignment: CrossAxisAlignment.end,
  //         children: [
  //           profilePic(
  //             context: context,
  //             uid: senderUid,
  //           ),
  //           const SizedBox(width: 5.0),
  //           textWidget(
  //             context: context,
  //             borderColor:
  //                 Provider.of<ThemeServices>(context, listen: false).textColor,
  //             message: message,
  //             size: 0.6,
  //           ),
  //           const SizedBox(width: 5.0),
  //           more(
  //             context: context,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             isReplyMessage: false,
  //             delete: delete,
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }

  // imageMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.start,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       profilePic(
  //         context: context,
  //         uid: senderUid,
  //       ),
  //       const SizedBox(width: 5.0),
  //       imageWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).textColor,
  //         url: message,
  //         size: 0.6,
  //       ),
  //       const SizedBox(width: 5.0),
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //     ],
  //   );
  // }

  // videoMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.start,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       profilePic(
  //         context: context,
  //         uid: senderUid,
  //       ),
  //       const SizedBox(width: 5.0),
  //       videoWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).textColor,
  //         url: message,
  //         size: 0.6,
  //       ),
  //       const SizedBox(width: 5.0),
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //     ],
  //   );
  // }

  // textMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.start,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       profilePic(
  //         context: context,
  //         uid: senderUid,
  //       ),
  //       const SizedBox(width: 5.0),
  //       textWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).textColor,
  //         message: message,
  //         size: 0.6,
  //       ),
  //       const SizedBox(width: 5.0),
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //     ],
  //   );
  // }

  // documentMessage({
  //   required BuildContext context,
  //   required senderUid,
  //   required message,
  //   required messageType,
  //   required reply,
  //   required delete,
  // }) {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.start,
  //     crossAxisAlignment: CrossAxisAlignment.end,
  //     children: [
  //       profilePic(
  //         context: context,
  //         uid: senderUid,
  //       ),
  //       const SizedBox(width: 5.0),
  //       documentWidget(
  //         context: context,
  //         borderColor:
  //             Provider.of<ThemeServices>(context, listen: false).textColor,
  //         url: message,
  //         size: 0.2,
  //       ),
  //       const SizedBox(width: 5.0),
  //       more(
  //         context: context,
  //         message: message,
  //         senderUid: senderUid,
  //         messageType: messageType,
  //         reply: reply,
  //         isReplyMessage: false,
  //         delete: delete,
  //       ),
  //     ],
  //   );
  // }

  // mCall({
  //   required BuildContext context,
  //   required senderUid,
  //   required repliedMessageId,
  //   required messageType,
  //   required message,
  //   required repliedMessageType,
  //   required isDeleted,
  //   required isRepliedMessageDeleted,
  //   required repliedToUid,
  //   required rMessage,
  //   required reply,
  //   required repliedMessageReply,
  //   required delete,
  // }) {
  //   if (Provider.of<AuthServices>(context, listen: false).getFinalUid ==
  //       senderUid) {
  //     if (isDeleted == true) {
  //       return mDelMessageWidget(
  //         context: context,
  //         senderUid: senderUid,
  //       );
  //     } else {
  //       if (repliedMessageId != null) {
  //         if (isRepliedMessageDeleted == true) {
  //           return mDelRepliedTxtMessage(
  //             context: context,
  //             repliedToUid: repliedToUid,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else {
  //           if (messageType == 'text') {
  //             if (repliedMessageType == 'image') {
  //               return mRepliedToImgByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             } else if (repliedMessageType == 'video') {
  //               return mRepliedToVidByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             } else if (repliedMessageType == 'text') {
  //               return mRepliedToTxtByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             } else if (repliedMessageType == 'document') {
  //               return mRepliedToDocumentByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             }
  //           }
  //         }
  //       } else {
  //         if (messageType == 'image') {
  //           return mImgMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else if (messageType == 'video') {
  //           return mVidMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else if (messageType == 'text') {
  //           return mTxtMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else if (messageType == 'document') {
  //           return mDocumentMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         }
  //         // else if (messageType == 'loading') {
  //         //   // mLoadingMessage
  //         //   return tempText(context: context, message: message);
  //         // }
  //         else {
  //           return Container();
  //         }
  //       }
  //     }
  //   } else {
  //     if (isDeleted == true) {
  //       return delMessageWidget(context: context, senderUid: senderUid);
  //     } else {
  //       if (repliedMessageId != null) {
  //         if (isRepliedMessageDeleted == true) {
  //           return delRepliedTxtMessage(
  //             context: context,
  //             repliedToUid: repliedToUid,
  //             message: message,
  //             senderUid: senderUid,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else {
  //           if (messageType == 'text') {
  //             if (repliedMessageType == 'image') {
  //               return repliedToImgByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             } else if (repliedMessageType == 'video') {
  //               return repliedToVidByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             } else if (repliedMessageType == 'text') {
  //               return repliedToTxtByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             } else if (repliedMessageType == 'document') {
  //               return repliedToDocumentByTxtMessage(
  //                 context: context,
  //                 rMessage: rMessage,
  //                 repliedToUid: repliedToUid,
  //                 senderUid: senderUid,
  //                 message: message,
  //                 repliedMessageType: repliedMessageType,
  //                 messageType: messageType,
  //                 reply: reply,
  //                 repliedMessageReply: repliedMessageReply,
  //                 delete: delete,
  //               );
  //             }
  //           }
  //         }
  //       } else {
  //         if (messageType == 'image') {
  //           return imageMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else if (messageType == 'video') {
  //           return videoMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else if (messageType == 'text') {
  //           return textMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else if (messageType == 'document') {
  //           return documentMessage(
  //             context: context,
  //             senderUid: senderUid,
  //             message: message,
  //             messageType: messageType,
  //             reply: reply,
  //             delete: delete,
  //           );
  //         } else {
  //           return Container();
  //         }
  //       }
  //     }
  //   }
  // }
}
