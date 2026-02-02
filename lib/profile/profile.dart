import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/profile/profile_services.dart';
import 'package:texrid/profile/profile_widgets.dart';
import 'package:readmore/readmore.dart';
import '../posts/posts_widget.dart';
import '../posts/query_post_data.dart';
import '../report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import '../services/basic_common_services.dart';

class Profile extends StatefulWidget {
  final String username;
  const Profile({Key? key, required this.username}) : super(key: key);

  @override
  _ProfileState createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String? uid;
  String? name;
  String? username;

  @override
  Widget build(BuildContext context) {
    return Consumer<ReportBlockAndSuggestionsServices>(
        builder: (context, reportBlockAndSuggestionsServices, _) {
      return FutureBuilder<QuerySnapshot>(
          future: FirebaseFirestore.instance
              .collection('users')
              .where('username', isEqualTo: widget.username)
              .limit(1)
              .get(),
          builder: (context, snapshot) {
            // Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
            //     .getBBlist(context: context);
            // Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
            //     .getBUList(context: context);
            if (snapshot.hasError) {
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
                  title: Text(
                    '@${widget.username}',
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontSize: 20.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .errorScreen(
                  error: "Something went wrong..",
                  context: context,
                ),
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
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
                  title: Text(
                    '@${widget.username}',
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontSize: 20.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .loadinganimation(context),
              );
            }

            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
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
                  title: Text(
                    '@${widget.username}',
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontSize: 20.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .errorScreen(
                  error: "No user found.",
                  context: context,
                ),
              );
            }

            final querySnapshot = snapshot.data;
            final doc = querySnapshot!.docs.first;

            uid = doc['profileId'];
            name = doc['name'];
            username = doc['username'];

            if (reportBlockAndSuggestionsServices.getBlockedByUserList
                    .contains(doc['profileId']) ||
                reportBlockAndSuggestionsServices.getBlockedUserList
                    .contains(doc['profileId'])) {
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
                  title: Text(
                    '@${widget.username}',
                    style: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                      fontSize: 20.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .alertScreen(
                        context: context, text: "Can't access this profile."),
              );
            }

            return ResponsiveLayout(
              mobileBody: mobileBody(),
              desktopBody: desktopBody(),
            );
          });
    });

    // return Provider.of<ProfileServices>(context, listen: false).getUid == null
    // ? Scaffold(
    //     appBar: AppBar(
    //       iconTheme: IconThemeData(
    //         color: Provider.of<ThemeServices>(context, listen: false)
    //             .textColor,
    //       ),
    //       automaticallyImplyLeading: kIsWeb ? false : true,
    //       backgroundColor:
    //           Provider.of<ThemeServices>(context, listen: false)
    //               .appBarColor,
    //       title: Text(
    //         '@${widget.username}',
    //         style: TextStyle(
    //           color: Provider.of<ThemeServices>(context, listen: false)
    //               .textColor,
    //           fontSize: 20.0,
    //           fontWeight: FontWeight.w700,
    //         ),
    //       ),
    //     ),
    //     backgroundColor: Provider.of<ThemeServices>(context, listen: false)
    //         .backgroundColor,
    //     body: Provider.of<BasicCommonWidgets>(context, listen: false)
    //         .loadinganimation(context),
    //   )
    // : ResponsiveLayout(
    //     mobileBody: mobileBody(),
    //     desktopBody: desktopBody(),
    //   );
  }

