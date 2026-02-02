import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:hash_at_links_detector/hash_at_links_detector.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/dynamic_link/dymaic_links_services.dart';
import 'package:texrid/posts/query_post_data.dart';
import 'package:texrid/report_block_and_suggestions/report_block_and_suggestions_widget.dart';
import 'package:texrid/video_player/video_player.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import '../routes/route_constants.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import 'package:texrid/offensive_words_filter/bad_words.dart' as b_word;
import '../widgets/buttons.dart';
import '../widgets/image_viewer.dart';

class PostsWidget with ChangeNotifier {
  final filter = b_word.Filter();
  deletePostWidget({required BuildContext context, required postId}) {
    return Container(
      child: Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
        context: context,
        children: [
          Text(
            "Delete this post?",
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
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
                Provider.of<Buttons>(context, listen: false).button2WithColor(
              context: context,
              onTap: () {
                Provider.of<QueryPostDataClass>(context, listen: false)
                    .deletePost(
                  context: context,
                  postId: postId,
                );
                Navigator.pop(context);
                Navigator.pop(context);

                Provider.of<BasicCommonWidgets>(context, listen: false)
                    .successAlert(
                        context: context, text: "The post has been deleted.");
              },
              text: "Delete",
              color: Colors.red,
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child: Provider.of<Buttons>(context, listen: false).button2(
              context: context,
              onTap: () {
                Navigator.pop(context);
              },
              text: "Cancel",
            ),
          ),
        ],
      ),
    );
  }

