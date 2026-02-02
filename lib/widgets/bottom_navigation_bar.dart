import 'package:flutter/material.dart';
import 'package:custom_navigation_bar/custom_navigation_bar.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../theme/theme_services.dart';
import '../notification/notification_services.dart';

class BottomNavigationBarClass with ChangeNotifier {
  int selectedIndex = 0;
  int get getSelectedIndex => selectedIndex;
  var currentIndex = 0;

  bottomNavBar(
      {required BuildContext context, required onTap, required selectedIndex}) {
    return Consumer3<AuthServices, NotificationServices, ThemeServices>(builder:
        (context, authServices, notificationServices, themeServices, _) {
      List<String> separatedText = [];
      separatedText.addAll(authServices.getProfilePic.toString().split('/'));
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: CustomNavigationBar(
          strokeColor:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          currentIndex: selectedIndex,
          unSelectedColor: Colors.grey,
          selectedColor: themeServices.indicatorColor,
          backgroundColor: themeServices.backgroundColor,
          onTap: onTap,
          items: [
            CustomNavigationBarItem(
              icon: Icon(
                Icons.home,
                color: themeServices.textColor,
              ),
            ),

            ///Home
            CustomNavigationBarItem(
              icon: Icon(
                Icons.search,
                color: themeServices.textColor,
              ),
            ),

            ///Search
            CustomNavigationBarItem(
              icon: CircleAvatar(
                backgroundColor: themeServices.indicatorColor,
                child: Icon(
                  Icons.add,
                  color: themeServices.textColor,
                ),
              ),
            ),

            ///Add post

            // CustomNavigationBarItem(
            //   icon: notificationServices.getUnreadNotification > 0
            //       ? Badge(
            //           label: Text(
            //             notificationServices.getUnreadNotification < 99
            //                 ? notificationServices.getUnreadNotification
            //                     .toString()
            //                 : "99+",
            //             style: TextStyle(
            //               color:
            //                   Provider.of<ThemeServices>(context, listen: false)
            //                       .textColor,
            //             ),
            //           ),
            //           backgroundColor:
            //               Provider.of<ThemeServices>(context, listen: false)
            //                   .indicatorColor,
            //           child: Icon(
            //             Icons.notifications_active_outlined,
            //             color: themeServices.textColor,
            //           ),
            //         )
            //       : Icon(
            //           Icons.notifications_active_outlined,
            //           color: themeServices.textColor,
            //         ),
            // ),

            CustomNavigationBarItem(
              icon: StreamBuilder<int>(
                stream:
                    Provider.of<NotificationServices>(context, listen: false)
                        .getUnreadNotificationCount(context),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    int unreadNotificationCount = snapshot.data!;
                    return unreadNotificationCount > 0
                        ? Badge(
                            label: Text(
                              unreadNotificationCount < 99
                                  ? unreadNotificationCount.toString()
                                  : "99+",
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                              ),
                            ),
                            backgroundColor: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .indicatorColor,
                            child: Icon(
                              Icons.notifications_active_outlined,
                              color: themeServices.textColor,
                            ),
                          )
                        : Icon(
                            Icons.notifications_active_outlined,
                            color: themeServices.textColor,
                          );
                  } else if (snapshot.hasError) {
                    return Icon(
                      Icons.notifications_active_outlined,
                      color: themeServices.textColor,
                    );
                  } else {
                    return Icon(
                      Icons.notifications_active_outlined,
                      color: themeServices.textColor,
                    );
                  }
                },
              ),
            ),

            ///Notification
            CustomNavigationBarItem(
              icon: authServices.getProfilePic
                      .toString()
                      .contains('offine-default-avatars')
                  ? CircleAvatar(
                      radius: 25.0,
                      backgroundColor: themeServices.backgroundColor,
                      child: Lottie.asset(
                        'animation_profile/${separatedText[1]}.json',
                      ),
                    )
                  : CircleAvatar(
                      radius: 25.0,
                      backgroundColor: themeServices.backgroundColor,
                      backgroundImage: CachedNetworkImageProvider(
                        authServices.getProfilePic.toString(),
                      ),
                    ),
            ),

            ///Profile
          ],
        ),
      );
    });
  }
}
