// ignore_for_file: unused_local_variable

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/chat/private_chat_services.dart';
import 'package:texrid/dynamic_link/dymaic_links_services.dart';
import 'package:texrid/profile/profile_services.dart';
import 'package:texrid/report_block_and_suggestions/report_block_and_suggestions_widget.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../theme/theme_services.dart';
import '../widgets/buttons.dart';

class ProfileWidgets with ChangeNotifier {
  recommendedProfile({
    required BuildContext context,
    required url,
    required name,
    required username,
    required authenticated,
    required verified,
    required toProfile,
  }) {
    return ListTile(
      onTap: toProfile,
      leading: Provider.of<BasicCommonWidgets>(context, listen: false)
          .profilePicWidget(
        context: context,
        url: url,
        radius: 25.0,
        toProfile: () {},
        showButton: false,
        authenticated: authenticated,
        verified: verified,
      ),
      title: Text(
        name,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
          fontWeight: FontWeight.w700,
          fontSize: 16.0,
        ),
      ),
      subtitle: Text(
        "@$username",
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontSize: 16.0,
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
      ),
    );
  }

  followUnfollowButton({
    required token,
    required String uid,
    required bool followNotification,
  }) {
    return Consumer<ProfileServices>(
      builder: (context, profileServices, _) {
        return Provider.of<Buttons>(context, listen: false).button3(
          context: context,
          onTap: () {
            if (Provider.of<AuthServices>(context, listen: false).getFinalUid ==
                null) {
              context.pushNamed(RouteConstants.login);
            } else if (Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid ==
                uid) {
              context.pushNamed(RouteConstants.editProfile);
            } else if (profileServices.getFollowed == true) {
              Provider.of<ProfileServices>(context, listen: false)
                  .unfollow(context: context, uid: uid);
            } else if (profileServices.getFollowed == false) {
              Provider.of<ProfileServices>(context, listen: false).follow(
                context: context,
                token: token,
                uid: uid,
                followNotification: followNotification,
              );
            }
          },
          text: Provider.of<AuthServices>(context, listen: false).getFinalUid ==
                  null
              ? "Sign in"
              : Provider.of<AuthServices>(context, listen: false).getFinalUid ==
                      uid
                  ? "Edit profile"
                  : profileServices.getFollowed == true
                      ? "Unfollow"
                      : profileServices.getFollowed == false
                          ? "Follow"
                          : "Loading...",
        );
      },
    );
  }

  messageButton({
    required BuildContext context,
    required String id,
  }) {
    return Provider.of<AuthServices>(context, listen: false).getFinalUid ==
                null ||
            Provider.of<AuthServices>(context, listen: false).getFinalUid == id
        ? Container()
        : Provider.of<Buttons>(context, listen: false).button3(
            context: context,
            onTap: () {
              Provider.of<PrivateChatServices>(context, listen: false)
                  .toPrivateChat(
                context: context,
                uid: id,
              );
            },
            text: "Message",
          );
  }

  profileFFPNumbers({
    required BuildContext context,
    required username,
    required String uid,
  }) {
    return Column(
      children: [
        Divider(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          thickness: 2,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  if (username ==
                      Provider.of<AuthServices>(context, listen: false)
                          .getUsername) {
                    context.pushNamed(
                      RouteConstants.followings,
                      params: {
                        'username': username,
                      },
                    );
                  } else {
                    Provider.of<BasicCommonWidgets>(context, listen: false)
                        .errorAlert(
                      context: context,
                      error: "Cannot access followings.",
                    );
                  }
                },
                child: Column(
                  children: [
                    StreamBuilder(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            // .doc(Provider.of<ProfileServices>(context,
                            //         listen: false)
                            //     .getUid)
                            .collection('user_followings')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int count = 0;
                          if (snapshot.hasData) {
                            for (var doc in snapshot.data!.docs) {
                              count++;
                            }
                          }

                          return Text(
                            count.toString(),
                            style: TextStyle(
                              color: Provider.of<ThemeServices>(context,
                                      listen: false)
                                  .textColor,
                            ),
                          );
                        }),
                    Text(
                      "Following",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                onTap: () {
                  if (username ==
                      Provider.of<AuthServices>(context, listen: false)
                          .getUsername) {
                    context.pushNamed(
                      RouteConstants.followers,
                      params: {
                        'username': username,
                      },
                    );
                  } else {
                    Provider.of<BasicCommonWidgets>(context, listen: false)
                        .errorAlert(
                      context: context,
                      error: "Cannot access followers.",
                    );
                  }
                },
                child: Column(
                  children: [
                    StreamBuilder(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .doc(uid)
                            // .doc(Provider.of<ProfileServices>(context,
                            //         listen: false)
                            //     .getUid)
                            .collection('user_followers')
                            .snapshots(),
                        builder: (context, snapshot) {
                          int count = 0;
                          if (snapshot.hasData) {
                            for (var doc in snapshot.data!.docs) {
                              count++;
                            }
                          }

                          return Text(
                            count.toString(),
                            style: TextStyle(
                              color: Provider.of<ThemeServices>(context,
                                      listen: false)
                                  .textColor,
                            ),
                          );
                        }),
                    Text(
                      "Follower",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Column(
              children: [
                StreamBuilder(
                    stream: FirebaseFirestore.instance
                        .collection('users')
                        .doc(uid)
                        // .doc(
                        //     Provider.of<ProfileServices>(context, listen: false)
                        //         .getUid)
                        .collection('user_posts')
                        .where("postExist", isEqualTo: true)
                        .snapshots(),
                    builder: (context, snapshot) {
                      int count = 0;
                      if (snapshot.hasData) {
                        for (var doc in snapshot.data!.docs) {
                          count++;
                        }
                      }

                      return Text(
                        count.toString(),
                        style: TextStyle(
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                        ),
                      );
                    }),
                Text(
                  "Post",
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        Divider(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          thickness: 2,
        ),
      ],
    );
  }

  moreOption({
    required BuildContext context,
    required String uid,
    required name,
    required username,
  }) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/share.json",
            name: "Share profile",
            onTap: () {
              Provider.of<DynamicLinkServices>(context, listen: false)
                  .buildProfileDynamicLink(
                context: context,
                name: name,
                username: username,
              );
            },
            context: context,
          ),
        ),
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid &&
                Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                    null
            ? Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/blocked.json",
                  name: "Block",
                  onTap: () {
                    Navigator.pop(context);
                    Provider.of<ReportBlockAndSuggestionsServices>(context,
                            listen: false)
                        .block(
                      context: context,
                      uid: uid,
                    );
                  },
                  context: context,
                ),
              )
            : Container(),
        Provider.of<AuthServices>(context, listen: false).getFinalUid != uid &&
                Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                    null
            ? Container(
                child: Provider.of<Buttons>(context, listen: false)
                    .animationButton(
                  path: "animations/report.json",
                  name: "Report & Block",
                  onTap: () {
                    Provider.of<ReportBlockAndSuggestionWidget>(context,
                            listen: false)
                        .profileReport(
                      context: context,
                      uid: uid,
                    );
                  },
                  context: context,
                ),
              )
            : Container(),
      ],
    );
  }

  // profileAndOptions({
  //   required BuildContext context,
  //   required url,
  //   required authenticated,
  //   required verified,
  // }) {
  //   return Row(
  //     children: [
  //       Provider.of<BasicCommonWidgets>(context, listen: false)
  //           .profilePicWidget2(
  //         context: context,
  //         url: url,
  //         radius: 40.0,
  //         authenticated: authenticated,
  //         verified: verified,
  //       ),
  //       const SizedBox(width: 20.0),
  //       Column(
  //         children: [
  //           Provider.of<Buttons>(context, listen: false).followUnfollowButton(
  //             context: context,
  //             onTap: () {
  //               Provider.of<ProfileServices>(context, listen: false).followed =
  //                   true;
  //               notifyListeners();
  //             },
  //           ),
  //           Provider.of<Buttons>(context, listen: false).followUnfollowButton(
  //             context: context,
  //             onTap: () {
  //               Provider.of<ProfileServices>(context, listen: false).followed =
  //                   false;
  //               notifyListeners();
  //             },
  //           ),
  //         ],
  //       ),
  //     ],
  //   );
  // }
}