  postOptions({
    required BuildContext context,
    required postId,
    required ownerUid,
    required text,
    required mediaUrl,
    required bool isJoinedPostOption,
    required leaveChat,
  }) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            context: context,
            path: "animations/share.json",
            name: "Share",
            onTap: () {
              Provider.of<DynamicLinkServices>(context, listen: false)
                  .buildPostDynamicLink(
                context: context,
                title: text,
                docId: postId,
                mediaUrl: mediaUrl,
              );
            },
          ),
        ),
        Provider.of<AuthServices>(context, listen: false).getFinalUid != null
            ? Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                    ownerUid
                ? Container(
                    child: Provider.of<Buttons>(context, listen: false)
                        .animationButton(
                      context: context,
                      path: "animations/report.json",
                      name: "Report",
                      onTap: () {
                        Provider.of<ReportBlockAndSuggestionWidget>(context,
                                listen: false)
                            .postReport(
                          context: context,
                          reportedPostId: postId,
                          uid: ownerUid,
                        );
                      },
                    ),
                  )
                : Container(
                    child: Provider.of<Buttons>(context, listen: false)
                        .animationButton(
                      context: context,
                      path: "animations/delete.json",
                      name: "Delete",
                      onTap: () {
                        deletePostWidget(
                          context: context,
                          postId: postId,
                        );
                      },
                    ),
                  )
            : Container(),
        Provider.of<AuthServices>(context, listen: false).getFinalUid != null &&
                isJoinedPostOption == true
            ? Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  context: context,
                  path: "animations/log_out.json",
                  name: "Leave chat",
                  onTap: leaveChat,
                ),
              )
            : Container(),
      ],
    );
  }

  postWidget({
    required time,
    required BuildContext context,
    required userId,
    required text,
    required mediaUrl,
    required deviceBrand,
    required postId,
  }) {
    DateTime date = time.toDate();
    bool seeSensitvePost = false;
    return StatefulBuilder(builder: (ctx, setState) {
      return Provider.of<BasicCommonServices>(context, listen: false)
                      .getSafeModeBool ==
                  true &&
              filter.isProfane(text) &&
              seeSensitvePost == false &&
              userId !=
                  Provider.of<AuthServices>(context, listen: false).getFinalUid
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(
                  height: 10.0,
                ),
                Provider.of<BasicCommonWidgets>(context, listen: false)
                    .profileDetWidget(
                  context: context,
                  userId: userId,
                  trailing: null,
                ),
                const SizedBox(
                  height: 10.0,
                ),
                SizedBox(
                  height: 150.0,
                  width: 200.0,
                  child: Lottie.asset(
                    "animations/shield.json",
                  ),
                ),
                Column(
                  children: [
                    Text(
                      "This post may contain sesitive content",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      "which you may find offensive or disturbing.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10.0,
                ),
                Provider.of<Buttons>(context, listen: false).button2(
                  context: context,
                  onTap: () {
                    setState(() {
                      seeSensitvePost = true;
                    });
                  },
                  text: "See Post",
                ),
                const SizedBox(
                  height: 20.0,
                  child: Divider(
                    thickness: 2,
                  ),
                ),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 10.0,
                ),
                Provider.of<BasicCommonWidgets>(context, listen: false)
                    .profileDetWidget(
                  context: context,
                  userId: userId,
                  trailing: IconButton(
                    onPressed: () {
                      postOptions(
                        context: context,
                        ownerUid: userId,
                        postId: postId,
                        mediaUrl: mediaUrl,
                        text: text,
                        isJoinedPostOption: false,
                        leaveChat: null,
                      );
                    },
                    icon: Icon(
                      Icons.more_vert,
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                    ),
                  ),
                ),
                postTextWidget(
                  context: context,
                  text: text,
                ),
                const SizedBox(
                  height: 10.0,
                ),
                postMediaWidget(
                  context: context,
                  mediaUrl: mediaUrl,
                ),
                postBottomWidget(
                  context: context,
                  deviceBrand: deviceBrand,
                  date: date,
                  postId: postId,
                ),
              ],
            );
    });
  }

  reportedPostWidget(
      {required BuildContext context, required id, required reason}) {
    return FutureBuilder<DocumentSnapshot>(
        future:
            FirebaseFirestore.instance.collection('all_posts').doc(id).get(),
        builder:
            (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Provider.of<SkeletonLoading>(context, listen: false)
                .reportedPostLoading(context: context);
          }
          if (snapshot.hasError) {
            // return Container(
            //   child: Provider.of<BasicCommonWidgets>(context, listen: false)
            //       .errorScreen(context: context, error: "Something went wrong."),
            // );
            return Container();
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            // return Provider.of<BasicCommonWidgets>(context, listen: false)
            //     .nothingHere(
            //   message: "There are no reported posts.",
            //   context: context,
            // );
            return Container();
          }

          if (snapshot.connectionState == ConnectionState.done) {
            Map<String, dynamic> data =
                snapshot.data!.data() as Map<String, dynamic>;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 10.0,
                ),
                Text(
                  data["text"],
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                    fontSize: 16.0,
                  ),
                ),
                const SizedBox(
                  height: 10.0,
                ),
                postMediaWidget(
                  context: context,
                 
                  mediaUrl: data["media_url"],
                ),
                // const SizedBox(
                //   height: 10.0,
                // ),
                Container(
                  padding: const EdgeInsets.all(8.0),
                  decoration: BoxDecoration(
                    border: Border.all(
                        width: 2.0,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor),
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  width: MediaQuery.of(context).size.width * 0.9,
                  child: Text(
                    reason,
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20.0,
                  child: Divider(
                    thickness: 2,
                  ),
                ),
              ],
            );
          }
          return Container();
        });
  }

  postBottomWidget({
    required BuildContext context,
    required deviceBrand,
    required date,
    required postId,
  }) {
    return Column(
      children: [
        const SizedBox(
          height: 10.0,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  "teXrid for",
                  style: TextStyle(
                    decoration: TextDecoration.underline,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                ),
                Text(
                  " $deviceBrand",
                  style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .indicatorColor),
                ),
              ],
            ),
            Text(
              "${date.day}/${date.month}/${date.year}",
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 10.0,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Provider.of<Buttons>(context, listen: false).openButton(
              context: context,
              toChat: () {
                Provider.of<QueryPostDataClass>(context, listen: false)
                    .updateMyJoinedPostLastInteration(
                  context: context,
                  postId: postId,
                );

                context.pushNamed(RouteConstants.postChat, params: {
                  'id': postId,
                });
              },
            ),
          ],
        ),
        const SizedBox(
          height: 20.0,
          child: Divider(
            thickness: 2,
          ),
        ),
      ],
    );
  }

  postTextWidget({
    required BuildContext context,
    required text,
  }) {
    return text != ''
        ? Column(
            children: [
              const SizedBox(
                height: 10.0,
              ),
              CustomSmartText(
                text: text,
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
                disableAt: false,
                onTagClick: (tag) {
                  print(tag);
                  context.pushNamed(RouteConstants.hashtag,
                      params: {'hashtag': tag});
                },
                onUrlClicked: (link) {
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
              ),
            ],
          )
        : Container();
  }

  postMediaWidget({
    required BuildContext context,
    required mediaUrl,
  }) {
    // int activeIndex = 0;
    int showIndex = 1;

    return mediaUrl == null
        ? Container()
        : StatefulBuilder(builder: (ctx, setState) {
            return mediaUrl.length > 1
                ? CarouselSlider.builder(
                    itemCount: mediaUrl.length,
                    itemBuilder: (context, index, realIndex) {
                      return Center(
                        child: Stack(
                          children: [
                            Provider.of<BasicCommonServices>(context,
                                            listen: false)
                                        .getExtensionFromUrl(
                                            url: mediaUrl[index]) ==
                                    "png"
                                ? ImageViewer(
                                    child: CachedNetworkImage(
                                      imageUrl: mediaUrl[index],
                                      placeholder: (context, url) =>
                                          Provider.of<BasicCommonWidgets>(
                                                  context,
                                                  listen: false)
                                              .loadinganimation(context),
                                      errorWidget: (context, url, error) =>
                                          Icon(
                                        Icons.error,
                                        color: Provider.of<ThemeServices>(
                                                context,
                                                listen: false)
                                            .textColor,
                                      ),
                                    ),
                                  )
                                : Provider.of<BasicCommonServices>(context,
                                                listen: false)
                                            .getExtensionFromUrl(
                                                url: mediaUrl[index]) ==
                                        "mp4"
                                    ? VideoPlayerView(
                                        dataSourceType: DataSource.network,
                                        url: mediaUrl[index],
                                      )
                                    : Container(),
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .indicatorColor,
                                  borderRadius: BorderRadius.circular(12.0),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Text(
                                    "$showIndex/${mediaUrl.length}",
                                    style: TextStyle(
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .textColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                    options: CarouselOptions(
                        height: 400,
                        viewportFraction: 1.0,
                        onPageChanged: (index, reason) {
                          setState(() {
                            //  activeIndex = index;
                            showIndex = ++index;
                          });
                        }),
                  )
                : Center(
                  child: Container(
                    constraints:
                                    const BoxConstraints(maxHeight: 400.0),
                      child: Provider.of<BasicCommonServices>(context,
                                      listen: false)
                                  .getExtensionFromUrl(url: mediaUrl[0]) ==
                              "png"
                          ? ImageViewer(
                              child: CachedNetworkImage(
                                imageUrl: mediaUrl[0],
                                placeholder: (context, url) =>
                                    Provider.of<BasicCommonWidgets>(context,
                                            listen: false)
                                        .loadinganimation(context),
                                errorWidget: (context, url, error) => Icon(
                                  Icons.error,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                              ),
                            )
                          : Provider.of<BasicCommonServices>(context,
                                          listen: false)
                                      .getExtensionFromUrl(url: mediaUrl[0]) ==
                                  "mp4"
                              ? VideoPlayerView(
                                  dataSourceType: DataSource.network,
                                  url: mediaUrl[0],
                                )
                              : Container(),
                    ),
                );

            // mediaType == 'image'
            //     ? MouseRegion(
            //         cursor: SystemMouseCursors.click,
            //         child: Container(
            //           padding: const EdgeInsets.all(8.0),
            //           decoration: BoxDecoration(
            //             border: Border.all(
            //                 width: 2.0,
            //                 color: Provider.of<ThemeServices>(context, listen: false)
            //                     .indicatorColor),
            //             borderRadius: BorderRadius.circular(12.0),
            //           ),
            //           width: MediaQuery.of(context).size.width * 0.9,
            //           child: mediaUrl.length > 1
            //               ? Column(
            //                   mainAxisAlignment: MainAxisAlignment.center,
            //                   children: [
            //                     CarouselSlider.builder(
            //                       itemCount: mediaUrl.length,
            //                       itemBuilder: (context, index, realIndex) {
            //                         final urlImage = mediaUrl[index];
            //                         return ImageViewer(
            //                           child: CachedNetworkImage(
            //                             imageUrl: urlImage,
            //                             placeholder: (context, url) =>
            //                                 Provider.of<BasicCommonWidgets>(context,
            //                                         listen: false)
            //                                     .loadinganimation(context),
            //                             errorWidget: (context, url, error) => Icon(
            //                               Icons.error,
            //                               color: Provider.of<ThemeServices>(context,
            //                                       listen: false)
            //                                   .textColor,
            //                             ),
            //                           ),
            //                         );
            //                       },
            //                       options: CarouselOptions(
            //                           height: 400,
            //                           onPageChanged: (index, reason) {
            //                             setState(() {
            //                               activeIndex = index;
            //                             });
            //                           }),
            //                     ),
            //                     const SizedBox(height: 5.0),
            //                     AnimatedSmoothIndicator(
            //                       effect: ExpandingDotsEffect(
            //                         dotWidth: 5.0,
            //                         activeDotColor: Provider.of<ThemeServices>(
            //                                 context,
            //                                 listen: false)
            //                             .indicatorColor,
            //                       ),
            //                       activeIndex: activeIndex,
            //                       count: mediaUrl.length,
            //                     ),
            //                     const SizedBox(height: 5.0),
            //                   ],
            //                 )
            //               : ImageViewer(
            //                   child: CachedNetworkImage(
            //                     height: 400.0,
            //                     imageUrl: mediaUrl[0],
            //                     placeholder: (context, url) =>
            //                         Provider.of<BasicCommonWidgets>(context,
            //                                 listen: false)
            //                             .loadinganimation(context),
            //                     errorWidget: (context, url, error) => Icon(
            //                       Icons.error,
            //                       color: Provider.of<ThemeServices>(context,
            //                               listen: false)
            //                           .textColor,
            //                     ),
            //                   ),
            //                 ),
            //         ),
            //       )
            //     : mediaType == 'video'
            //         ? Container(
            //             padding: const EdgeInsets.all(8.0),
            //             decoration: BoxDecoration(
            //               border: Border.all(
            //                   width: 2.0,
            //                   color:
            //                       Provider.of<ThemeServices>(context, listen: false)
            //                           .indicatorColor),
            //               borderRadius: BorderRadius.circular(12.0),
            //             ),
            //             child: mediaUrl.length > 1
            // ? CarouselSlider.builder(
            //     itemCount: mediaUrl.length,
            //     itemBuilder: (context, index, realIndex) {
            //       final urlVideo = mediaUrl[index];
            //       return Center(
            //         child: Stack(
            //           children: [
            //             VideoPlayerView(
            //               dataSourceType: DataSource.network,
            //               url: urlVideo,
            //             ),
            //             Positioned(
            //               right: 0,
            //               top: 0,
            //               child: Container(
            //                 decoration: BoxDecoration(
            //                   color: Provider.of<ThemeServices>(
            //                           context,
            //                           listen: false)
            //                       .indicatorColor,
            //                   borderRadius:
            //                       BorderRadius.circular(12.0),
            //                 ),
            //                 child: Padding(
            //                   padding: const EdgeInsets.all(8.0),
            //                   child: Text(
            //                     "$showIndex/${mediaUrl.length}",
            //                     style: TextStyle(
            //                       color: Provider.of<ThemeServices>(
            //                               context,
            //                               listen: false)
            //                           .textColor,
            //                     ),
            //                   ),
            //                 ),
            //               ),
            //             ),
            //           ],
            //         ),
            //       );
            //     },
            //     options: CarouselOptions(
            //         height: 400,
            //         viewportFraction: 1.0,
            //         onPageChanged: (index, reason) {
            //           setState(() {
            //             activeIndex = index;
            //             showIndex = ++index;
            //           });
            //         }),
            //   )
            //                 : Center(
            //                     child: Container(
            //                       constraints: const BoxConstraints(maxHeight: 400.0),
            //                       child: VideoPlayerView(
            //                         dataSourceType: DataSource.network,
            //                         url: mediaUrl[0],
            //                       ),
            //                     ),
            //                   ),
            //           )
            //         : Container();
          });
  }

  joinedPostWidget({required String postId, required myLastInteraction}) {
    bool postLeft = false;

    return StatefulBuilder(builder: (context, setState) {
      return StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("all_posts")
            .doc(postId)
            .snapshots(),
        builder: ((context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Container();
          }
          if (snapshot.hasError) {
            return Container();
          }

          if (postLeft == true) {
            return Container();
          }

          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;

          DateTime date = data["time"].toDate();
          bool isNewMessage = DateTime.fromMicrosecondsSinceEpoch(
                      data['last_interaction'].microsecondsSinceEpoch)
                  .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                      myLastInteraction.microsecondsSinceEpoch))
              ? true
              : false;

          return data["postExist"] == true
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .profileDetWidget(
                        context: context,
                        userId: data["ownerId"],
                        trailing: IconButton(
                          onPressed: () {
                            postOptions(
                              context: context,
                              postId: postId,
                              ownerUid: data["ownerId"],
                              text: data["text"],
                              mediaUrl: data["media_url"],
                              isJoinedPostOption: true,
                              leaveChat: () {
                                setState(() {
                                  postLeft = true;
                                });
                                Navigator.pop(context);
                                Provider.of<QueryPostDataClass>(context,
                                        listen: false)
                                    .leavePostChat(
                                  postId: postId,
                                  context: context,
                                  ownerId: data["ownerId"],
                                );
                              },
                            );
                          },
                          icon: Icon(
                            Icons.more_vert,
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                        ),
                      ),
                    ),
                    postTextWidget(
                      context: context,
                      text: data["text"],
                    ),
                    const SizedBox(
                      height: 10.0,
                    ),
                    postMediaWidget(
                      context: context,
                    
                      mediaUrl: data["media_url"],
                    ),
                    const SizedBox(
                      height: 10.0,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              "teXrid for",
                              style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                              ),
                            ),
                            Text(
                              " ${data["device_brand"]}",
                              style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .indicatorColor),
                            ),
                          ],
                        ),
                        Text(
                          isNewMessage == true ? "● New message" : "",
                          style: TextStyle(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .indicatorColor,
                          ),
                        ),
                        Text(
                          "${date.day}/${date.month}/${date.year}",
                          style: TextStyle(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 10.0,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Provider.of<Buttons>(context, listen: false).openButton(
                          context: context,
                          toChat: () {
                            Provider.of<QueryPostDataClass>(context,
                                    listen: false)
                                .updateMyJoinedPostLastInteration(
                              context: context,
                              postId: postId,
                            );

                            context.pushNamed(RouteConstants.postChat, params: {
                              'id': postId,
                            });
                          },
                        ),
                      ],
                    ),
                    const SizedBox(
                      height: 20.0,
                      child: Divider(
                        thickness: 2,
                      ),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 20.0,
                      child: Divider(
                        thickness: 2,
                      ),
                    ),
                    SizedBox(
                      height: 100.0,
                      width: 100.0,
                      child: Lottie.asset("animations/delete.json"),
                    ),
                    Text(
                      "This post has been deleted.",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10.0),
                    Container(
                      child:
                          Provider.of<Buttons>(context, listen: false).button3(
                              context: context,
                              onTap: () {
                                setState(() {
                                  postLeft = true;
                                });
                                Provider.of<QueryPostDataClass>(context,
                                        listen: false)
                                    .leavePostChat(
                                  postId: postId,
                                  context: context,
                                  ownerId: data["ownerId"],
                                );
                              },
                              text: "Remove"),
                    ),
                    const SizedBox(
                      height: 20.0,
                      child: Divider(
                        thickness: 2,
                      ),
                    ),
                  ],
                );
        }),
      );
    });
  }
}
