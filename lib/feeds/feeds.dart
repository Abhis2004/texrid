import 'dart:async';

import '../theme/theme_services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/hashtag/hashtag_services.dart';
import 'package:texrid/hashtag/hashtag_widgets.dart';
import 'package:texrid/profile/profile_widgets.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/settings_and_more/settings_and_more_widgets.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import 'package:texrid/posts/query_post_data.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/posts/posts_widget.dart';
import '../routes/route_constants.dart';

class Feeds extends StatefulWidget {
  const Feeds({Key? key}) : super(key: key);

  @override
  _FeedsState createState() => _FeedsState();
}

class _FeedsState extends State<Feeds> {
  @override
  void initState() {
    Provider.of<QueryPostDataClass>(context, listen: false)
        .queryFeedsPostData();
    Provider.of<QueryPostDataClass>(context, listen: false)
        .recommendedProfile();
    Provider.of<HashtagServices>(context, listen: false).getHashTags();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
        mobileBody: mobileBody(), desktopBody: desktopBody());
  }

  Future<void> refresh() {
    return Provider.of<QueryPostDataClass>(context, listen: false)
        .queryFeedsPostData();
  }

  

  mobileBody() {
    return Consumer5<AuthServices, QueryPostDataClass, SkeletonLoading,
            PostsWidget, ReportBlockAndSuggestionsServices>(
        builder: (context, authServices, queryPostDataClass, skeletonLoading,
            postsWidget, reportServices, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor:
              Provider.of<ThemeServices>(context, listen: false).appBarColor,
          leading: IconButton(
            onPressed: () {
              Provider.of<SettingsAndMoreWidgets>(context, listen: false)
                  .moreWidget(
                context: context,
                toSettings: () {
                  Navigator.pop(context);
                  context.pushNamed(RouteConstants.settings);
                },
                toTheme: () {
                  Navigator.pop(context);
                  context.pushNamed(RouteConstants.theme);
                },
              );
            },
            icon: Icon(
              Icons.menu,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          title: Provider.of<BasicCommonWidgets>(context, listen: false)
              .texridLogo(context: context, size: 35.0),
          centerTitle: true,
          actions: [
            // IconButton(
            //     onPressed: () {
            //       FirebaseFirestore.instance
            //           .collection("users")
            //           .get()
            //           .then((value) {
            //         value.docs.forEach((element) {
            //           FirebaseFirestore.instance
            //               .collection("users")
            //               .doc(element["profileId"])
            //               .collection("conversations")
            //             //  .where("type", isEqualTo: "group_chat")
            //               .get()
            //               .then((doc) {
            //             doc.docs.forEach((data) {
            //               FirebaseFirestore.instance
            //                   .collection("users")
            //                   .doc(element["profileId"])
            //                   .collection("conversations")
            //                   .doc(data['id'])
            //                   .delete();
            //             });
            //           });
            //         });
            //       });
            //     },
            //     icon: Icon(Icons.add)),
            authServices.getFinalUid != null
                ? StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(Provider.of<AuthServices>(context, listen: false)
                            .getFinalUid)
                        .collection('joined_posts')
                        .snapshots(),
                    builder: (context, snapshot) {
                      int unreadPostMessageCount = 0;
                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          if (DateTime.fromMicrosecondsSinceEpoch(
                                  doc['last_interaction']
                                      .microsecondsSinceEpoch)
                              .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                                  doc['my_last_interaction']
                                      .microsecondsSinceEpoch))) {
                            unreadPostMessageCount++;
                          }
                        }
                      }

                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            context.pushNamed(RouteConstants.joinedPosts);
                          },
                          child: unreadPostMessageCount > 0
                              ? Center(
                                  child: Badge(
                                    label: Text(
                                      unreadPostMessageCount < 99
                                          ? unreadPostMessageCount.toString()
                                          : "99+",
                                      style: TextStyle(
                                        color: Provider.of<ThemeServices>(
                                                context,
                                                listen: false)
                                            .textColor,
                                      ),
                                    ),
                                    backgroundColor: Provider.of<ThemeServices>(
                                            context,
                                            listen: false)
                                        .backgroundColor,
                                    child: Icon(
                                      Icons.question_answer_outlined,
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .textColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.question_answer_outlined,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                        ),
                      );
                    })
                : Container(),

            const SizedBox(width: 20.0),
            authServices.getFinalUid != null
                ? StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(Provider.of<AuthServices>(context, listen: false)
                            .getFinalUid)
                        .collection('conversations')
                        .snapshots(),
                    builder: (context, snapshot) {
                      int unreadMessageCount = 0;
                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          if (DateTime.fromMicrosecondsSinceEpoch(
                                  doc['last_interaction']
                                      .microsecondsSinceEpoch)
                              .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                                  doc['my_last_interaction']
                                      .microsecondsSinceEpoch))) {
                            if (doc['isDeleted'] == false) {
                              unreadMessageCount++;
                            }
                          }
                        }
                      }

                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            context.pushNamed(RouteConstants.chats);
                          },
                          child: unreadMessageCount > 0
                              ? Center(
                                  child: Badge(
                                    label: Text(
                                      unreadMessageCount < 99
                                          ? unreadMessageCount.toString()
                                          : "99+",
                                      style: TextStyle(
                                        color: Provider.of<ThemeServices>(
                                                context,
                                                listen: false)
                                            .textColor,
                                      ),
                                    ),
                                    backgroundColor: Provider.of<ThemeServices>(
                                            context,
                                            listen: false)
                                        .backgroundColor,
                                    child: Icon(
                                      Icons.messenger_outline_outlined,
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .textColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.messenger_outline_outlined,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                        ),
                      );
                    })
                : MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: TextButton(
                      onPressed: () {
                        context.pushNamed(RouteConstants.login);
                      },
                      child: Text(
                        "Sign In",
                        style: TextStyle(
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                          fontSize: 18.0,
                        ),
                      ),
                    ),
                  ),

            // authServices.getFinalUid != null
            // ? IconButton(
            //     onPressed: () {
            //       // FirebaseFirestore.instance
            //       //     .collection("all_posts")
            //       //     .get()
            //       //     .then((doc) {
            //       //   doc.docs.forEach((docs) {
            //       //     if (docs["postExist"] == false) {
            //       //       final mediaU = docs["media_url"];
            //       //       FirebaseFirestore.instance
            //       //           .collection("all_posts")
            //       //           .doc(docs["postId"])
            //       //           .update({
            //       //         "media_url": [mediaU],
            //       //       });
            //       //       FirebaseFirestore.instance
            //       //           .collection("users")
            //       //           .doc(docs["ownerId"])
            //       //           .collection("user_posts")
            //       //           .doc(docs["postId"])
            //       //           .update({
            //       //         "media_url": [mediaU],
            //       //       });
            //       //     }
            //       //   });
            //       // });
            //     },
            //     icon:
            //         // privateChatServices.getPrivateUnreadMessage ==
            //         //         false
            //         //     ?
            //         Icon(
            //       Icons.messenger_outline_outlined,
            //       color: Provider.of<ThemeServices>(context, listen: false)
            //           .textColor,
            //     )
            //     //       : const Icon(
            //     //           Icons.messenger_outline_outlined,
            //     //           color: Colors.red,
            //     //         ),
            //     )
            //     : MouseRegion(
            //         cursor: SystemMouseCursors.click,
            //         child: TextButton(
            //           onPressed: () {
            //             context.pushNamed(RouteConstants.login);
            //           },
            //           child: Text(
            //             "Sign In",
            //             style: TextStyle(
            //               color:
            //                   Provider.of<ThemeServices>(context, listen: false)
            //                       .textColor,
            //               fontSize: 18.0,
            //             ),
            //           ),
            //         ),
            //       ),
            const SizedBox(width: 20.0),
          ],
        ),
        body: queryPostDataClass.getFeedsPostSnapshotData == null
            ? skeletonLoading.postLoading()
            : RefreshIndicator(
                onRefresh: refresh,
                child: ListView(
                  shrinkWrap: true,
                  children: queryPostDataClass.getFeedsPostSnapshotData!.docs
                      .map((DocumentSnapshot document) {
                    Map<String, dynamic> data =
                        document.data()! as Map<String, dynamic>;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: data['postExist'] == true
                          ? reportServices.getReportedPostList
                                      .contains(data['postId']) ||
                                  queryPostDataClass.getDeletedPostList
                                      .contains(data['postId']) ||
                                  reportServices.getBlockedByUserList
                                      .contains(data['ownerId']) ||
                                  reportServices.getBlockedUserList
                                      .contains(data['ownerId'])
                              ? Container()
                              : postsWidget.postWidget(
                                  postId: data['postId'],
                                  time: data['time'],
                                  context: context,
                                  userId: data['ownerId'],
                                  text: data['text'],
                                  mediaUrl: data['media_url'],
                                  deviceBrand: data['device_brand'],
                                )
                          : Container(),
                    );
                  }).toList(),
                ),
              ),
      );
    });
  }

  desktopBody() {
    return Consumer6<AuthServices, QueryPostDataClass, SkeletonLoading,
            PostsWidget, ReportBlockAndSuggestionsServices, HashtagServices>(
        builder: (context, authServices, queryPostDataClass, skeletonLoading,
            postsWidget, reportServices, hashtagServices, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor:
              Provider.of<ThemeServices>(context, listen: false).appBarColor,
          leading: IconButton(
            onPressed: () {
              Provider.of<SettingsAndMoreWidgets>(context, listen: false)
                  .moreWidget(
                context: context,
                toSettings: () {
                  Navigator.pop(context);
                  context.pushNamed(RouteConstants.settings);
                },
                toTheme: () {
                  Navigator.pop(context);
                  context.pushNamed(RouteConstants.theme);
                },
              );
            },
            icon: Icon(
              Icons.menu,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          title: Provider.of<BasicCommonWidgets>(context, listen: false)
              .texridLogo(context: context, size: 35.0),
          centerTitle: true,
          actions: [
            authServices.getFinalUid != null
                ? StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(Provider.of<AuthServices>(context, listen: false)
                            .getFinalUid)
                        .collection('joined_posts')
                        .snapshots(),
                    builder: (context, snapshot) {
                      int unreadPostMessageCount = 0;
                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          if (DateTime.fromMicrosecondsSinceEpoch(
                                  doc['last_interaction']
                                      .microsecondsSinceEpoch)
                              .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                                  doc['my_last_interaction']
                                      .microsecondsSinceEpoch))) {
                            unreadPostMessageCount++;
                          }
                        }
                      }

                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            context.pushNamed(RouteConstants.joinedPosts);
                          },
                          child: unreadPostMessageCount > 0
                              ? Center(
                                  child: Badge(
                                    label: Text(
                                      unreadPostMessageCount < 99
                                          ? unreadPostMessageCount.toString()
                                          : "99+",
                                      style: TextStyle(
                                        color: Provider.of<ThemeServices>(
                                                context,
                                                listen: false)
                                            .textColor,
                                      ),
                                    ),
                                    backgroundColor: Provider.of<ThemeServices>(
                                            context,
                                            listen: false)
                                        .backgroundColor,
                                    child: Icon(
                                      Icons.question_answer_outlined,
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .textColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.question_answer_outlined,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                        ),
                      );
                    })
                : Container(),
            const SizedBox(width: 20.0),
            authServices.getFinalUid != null
                ? StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(Provider.of<AuthServices>(context, listen: false)
                            .getFinalUid)
                        .collection('conversations')
                        .snapshots(),
                    builder: (context, snapshot) {
                      int unreadMessageCount = 0;
                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          if (DateTime.fromMicrosecondsSinceEpoch(
                                  doc['last_interaction']
                                      .microsecondsSinceEpoch)
                              .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                                  doc['my_last_interaction']
                                      .microsecondsSinceEpoch))) {
                            if (doc['isDeleted'] == false) {
                              unreadMessageCount++;
                            }
                          }
                        }
                      }

                      return MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: GestureDetector(
                          onTap: () {
                            context.pushNamed(RouteConstants.chats);
                          },
                          child: unreadMessageCount > 0
                              ? Center(
                                  child: Badge(
                                    label: Text(
                                      unreadMessageCount < 99
                                          ? unreadMessageCount.toString()
                                          : "99+",
                                      style: TextStyle(
                                        color: Provider.of<ThemeServices>(
                                                context,
                                                listen: false)
                                            .textColor,
                                      ),
                                    ),
                                    backgroundColor: Provider.of<ThemeServices>(
                                            context,
                                            listen: false)
                                        .backgroundColor,
                                    child: Icon(
                                      Icons.messenger_outline_outlined,
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .textColor,
                                    ),
                                  ),
                                )
                              : Icon(
                                  Icons.messenger_outline_outlined,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                ),
                        ),
                      );
                    })
                : MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: TextButton(
                      onPressed: () {
                        context.pushNamed(RouteConstants.login);
                      },
                      child: Text(
                        "Sign In",
                        style: TextStyle(
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                          fontSize: 18.0,
                        ),
                      ),
                    ),
                  ),
            const SizedBox(width: 20.0),
          ],
        ),
        body: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              flex: 1,
              child: hashtagServices.trendingHashtagsList == null
                  ? Column(
                      children: [
                        const SizedBox(height: 20.0),
                        Row(
                          children: [
                            const SizedBox(width: 20.0),
                            Text(
                              "Trending",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 30.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Expanded(
                          child:
                              skeletonLoading.hashtagsLoading(context: context),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        const SizedBox(height: 20.0),
                        Row(
                          children: [
                            const SizedBox(width: 20.0),
                            Text(
                              "Trending",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                                fontWeight: FontWeight.w900,
                                fontSize: 30.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Expanded(
                          child: ListView.builder(
                            itemCount:
                                hashtagServices.trendingHashtagsList!.length,
                            itemBuilder: (context, index) {
                              return Provider.of<HashtagWidgets>(context,
                                      listen: false)
                                  .hashtagsWidget(
                                      hashtag: hashtagServices
                                          .trendingHashtagsList![index],
                                      toHashtagPage: () {
                                        context.pushNamed(
                                            RouteConstants.hashtag,
                                            params: {
                                              'hashtag': hashtagServices
                                                  .trendingHashtagsList![index],
                                            });
                                      },
                                      context: context);
                            },
                          ),
                        ),
                      ],
                    ),
            ),
            Container(
              width: 1,
              height: MediaQuery.of(context).size.height,
              //color: Colors.grey,
            ),
            Expanded(
              flex: 2,
              child: queryPostDataClass.getFeedsPostSnapshotData == null
                  ? skeletonLoading.postLoading()
                  : RefreshIndicator(
                      onRefresh: refresh,
                      child: ListView(
                        shrinkWrap: true,
                        children: queryPostDataClass
                            .getFeedsPostSnapshotData!.docs
                            .map((DocumentSnapshot document) {
                          Map<String, dynamic> data =
                              document.data()! as Map<String, dynamic>;
                          return Padding(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16.0),
                            child: data['postExist'] == true
                                ? reportServices.getReportedPostList
                                            .contains(data['postId']) ||
                                        queryPostDataClass.getDeletedPostList
                                            .contains(data['postId']) ||
                                        reportServices.getBlockedByUserList
                                            .contains(data['ownerId']) ||
                                        reportServices.getBlockedUserList
                                            .contains(data['ownerId'])
                                    ? Container()
                                    : postsWidget.postWidget(
                                        postId: data['postId'],
                                        time: data['time'],
                                        context: context,
                                        userId: data['ownerId'],
                                        text: data['text'],
                                        mediaUrl: data['media_url'],
                                        deviceBrand: data['device_brand'],
                                      )
                                : Container(),
                          );
                        }).toList(),
                      ),
                    ),
            ),
            Container(
              width: 1,
              height: MediaQuery.of(context).size.height,
              //color: Colors.grey,
            ),
            Expanded(
              flex: 1,
              child: queryPostDataClass.getProfilesSnapshotData == null
                  ? ListView(
                      children: [
                        const SizedBox(height: 20.0),
                        Row(
                          children: [
                            const SizedBox(width: 20.0),
                            Text(
                              "Suggested profiles",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 20.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                        skeletonLoading.profileDetLoading(context: context),
                      ],
                    )
                  : RefreshIndicator(
                      onRefresh: refresh,
                      child: Column(
                        children: [
                          const SizedBox(height: 20.0),
                          Row(
                            children: [
                              const SizedBox(width: 20.0),
                              Text(
                                "Suggested profiles",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 20.0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20.0),
                          Expanded(
                            child: ListView(
                              shrinkWrap: true,
                              children: queryPostDataClass
                                  .getProfilesSnapshotData!.docs
                                  .map((DocumentSnapshot document) {
                                Map<String, dynamic> data =
                                    document.data()! as Map<String, dynamic>;
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0),
                                  child: reportServices.getBlockedByUserList
                                              .contains(data['ownerId']) ||
                                          reportServices.getBlockedUserList
                                              .contains(data['ownerId'])
                                      ? Container()
                                      : Provider.of<ProfileWidgets>(context,
                                              listen: false)
                                          .recommendedProfile(
                                          context: context,
                                          url: data["profilePic"],
                                          name: data["name"],
                                          username: data["username"],
                                          authenticated: data["authenticated"],
                                          verified: data["verified"],
                                          toProfile: () {
                                            context.pushNamed(
                                                RouteConstants.profile,
                                                params: {
                                                  'username': data["username"]
                                                      .toString()
                                                      .trim(),
                                                });
                                          },
                                        ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      );
    });
  }
}
