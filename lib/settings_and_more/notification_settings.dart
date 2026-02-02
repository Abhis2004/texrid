import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';

class NotificationSettingsClass extends StatefulWidget {
  const NotificationSettingsClass({Key? key}) : super(key: key);

  @override
  _NotificationSettingsClassState createState() =>
      _NotificationSettingsClassState();
}

class _NotificationSettingsClassState extends State<NotificationSettingsClass> {
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthServices>(
      builder: (context, authServices, child) {
        return authServices.finalUid == null
            ? Scaffold(
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Center(
                  child: SingleChildScrollView(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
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
      },
    );
  }

  mobileBody() {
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
          'Notification settings',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: body(),
      ),
    );
  }

  desktopBody() {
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
          'Notification settings',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.5,
          child: body(),
        ),
      ),
    );
  }

  body() {
    return StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Something went wrong',
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 25.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  ListTile(
                    leading: Text(
                      "Follow notification",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: Text(
                      "Loading...",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Text(
                      "New post notification",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: Text(
                      "Loading...",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Text(
                      "post mention notification",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: Text(
                      "Loading...",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Text(
                      "Post chat join notification",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: Text(
                      "Loading...",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Text(
                      "Request to join private post chat",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    trailing: Text(
                      "Loading...",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;

          return SingleChildScrollView(
            child: Column(
              children: [
                ListTile(
                  leading: Text(
                    "Follow notification",
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Switch(
                      activeColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      activeTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveThumbColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .textColor,
                      value: data["followNotification"] == false ? false : true,
                      onChanged: (bool value) async {
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "followNotification": !data["followNotification"],
                        });
                      }),
                ),
                ListTile(
                  leading: Text(
                    "New post notification",
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Switch(
                      activeColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      activeTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveThumbColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .textColor,
                      value: data["newPostByFollowingNotification"] == false
                          ? false
                          : true,
                      onChanged: (bool value) async {
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "newPostByFollowingNotification":
                              !data["newPostByFollowingNotification"],
                        });
                      }),
                ),
                ListTile(
                  leading: Text(
                    "post mention notification",
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Switch(
                      activeColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      activeTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveThumbColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .textColor,
                      value: data["postMentionNotification"] == false
                          ? false
                          : true,
                      onChanged: (bool value) async {
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "postMentionNotification":
                              !data["postMentionNotification"],
                        });
                      }),
                ),
                ListTile(
                  leading: Text(
                    "Post chat join notification",
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Switch(
                      activeColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      activeTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveThumbColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .textColor,
                      value: data["joinedPostChatNotification"] == false
                          ? false
                          : true,
                      onChanged: (bool value) async {
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "joinedPostChatNotification":
                              !data["joinedPostChatNotification"],
                        });
                      }),
                ),
                ListTile(
                  leading: Text(
                    "Request to join private post chat",
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  trailing: Switch(
                      activeColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      activeTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveThumbColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                      inactiveTrackColor:
                          Provider.of<ThemeServices>(context, listen: false)
                              .textColor,
                      value: data["requestToJoinPrivatePostChatNotification"] ==
                              false
                          ? false
                          : true,
                      onChanged: (bool value) async {
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "requestToJoinPrivatePostChatNotification":
                              !data["requestToJoinPrivatePostChatNotification"],
                        });
                      }),
                ),
              ],
            ),
          );
        });
  }
}
