import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/followers_and_followings/followers_and_followings_services.dart';
import '../authentication/auth_services.dart';
import '../profile/profile_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import '../widgets/buttons.dart';

class Followings extends StatefulWidget {
  final String username;
  const Followings({Key? key, required this.username}) : super(key: key);

  @override
  _FollowingsState createState() => _FollowingsState();
}

class _FollowingsState extends State<Followings> {
  List ids = [];
  @override
  void initState() {
    Provider.of<FollowersAndFollowingsServices>(context, listen: false)
        .getUserid(
      username: widget.username,
    )
        .whenComplete(() {
      setState(() {});
    });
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
            : authServices.getUsername != widget.username
                ? Scaffold(
                    backgroundColor:
                        Provider.of<ThemeServices>(context, listen: false)
                            .backgroundColor,
                    body: Center(
                      child: SingleChildScrollView(
                        child: Provider.of<BasicCommonWidgets>(context,
                                listen: false)
                            .errorScreen(
                                context: context,
                                error: "Cannot access followers."),
                      ),
                    ),
                  )
                : Provider.of<FollowersAndFollowingsServices>(context,
                                listen: false)
                            .getUid ==
                        null
                    ? Scaffold(
                        appBar: AppBar(
                          iconTheme: IconThemeData(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                          automaticallyImplyLeading: kIsWeb ? false : true,
                          backgroundColor:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .appBarColor,
                          centerTitle: true,
                          title: Text(
                            'Followings',
                            style: TextStyle(
                              color: Provider.of<ThemeServices>(context,
                                      listen: false)
                                  .textColor,
                              fontSize: 25.0,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        backgroundColor:
                            Provider.of<ThemeServices>(context, listen: false)
                                .backgroundColor,
                        body: Provider.of<BasicCommonWidgets>(context,
                                listen: false)
                            .loadinganimation(context),
                      )
                    : ResponsiveLayout(
                        mobileBody: mobileBody(),
                        desktopBody: desktopBody(),
                      );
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
          'Followings',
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
          'Followings',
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
    return FutureBuilder(
      future: FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<FollowersAndFollowingsServices>(context,
                  listen: false)
              .getUid)
          .collection("user_followings")
          .orderBy("followed_on", descending: true)
          .get(),
      builder: ((context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .loadinganimation(context);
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
            message: "No following to show.",
            context: context,
          );
        }

        return StatefulBuilder(
          builder: (ctx, setState) {
            return ListView.builder(
              shrinkWrap: true,
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (BuildContext context, int index) {
                return ids.contains(snapshot.data!.docs[index].data()['uid'])
                    ? Container()
                    : Provider.of<BasicCommonWidgets>(context, listen: false)
                        .profileDetWidget(
                        context: context,
                        userId: snapshot.data!.docs[index].data()['uid'],
                        trailing: Provider.of<Buttons>(context, listen: false)
                            .button3(
                                context: context,
                                onTap: () {
                                  ids.add(
                                      snapshot.data!.docs[index].data()['uid']);
                                  setState(() {});
                                  Provider.of<ProfileServices>(context,
                                          listen: false)
                                      .unfollow(
                                          context: context,
                                          uid: snapshot.data!.docs[index]
                                              .data()['uid']);
                                },
                                text: "Unfollow"),
                      );
              },
            );
          },
        );
      }),
    );
  }
}
