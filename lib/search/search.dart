import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/hashtag/hashtag_services.dart';
import 'package:texrid/profile/profile_widgets.dart';
import 'package:texrid/search/searchServices.dart';
import 'package:texrid/search/search_widgets.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import '../hashtag/hashtag_widgets.dart';
import '../routes/route_constants.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';

class Search extends StatefulWidget {
  const Search({Key? key}) : super(key: key);

  @override
  _SearchState createState() => _SearchState();
}

class _SearchState extends State<Search> {
  final textFieldController = TextFieldEditorConstant();
  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobileBody: mobileBody(),
      desktopBody: desktopBody(),
    );
  }

  bodyBeforeSearchMobile() {
    return Expanded(
      child: Consumer2<HashtagServices, SkeletonLoading>(
          builder: (context, hashtagServices, skeletonLoading, _) {
        return hashtagServices.trendingHashtagsList == null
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
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                          fontWeight: FontWeight.w900,
                          fontSize: 30.0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),
                  Expanded(
                    child: skeletonLoading.hashtagsLoading(context: context),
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
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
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
                      itemCount: hashtagServices.trendingHashtagsList!.length,
                      itemBuilder: (context, index) {
                        return Provider.of<HashtagWidgets>(context,
                                listen: false)
                            .hashtagsWidget(
                                hashtag: hashtagServices
                                    .trendingHashtagsList![index],
                                toHashtagPage: () {
                                  context.pushNamed(RouteConstants.hashtag,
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
              );
      }),
    );
  }

  mobileBody() {
    return body(bodyBeforeSearch: bodyBeforeSearchMobile());
  }

  body({required bodyBeforeSearch}) {
    return Consumer2<SearchServices, SearchWidgets>(
        builder: (context, searchServices, searchWidgets, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                searchWidgets.searchBar(context: context),
                const SizedBox(height: 20.0),
                searchServices.getSnapshotData == null
                    ? bodyBeforeSearch
                    : Expanded(
                        child: ListView(
                          children: searchServices.getSnapshotData!.docs
                              .map((DocumentSnapshot document) {
                            Map<String, dynamic> data =
                                document.data()! as Map<String, dynamic>;
                            return Provider.of<ProfileWidgets>(context,
                                    listen: false)
                                .recommendedProfile(
                              context: context,
                              url: data["profilePic"],
                              name: data["name"],
                              username: data["username"],
                              authenticated: data["authenticated"],
                              verified: data["verified"],
                              toProfile: () {
                                searchServices.saveSearchHistory(
                                  context: context,
                                  uid: data["profileId"],
                                );
                                context
                                    .pushNamed(RouteConstants.profile, params: {
                                  'username': data["username"].trim(),
                                });
                              },
                            ) as Widget;
                          }).toList(),
                        ),
                      ),
              ],
            ),
          ),
        ),
      );
    });
  }

  desktopBody() {
    return Center(
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.5,
        child: body(
          bodyBeforeSearch: bodyBeforeSearchMobile(),
        ),
      ),
    );
  }
}