  mobileBody() {
    Provider.of<ProfileServices>(context, listen: false)
        .checkIfFollowing(context: context, uid: uid!);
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
        title: Text(
          '@${widget.username}',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 20.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Provider.of<ProfileWidgets>(context, listen: false).moreOption(
                  context: context, uid: uid!, name: name, username: username);
            },
            icon: Icon(
              Icons.more_vert,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            profilePart(),
            postBody(),
          ],
        ),
      ),
    );
  }

  profilePart() {
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(uid)
          //    .doc(Provider.of<ProfileServices>(context, listen: false).getUid)
          .snapshots(),
      builder:
          (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.hasError) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .errorAlert(
            context: context,
            error: 'Something went wrong',
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          // return Provider.of<BasicCommonWidgets>(context, listen: false)
          //     .loadinganimation(context);
          return Container();
        }

        Map<String, dynamic> data =
            snapshot.data!.data() as Map<String, dynamic>;

        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .profilePicWidgetWithoutImageView(
                      context: context,
                      url: data["profilePic"],
                      radius: 40.0,
                      authenticated: data["authenticated"],
                      verified: data["verified"],
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Column(
                    children: [
                      Container(
                        child:
                            Provider.of<ProfileWidgets>(context, listen: false)
                                .followUnfollowButton(
                          token: data["token"],
                          uid: uid!,
                          followNotification: data["followNotification"],
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Container(
                        child:
                            Provider.of<ProfileWidgets>(context, listen: false)
                                .messageButton(
                          context: context,
                          id: uid!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10.0),
              Text(
                data["name"],
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    Provider.of<BasicCommonServices>(context, listen: false)
                        .launchUrls(
                      link: data["link"],
                    );
                  },
                  child: ReadMoreText(
                    data["link"],
                    trimMode: TrimMode.Line,
                    trimCollapsedText: ' read more',
                    moreStyle: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .indicatorColor,
                    ),
                    trimExpandedText: ' read less',
                    lessStyle: TextStyle(
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .indicatorColor,
                    ),
                    trimLines: 4,
                    style: const TextStyle(
                      color: Colors.blue,
                    ),
                  ),
                ),
              ),
              ReadMoreText(
                data["bio"],
                trimMode: TrimMode.Line,
                trimCollapsedText: ' read more',
                moreStyle: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                ),
                trimExpandedText: ' read less',
                lessStyle: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                ),
                trimLines: 4,
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              Container(
                child: Provider.of<ProfileWidgets>(context, listen: false)
                    .profileFFPNumbers(
                  context: context,
                  username: widget.username,
                  uid: uid!,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  postBody() {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("users")
            .doc(uid)
            //  .doc(Provider.of<ProfileServices>(context, listen: false).getUid)
            .collection("user_posts")
            // .where("postExist", isEqualTo: true)
            .orderBy('time', descending: true)
            .snapshots(),
        builder: ((context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            // return Provider.of<BasicCommonWidgets>(context, listen: false)
            //     .loadinganimation(context);
            return Container();
          }
          if (snapshot.hasError) {
            Container(
              child: Provider.of<BasicCommonWidgets>(context, listen: false)
                  .errorScreen(
                      context: context, error: "Something went wrong."),
            );
          }

          // if (Provider.of<ReportBlockAndSuggestionsServices>(context,
          //         listen: false)
          //     .getBlockedUserList
          //     .contains(
          //         //  Provider.of<ProfileServices>(context, listen: false).getUid
          //         uid)) {
          //   return Provider.of<BasicCommonWidgets>(context, listen: false)
          //       .alertScreen(
          //           context: context, text: "Can't access this profile.");
          // }

          // if (Provider.of<ReportBlockAndSuggestionsServices>(context,
          //         listen: false)
          //     .getBlockedByUserList
          //     .contains(
          //         //   Provider.of<ProfileServices>(context, listen: false).getUid
          //         uid)) {
          //   return Provider.of<BasicCommonWidgets>(context, listen: false)
          //       .alertScreen(
          //           context: context, text: "Can't access this profile.");
          // }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Provider.of<BasicCommonWidgets>(context, listen: false)
                .nothingHere(
              message: "No post to show.",
              context: context,
            );
          }

          return Consumer2<ReportBlockAndSuggestionsServices,
                  QueryPostDataClass>(
              builder: (context, reportServices, queryPostDataClass, _) {
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (BuildContext context, int index) {
                return snapshot.data!.docs[index].data()['postExist'] == true
                    ? reportServices.getReportedPostList.contains(
                                snapshot.data!.docs[index].data()['postId']) ||
                            queryPostDataClass.getDeletedPostList.contains(
                                snapshot.data!.docs[index].data()['postId']) ||
                            reportServices.getBlockedByUserList.contains(
                                snapshot.data!.docs[index].data()['ownerId']) ||
                            reportServices.getBlockedUserList.contains(
                                snapshot.data!.docs[index].data()['ownerId'])
                        ? Container()
                        : Provider.of<PostsWidget>(context, listen: false)
                            .postWidget(
                            context: context,
                            time: snapshot.data!.docs[index].data()['time'],
                            userId:
                                snapshot.data!.docs[index].data()['ownerId'],
                            text: snapshot.data!.docs[index].data()['text'],
                       
                            mediaUrl:
                                snapshot.data!.docs[index].data()['media_url'],
                            deviceBrand: snapshot.data!.docs[index]
                                .data()['device_brand'],
                            postId: snapshot.data!.docs[index].data()['postId'],
                          )
                    : Container();
              },
            );
          });
        }),
      ),
    );
  }

  desktopBody() {
    Provider.of<ProfileServices>(context, listen: false)
        .checkIfFollowing(context: context, uid: uid!);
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
        title: Text(
          '@${widget.username}',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 20.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              Provider.of<ProfileWidgets>(context, listen: false).moreOption(
                  context: context, uid: uid!, name: name, username: username);
            },
            icon: Icon(
              Icons.more_vert,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
        ],
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Expanded(
            flex: 1,
            child: profilePart(),
          ),
          Container(
            height: MediaQuery.of(context).size.height,
            width: 1.0,
            color: Provider.of<ThemeServices>(context, listen: false)
                .indicatorColor,
          ),
          Expanded(
            flex: 1,
            child: SingleChildScrollView(
              child: postBody(),
            ),
          ),
        ],
      ),
    );
  }
}
