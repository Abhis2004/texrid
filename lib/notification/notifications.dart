import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/notification/notification_services.dart';
import 'package:texrid/notification/notification_widgets.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';

class Notifications extends StatefulWidget {
  const Notifications({Key? key}) : super(key: key);

  @override
  _NotificationsState createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {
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
        automaticallyImplyLeading: false,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        title: Text(
          'Notifications',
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
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        title: Text(
          'Notifications',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.5,
          child: body(),
        ),
      ),
    );
  }

  body() {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('user_notifications')
          .orderBy('time', descending: true)
          .snapshots(),
      builder: ((context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Provider.of<BasicCommonWidgets>(context, listen: false)
                .loadinganimation(context),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .nothingHere(
            message: "There are no notifications.",
            context: context,
          );
        }

        return Consumer2<NotificationServices, NotificationWidgets>(
            builder: (context, notificationServices, notificationWidgets, _) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ListView(
              children: snapshot.data!.docs.map((DocumentSnapshot document) {
                Map<String, dynamic> data =
                    document.data()! as Map<String, dynamic>;
                return Container(
                  margin: const EdgeInsets.only(top: 4.0),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(
                      color: data['unread'] == false
                          ? Colors.transparent
                          : Provider.of<ThemeServices>(context, listen: false)
                              .indicatorColor,
                    ),
                  ),
                  child: notificationWidgets.notificationWidget(
                    context: context,
                    userId: data['uid'],
                    trailing: IconButton(
                      onPressed: () {
                        notificationWidgets.deleteNotificationWidget(
                            context: context,
                            onTap: () {
                              notificationServices.deleteNotification(
                                context: context,
                                notificationId: data['notification_id'],
                              );
                            });
                      },
                      icon: Icon(
                        Icons.more_vert,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    message: data['message'],
                    onTap: () {
                      notificationServices.notificationOnTap(
                        context: context,
                        notificationId: data['notification_id'],
                        type: data['type'],
                        uid: data['uid'],
                        postId: data['postId'],
                      );
                    },
                  ),
                );
              }).toList(),
            ),
          );
        });
      }),
    );
  }
}
