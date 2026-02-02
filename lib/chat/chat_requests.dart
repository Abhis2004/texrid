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
import '../widgets/skeleton_loading.dart';
import 'chat_widgets.dart';

class ChatRequests extends StatefulWidget {
  const ChatRequests({Key? key}) : super(key: key);

  @override
  _ChatRequestsState createState() => _ChatRequestsState();
}

class _ChatRequestsState extends State<ChatRequests> {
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

  body() {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .collection('conversations')
            .where("isDeleted", isEqualTo: false)
            .where("request_accepted", isEqualTo: false)
            // .orderBy('last_interaction', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return ListView.builder(
                itemCount: 20,
                itemBuilder: (context, index) {
                  return Provider.of<SkeletonLoading>(context, listen: false)
                      .profileDetLoading(context: context);
                });
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Provider.of<BasicCommonWidgets>(context, listen: false)
                .nothingHere(
              message: "No chat request available.",
              context: context,
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Provider.of<BasicCommonWidgets>(context, listen: false)
                  .errorAlert(
                error: "Something went wrong.",
                context: context,
              ),
            );
          }

          List<QueryDocumentSnapshot<Object?>> conversations =
              snapshot.data!.docs;

          conversations.sort((a, b) {
            DateTime lastInteractionA =
                (a['last_interaction'] as Timestamp).toDate();
            DateTime lastInteractionB =
                (b['last_interaction'] as Timestamp).toDate();
            return lastInteractionB.compareTo(lastInteractionA);
          });

          return ListView(
            children: conversations.map((DocumentSnapshot document) {
              Map<String, dynamic> data =
                  document.data()! as Map<String, dynamic>;

              return Container(
                child: data["type"] == "group_chat"
                    ? Container()
                    : Container(
                        child: Provider.of<ChatWidgets>(context, listen: false)
                            .privateChatListTile(
                          context: context,
                          userId: data["ouid"],
                          displayText: data["display_message"],
                          trailing: DateTime.fromMicrosecondsSinceEpoch(
                                      data['last_interaction']
                                          .microsecondsSinceEpoch)
                                  .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                                      data['my_last_interaction']
                                          .microsecondsSinceEpoch))
                              ? Icon(
                                  Icons.mark_unread_chat_alt,
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                )
                              : null,
                        ),
                      ),
              );
            }).toList(),
          );
        });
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
          'Chat requests',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0),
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
          'Chat requests',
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
