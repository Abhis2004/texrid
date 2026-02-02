// ignore_for_file: unused_local_variable

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/posts/posts_widget.dart';
import 'package:texrid/posts/query_post_data.dart';
import 'package:texrid/widgets/skeleton_loading.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';

class JoinedPosts extends StatefulWidget {
  const JoinedPosts({Key? key}) : super(key: key);

  @override
  _JoinedPostsState createState() => _JoinedPostsState();
}

class _JoinedPostsState extends State<JoinedPosts> {
  @override
  void initState() {
    Provider.of<QueryPostDataClass>(context, listen: false)
        .queryJoinedPostData(context: context);
    super.initState();
  }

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

  Future<void> refresh() {
    return Provider.of<QueryPostDataClass>(context, listen: false)
        .queryJoinedPostData(context: context);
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
          'Joined posts',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Container(
            child: requests(),
          ),
          const SizedBox(width: 20.0),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0),
        child: body(),
      ),
    );
  }

  requests() {
    return Provider.of<AuthServices>(context, listen: false).getFinalUid != null
        ? StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('post_chat_join_requests')
                .snapshots(),
            builder: (context, snapshot) {
              int requestCount = 0;
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  requestCount++;
                }
              }

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    context.pushNamed(RouteConstants.joinedPosts);
                  },
                  child: requestCount > 0
                      ? Center(
                          child: Badge(
                            label: Text(
                              requestCount < 99
                                  ? requestCount.toString()
                                  : "99+",
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                              ),
                            ),
                            backgroundColor: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .backgroundColor,
                            child: TextButton(
                              onPressed: () {
                                context.pushNamed(
                                    RouteConstants.postChatJoinRequest);
                              },
                              child: Text(
                                'requests',
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        )
                      : TextButton(
                          onPressed: () {
                            context
                                .pushNamed(RouteConstants.postChatJoinRequest);
                          },
                          child: Text(
                            'requests',
                            style: TextStyle(
                              color: Provider.of<ThemeServices>(context,
                                      listen: false)
                                  .textColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ),
              );
            })
        : Container();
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
          'Joined posts',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          Container(
            child: requests(),
          ),
          const SizedBox(width: 20.0),
        ],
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
    return Consumer2<QueryPostDataClass, SkeletonLoading>(
        builder: (context, queryPostDataClass, skeletonLoading, _) {
      return queryPostDataClass.getJoinedPostSnapshotData == null
          ? skeletonLoading.postLoading()
          : RefreshIndicator(
              onRefresh: refresh,
              child: ListView(
                shrinkWrap: true,
                children: queryPostDataClass.getJoinedPostSnapshotData!.docs
                    .map((DocumentSnapshot document) {
                  Map<String, dynamic> data =
                      document.data()! as Map<String, dynamic>;
                  return Container(
                    child: Provider.of<PostsWidget>(context, listen: false)
                        .joinedPostWidget(
                      postId: data["post_id"],
                      myLastInteraction: data['my_last_interaction'],
                    ),
                  );
                }).toList(),
              ),
            );
    });
  }
}
