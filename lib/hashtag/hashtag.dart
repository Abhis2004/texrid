import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/posts/posts_widget.dart';
import 'package:texrid/posts/query_post_data.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import '../theme/theme_services.dart';

class Hashtag extends StatefulWidget {
  final String hashtag;
  const Hashtag({Key? key, required this.hashtag}) : super(key: key);

  @override
  _HashtagState createState() => _HashtagState();
}

class _HashtagState extends State<Hashtag> {
  @override
  void initState() {
    Provider.of<QueryPostDataClass>(context, listen: false)
        .queryHashtagData(hashtag: widget.hashtag);
    super.initState();
  }

  Future<void> refresh() {
    return Provider.of<QueryPostDataClass>(context, listen: false)
        .queryHashtagData(hashtag: widget.hashtag);
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
        mobileBody: mobileBody(), desktopBody: desktopBody());
  }

  mobileBody() {
    return Consumer4<QueryPostDataClass, PostsWidget, SkeletonLoading,
            ReportBlockAndSuggestionsServices>(
        builder: (context, queryPostDataClass, postsWidget, skeletonLoading,
            reportServices, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        appBar: AppBar(
          iconTheme: IconThemeData(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          centerTitle: false,
          automaticallyImplyLeading: kIsWeb ? false : true,
          backgroundColor:
              Provider.of<ThemeServices>(context, listen: false).appBarColor,
          title: Text(
            widget.hashtag,
            style: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              overflow: TextOverflow.ellipsis,
              fontSize: 25.0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: queryPostDataClass.getHashtagSnapshotData == null
            ? skeletonLoading.postLoading()
            : RefreshIndicator(
                onRefresh: refresh,
                child: body(
                  queryPostDataClass: queryPostDataClass,
                  reportServices: reportServices,
                  postsWidget: postsWidget,
                  context: context,
                ),
              ),
      );
    });
  }

  ListView body({
    required QueryPostDataClass queryPostDataClass,
    required ReportBlockAndSuggestionsServices reportServices,
    required PostsWidget postsWidget,
    required BuildContext context,
  }) {
    return ListView(
      shrinkWrap: true,
      children: queryPostDataClass.getHashtagSnapshotData!.docs
          .map((DocumentSnapshot document) {
        Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: data['postExist'] == true
              ? reportServices.getReportedPostList.contains(data['postId']) ||
                      queryPostDataClass.getDeletedPostList
                          .contains(data['postId']) ||
                      reportServices.getBlockedByUserList
                          .contains(data['ownerId']) ||
                      reportServices.getBlockedUserList
                          .contains(data['ownerId'])
                  ? Container()
                  : postsWidget.postWidget(
                      time: data['time'],
                      context: context,
                      userId: data['ownerId'],
                 
                      text: data['text'],
                 
                      mediaUrl: data['media_url'],
                      deviceBrand: data['device_brand'],
                
                      postId: data['postId'],
                    )
              : Container(),
        );
      }).toList(),
    );
  }

  desktopBody() {
    return Consumer4<QueryPostDataClass, PostsWidget, SkeletonLoading,
            ReportBlockAndSuggestionsServices>(
        builder: (context, queryPostDataClass, postsWidget, skeletonLoading,
            reportServices, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        appBar: AppBar(
          iconTheme: IconThemeData(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          centerTitle: true,
          automaticallyImplyLeading: kIsWeb ? false : true,
          backgroundColor:
              Provider.of<ThemeServices>(context, listen: false).appBarColor,
          title: Text(
            widget.hashtag,
            style: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              overflow: TextOverflow.ellipsis,
              fontSize: 25.0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: Center(
          child: SizedBox(
            width: MediaQuery.of(context).size.width * 0.5,
            child: queryPostDataClass.getHashtagSnapshotData == null
                ? skeletonLoading.postLoading()
                : body(
                    queryPostDataClass: queryPostDataClass,
                    reportServices: reportServices,
                    postsWidget: postsWidget,
                    context: context,
                  ),
          ),
        ),
      );
    });
  }
}
