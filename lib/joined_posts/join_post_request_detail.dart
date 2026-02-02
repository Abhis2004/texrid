import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/joined_posts/join_post_request_widgets_and_services.dart';
import 'package:texrid/posts/posts_widget.dart';
import 'package:texrid/widgets/buttons.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';

class JoinPostRequestDetail extends StatefulWidget {
  final String id;
  const JoinPostRequestDetail({
    Key? key,
    required this.id,
  }) : super(key: key);

  @override
  _JoinPostRequestDetailState createState() => _JoinPostRequestDetailState();
}

class _JoinPostRequestDetailState extends State<JoinPostRequestDetail> {
  bool actionTaken = false;
  String name = "";
  String token = "";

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

  body() {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('post_chat_join_requests')
          .doc(widget.id)
          .get(),
      builder: ((context, snapshot) {
        if (snapshot.hasError) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .errorAlert(
            context: context,
            error: 'Something went wrong',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Provider.of<BasicCommonWidgets>(context, listen: false)
                .loadinganimation(context),
          );
        }

        Map<String, dynamic> data =
            snapshot.data!.data() as Map<String, dynamic>;
        if (data["ownerUid"] !=
            Provider.of<AuthServices>(context, listen: false).getFinalUid) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .alertScreen(
            context: context,
            text: "Can't access this page.",
          );
        }

        FirebaseFirestore.instance
            .collection("users")
            .doc(data["uid"])
            .get()
            .then((value) {
          token = value.data()!["token"];
        });

        return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('all_posts')
                .doc(data["postId"])
                .snapshots(),
            builder: ((context, postSnapshot) {
              if (postSnapshot.hasError) {
                return Provider.of<BasicCommonWidgets>(context, listen: false)
                    .errorAlert(
                  context: context,
                  error: 'Something went wrong',
                );
              }

              if (postSnapshot.connectionState == ConnectionState.waiting) {
                return Container();
              }

              Map<String, dynamic> doc =
                  postSnapshot.data!.data() as Map<String, dynamic>;

              if (doc["postExist"] == false) {
                return Provider.of<BasicCommonWidgets>(context, listen: false)
                    .alertScreen(
                        context: context, text: "The post was removed.");
              }

              return SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .profileDetWidget(
                        context: context,
                        userId: data["uid"],
                        trailing: null,
                      ),
                    ),
                    Divider(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .indicatorColor,
                    ),
                    StatefulBuilder(builder: (ctx, setState) {
                      return actionTaken == true
                          ? Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .button2(
                                context: context,
                                onTap: () {},
                                text: name,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.spaceAround,
                              children: [
                                Container(
                                  child: Provider.of<Buttons>(context,
                                          listen: false)
                                      .button2(
                                          context: context,
                                          onTap: () {
                                            setState(() {
                                              name = "Accepted";
                                              actionTaken = true;
                                            });
                                            Provider.of<JoinPostRequestWidgetsAndServices>(
                                                    context,
                                                    listen: false)
                                                .acceptRequest(
                                                    context: context,
                                                    uid: data["uid"],
                                                    postId: data["postId"],
                                                    requestId: widget.id,
                                                    token: token);
                                          },
                                          text: "Accept"),
                                ),
                                Container(
                                  child: Provider.of<Buttons>(context,
                                          listen: false)
                                      .button2(
                                          context: context,
                                          onTap: () {
                                            setState(() {
                                              name = "Declined";
                                              actionTaken = true;
                                            });
                                            Provider.of<JoinPostRequestWidgetsAndServices>(
                                                    context,
                                                    listen: false)
                                                .declineRequest(
                                              context: context,
                                              requestId: widget.id,
                                            );
                                          },
                                          text: "Decline"),
                                ),
                              ],
                            );
                    }),
                    Divider(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .indicatorColor,
                    ),
                    Container(
                      child: Provider.of<PostsWidget>(context, listen: false)
                          .postWidget(
                        time: doc["time"],
                        context: context,
                        userId: doc["ownerId"],
                        text: doc["text"],
                  
                        mediaUrl: doc["media_url"],
                        deviceBrand: doc["device_brand"],
                        postId: doc["postId"],
                      ),
                    ),
                  ],
                ),
              );
            }));
      }),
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
          'Join request',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0),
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
          'Join request',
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
}
