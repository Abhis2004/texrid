import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import 'join_post_request_widgets_and_services.dart';

class JoinPostRequest extends StatefulWidget {
  const JoinPostRequest({Key? key}) : super(key: key);

  @override
  _JoinPostRequestState createState() => _JoinPostRequestState();
}

class _JoinPostRequestState extends State<JoinPostRequest> {
  @override
  void initState() {
    Provider.of<JoinPostRequestWidgetsAndServices>(context, listen: false)
        .queryRequestsData(context: context);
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
    return Provider.of<JoinPostRequestWidgetsAndServices>(context,
            listen: false)
        .queryRequestsData(context: context);
  }

  body() {
    return Consumer<JoinPostRequestWidgetsAndServices>(
      builder: ((context, joinPostRequestWidgetsAndServices, _) {
        return joinPostRequestWidgetsAndServices.getRequestsSnapshotData == null
            ? Provider.of<BasicCommonWidgets>(context, listen: false)
                .loadinganimation(context)
            : joinPostRequestWidgetsAndServices
                    .getRequestsSnapshotData!.docs.isEmpty
                ? Container(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .nothingHere(
                                context: context,
                                message: "No requests available."),
                  )
                : RefreshIndicator(
                    onRefresh: refresh,
                    child: ListView(
                      shrinkWrap: true,
                      children: joinPostRequestWidgetsAndServices
                          .getRequestsSnapshotData!.docs
                          .map((DocumentSnapshot document) {
                        Map<String, dynamic> data =
                            document.data()! as Map<String, dynamic>;
                        return Container(
                          child: Provider.of<JoinPostRequestWidgetsAndServices>(
                                  context,
                                  listen: false)
                              .requestWidget(
                            context: context,
                            userId: data["uid"],
                            id: data["id"],
                          ),
                        );
                      }).toList(),
                    ),
                  );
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
          'Post chat join requests',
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
          'Post chat join requests',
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
