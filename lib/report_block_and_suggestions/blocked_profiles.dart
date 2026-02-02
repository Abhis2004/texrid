import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/widgets/buttons.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../widgets/basic_common_widgets.dart';
import '../widgets/skeleton_loading.dart';
import '../theme/theme_services.dart';

class BlockedProfiles extends StatefulWidget {
  const BlockedProfiles({Key? key}) : super(key: key);

  @override
  _BlockedProfilesState createState() => _BlockedProfilesState();
}

class _BlockedProfilesState extends State<BlockedProfiles> {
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
          'Blocked profiles',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: body(),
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
          'Blocked profiles',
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
          .collection("user_block_list")
          .orderBy('blocked_on', descending: true)
          .snapshots(),
      builder: (BuildContext context,
          AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return ListView.builder(
              itemCount: 20,
              itemBuilder: ((context, index) {
                return Provider.of<SkeletonLoading>(context, listen: false)
                    .devicesLoading(context: context);
              }));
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
            message: "There are no blocked profiles.",
            context: context,
          );
        }

        return ListView.builder(
          shrinkWrap: true,
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (BuildContext context, int index) {
            return Provider.of<BasicCommonWidgets>(context, listen: false)
                .profileDetWidget(
              context: context,
              userId: snapshot.data!.docs[index].data()['uid'],
              trailing: Provider.of<Buttons>(context, listen: false).button3(
                  context: context,
                  onTap: () {
                    Provider.of<ReportBlockAndSuggestionsServices>(context,
                            listen: false)
                        .unblock(
                      context: context,
                      uid: snapshot.data!.docs[index].data()['uid'],
                    );
                  },
                  text: "Unblock"),
            );
          },
        );
      },
    );
  }
}
