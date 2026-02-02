import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../posts/posts_widget.dart';
import '../posts/query_post_data.dart';
import '../report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import '../widgets/skeleton_loading.dart';
import '../theme/theme_services.dart';

class LinkPostDetail extends StatefulWidget {
  final String id;
  const LinkPostDetail({Key? key, required this.id}) : super(key: key);

  @override
  _LinkPostDetailState createState() => _LinkPostDetailState();
}

class _LinkPostDetailState extends State<LinkPostDetail> {
  @override
  void initState() {
    // FirebaseFirestore.instance
    //     .collection('all_posts')
    //     .where('postId', isEqualTo: widget.id)
    //     .get()
    //     .then((doc) {
    //   if (doc.docs.isEmpty) {
    //     context.pushNamed(RouteConstants.pageNotFound);
    //   }
    // });
    Provider.of<QueryPostDataClass>(context, listen: false)
        .queryLinkPostData(postId: widget.id);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileBody: mobileBody(),
      desktopBody: desktopBody(),
    );
  }

  mobileBody() {
    return Consumer4<QueryPostDataClass, PostsWidget, SkeletonLoading,
        ReportBlockAndSuggestionsServices>(
      builder: (context, queryPostDataClass, postsWidget, skeletonLoading,
          reportServices, _) {
        return Scaffold(
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .backgroundColor,
          appBar: AppBar(
            iconTheme: IconThemeData(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            centerTitle: false,
            automaticallyImplyLeading: kIsWeb ? false : true,
            backgroundColor:
                Provider.of<ThemeServices>(context, listen: false).appBarColor,
            title: Text(
              "Post detail",
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
                overflow: TextOverflow.ellipsis,
                fontSize: 25.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: queryPostDataClass.getLinkPostSnapshotData == null
              ? skeletonLoading.postLoading()
              : queryPostDataClass.getIsDocEmpty == true
                  ? Container(
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .errorScreen(
                              context: context, error: "Can't find the post."),
                    )
                  : ListView(
                      shrinkWrap: true,
                      children: queryPostDataClass.getLinkPostSnapshotData!.docs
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
                                  ? Container(
                                      child: Provider.of<BasicCommonWidgets>(
                                              context,
                                              listen: false)
                                          .errorScreen(
                                              context: context,
                                              error: "Can't find the post."),
                                    )
                                  : postsWidget.postWidget(
                                      time: data['time'],
                                      context: context,
                                      userId: data['ownerId'],
                                      text: data['text'],
                               
                                      mediaUrl: data['media_url'],
                                      deviceBrand: data['device_brand'],
                                      postId: data['postId'],
                                    )
                              : Container(
                                  child: Provider.of<BasicCommonWidgets>(
                                          context,
                                          listen: false)
                                      .errorScreen(
                                          context: context,
                                          error: "User deleted the post."),
                                ),
                        );
                      }).toList(),
                    ),
        );
      },
    );
  }

  desktopBody() {
    return Consumer4<QueryPostDataClass, PostsWidget, SkeletonLoading,
        ReportBlockAndSuggestionsServices>(
      builder: (context, queryPostDataClass, postsWidget, skeletonLoading,
          reportServices, _) {
        return Scaffold(
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .backgroundColor,
          appBar: AppBar(
            iconTheme: IconThemeData(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            centerTitle: true,
            automaticallyImplyLeading: kIsWeb ? false : true,
            backgroundColor:
                Provider.of<ThemeServices>(context, listen: false).appBarColor,
            title: Text(
              "Post detail",
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
                overflow: TextOverflow.ellipsis,
                fontSize: 25.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          body: Center(
            child: Container(
              width: MediaQuery.of(context).size.width * 0.5,
              child: queryPostDataClass.getLinkPostSnapshotData == null
                  ? skeletonLoading.postLoading()
                  : ListView(
                      shrinkWrap: true,
                      children: queryPostDataClass.getLinkPostSnapshotData!.docs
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
                                  ? Container(
                                      child: Provider.of<BasicCommonWidgets>(
                                              context,
                                              listen: false)
                                          .errorScreen(
                                              context: context,
                                              error: "Can't find the post."),
                                    )
                                  : postsWidget.postWidget(
                                      time: data['time'],
                                      context: context,
                                      userId: data['ownerId'],
                                      text: data['text'],
                                
                                      mediaUrl: data['media_url'],
                                      deviceBrand: data['device_brand'],
                                      postId: data['postId'],
                                    )
                              : Container(
                                  child: Provider.of<BasicCommonWidgets>(
                                          context,
                                          listen: false)
                                      .errorScreen(
                                          context: context,
                                          error: "User deleted the post."),
                                ),
                        );
                      }).toList(),
                    ),
            ),
          ),
        );
      },
    );
  }
}
