import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/posts/posts_widget.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import '../theme/theme_services.dart';
import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../widgets/basic_common_widgets.dart';

class ReportedPosts extends StatefulWidget {
  const ReportedPosts({Key? key}) : super(key: key);

  @override
  _ReportedPostsState createState() => _ReportedPostsState();
}

class _ReportedPostsState extends State<ReportedPosts> {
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
        title: Text(
          'Reported posts',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: body(),
        ),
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
        title: Text(
          'Reported posts',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: Container(
          width: MediaQuery.of(context).size.width * 0.4,
          child: body(),
        ),
      ),
    );
  }

  StreamBuilder<QuerySnapshot<Map<String, dynamic>>> body() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<AuthServices>(context).getFinalUid)
          .collection("user_reported_posts")
          .orderBy('time', descending: true)
          .snapshots(),
      builder: (BuildContext context,
          AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Provider.of<SkeletonLoading>(context, listen: false)
              .reportedPostLoading(context: context);
        }

        if (snapshot.hasError) {
          Container(
            child: Provider.of<BasicCommonWidgets>(context, listen: false)
                .errorScreen(context: context, error: "Something went wrong."),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .nothingHere(
            message: "There are no reported posts.",
            context: context,
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (BuildContext context, int index) {
            return Provider.of<PostsWidget>(context, listen: false)
                .reportedPostWidget(
              context: context,
              id: snapshot.data!.docs[index].data()['reported_post_id'],
              reason: snapshot.data!.docs[index].data()['reason'],
            );
          },
        );
      },
    );
  }
}
