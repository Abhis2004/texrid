// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/add_post/add_post.dart';
import 'package:texrid/feeds/feeds.dart';
import 'package:texrid/notification/notifications.dart';
import 'package:texrid/profile/profile.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/search/search.dart';
import 'package:texrid/services/app_and_device_detail.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/app_notifications/app_notification_services.dart';
import 'package:texrid/theme/theme_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';

import '../widgets/bottom_navigation_bar.dart';

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  _HomeState createState() => _HomeState();
}

class _HomeState extends State<Home> {
  @override
  void initState() {
    // Timer(const Duration(seconds: 2), () {
    //   Provider.of<BasicCommonServices>(context, listen: false)
    //       .allDoneTOrF(des: true);
    // });
    callIt();
    super.initState();
  }

  callIt() async {
    await Provider.of<AuthServices>(context, listen: false).getValidationData();
    await Provider.of<ThemeServices>(context, listen: false).checkColors();
    await Provider.of<AppAndDeviceDetail>(context, listen: false).gVer(context);

    Provider.of<AuthServices>(context, listen: false).initUserData(context);
    await Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getRPList(context);
    await Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBBlist(context: context);
    await Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBUList(context: context);
    // await Provider.of<AppNotificationServices>(context, listen: false)
    //     .notificationLisn(context: context);

    Provider.of<BasicCommonServices>(context, listen: false)
        .allDoneTOrF(des: true);
    // Provider.of<DynamicLinkServices>(context, listen: false)
    //     .initDynamicLink(context);
    Provider.of<BasicCommonServices>(context, listen: false).safeModeFn();

    Provider.of<AppNotificationServices>(context, listen: false)
        .requestPermission(context);
    await Provider.of<AppNotificationServices>(context, listen: false).dToken();
    Provider.of<AppNotificationServices>(context, listen: false)
        .notificationLisn(context: context);
    await Provider.of<AppAndDeviceDetail>(context, listen: false)
        .getDeviceValidationData();
    await Provider.of<AppAndDeviceDetail>(context, listen: false)
        .getDeviceInfo();

    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('devices')
          .doc(Provider.of<AppAndDeviceDetail>(context, listen: false).getDid)
          .get();
      Provider.of<AppAndDeviceDetail>(context, listen: false).isDeviceExists =
          doc.exists;

      if (Provider.of<AppAndDeviceDetail>(context, listen: false)
              .isDeviceExists ==
          false) {
        Provider.of<AuthServices>(context, listen: false)
            .logOut(context: context, defaultLogout: true);
      } else {
        //if (!kIsWeb) {

        Provider.of<AppNotificationServices>(context, listen: false)
            .updateToken(context);
        // }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer6<BasicCommonServices, AuthServices, BasicCommonWidgets,
            AppAndDeviceDetail, BottomNavigationBarClass, ThemeServices>(
        builder: (context,
            basicCommonServices,
            authServices,
            basicCommonWidgets,
            appAndDeviceDetail,
            bottomNavigationBarClass,
            themeServices,
            _) {
      List screens = [
        const Feeds(),
        const Search(),
        const AddPost(),
        const Notifications(),
        Profile(username: authServices.getUsername.toString()),
      ];
      return basicCommonServices.getAllDone == false
          ? Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              body: SafeArea(
                  child: Center(
                child: basicCommonWidgets.loadinganimation(context),
              )),
            )
          : Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              body: Stack(
                children: [
                  screens.elementAt(bottomNavigationBarClass.getSelectedIndex),
                  // if (
                  //     appAndDeviceDetail.getVersion <=
                  //             appAndDeviceDetail.getDVersion ||
                  //         kIsWeb)

                  // if (
                  //     appAndDeviceDetail.getVersion <=
                  //             appAndDeviceDetail.getDVersion)
                  authServices.getFinalUid == null
                      ? Container()
                      : Padding(
                          padding: const EdgeInsets.only(bottom: 15.0),
                          child: Align(
                            alignment: const Alignment(0.0, 1.0),
                            child: Container(
                              height: 50.0,
                              width: 310.0,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30.0),
                                border: Border.all(
                                    width: 3.0,
                                    color: themeServices.indicatorColor),
                              ),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.all(
                                    Radius.circular(30.0)),
                                child: bottomNavigationBarClass.bottomNavBar(
                                    context: context,
                                    onTap: (int index) {
                                      setState(() {
                                        bottomNavigationBarClass.selectedIndex =
                                            index;
                                      });
                                    },
                                    selectedIndex: bottomNavigationBarClass
                                        .getSelectedIndex),
                              ),
                            ),
                          ),
                        )
                ],
              ),
            );
    });
  }
}


// if (Provider.of<ThemeServices>(context, listen: false).backgroundColor == Colors.black) {
//                   AdaptiveTheme.of(context).setLight();
//                 } else {
//                   AdaptiveTheme.of(context).setDark();
//                 }
