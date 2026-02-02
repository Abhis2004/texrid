import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';

import '../routes/route_constants.dart';
import '../theme/theme_services.dart';
import '../widgets/skeleton_loading.dart';

class NotificationWidgets with ChangeNotifier {
  notificationWidget({
    required BuildContext context,
    required userId,
    required trailing,
    required message,
    required onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Provider.of<SkeletonLoading>(context, listen: false)
                  .profileDetLoading(context: context);
            }
            final username = snapshot.data!['username'];
            //   final name = snapshot.data!['name'];
            final profilePic = snapshot.data!['profilePic'];
            final authenticated = snapshot.data!['authenticated'];
            final verified = snapshot.data!['verified'];
            

            return ListTile(
              onTap: onTap,
              leading: Provider.of<BasicCommonWidgets>(context, listen: false)
                  .profilePicWidget(
                context: context,
                url: profilePic,
                radius: 20.0,
                toProfile: () {
                  context.pushNamed(RouteConstants.profile, params: {
                    'username': username.toString().trim(),
                  });
                },
                showButton: true,
                authenticated: authenticated,
                verified: verified,
              ),
              title: Text(
                "@$username",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 15.0,
                ),
              ),
              subtitle: Text(
                message,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.0,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              trailing: trailing,
            );
          }),
    );
  }

  deleteNotificationWidget({required BuildContext context, required onTap}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .alertBox(context: context, children: [
      Container(
        child: Provider.of<Buttons>(context, listen: false).animationButton(
          path: "animations/delete.json",
          name: "Delete notification",
          onTap: onTap,
          context: context,
        ),
      ),
    ]);
  }


}
