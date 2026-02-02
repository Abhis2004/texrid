// ignore_for_file: unused_local_variable

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/chat/chat_widgets.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import '../widgets/buttons.dart';
import '../widgets/skeleton_loading.dart';

class ChatsList extends StatefulWidget {
  const ChatsList({Key? key}) : super(key: key);

  @override
  _ChatsListState createState() => _ChatsListState();
}

class _ChatsListState extends State<ChatsList> {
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

  String type = "private_chat";
  bool requestAccepted = true;

  toConvo() {
    if (type != "private_chat" || requestAccepted == false) {
      setState(() {
        type = "private_chat";
        requestAccepted = true;
      });
    }
  }

  toGroups() {
    if (type != "group_chat" || requestAccepted == false) {
      setState(() {
        type = "group_chat";
        requestAccepted = true;
      });
    }
  }

  toRequests() {
    if (type != "private_chat" || requestAccepted == true) {
      setState(() {
        type = "private_chat";
        requestAccepted = false;
      });
    }
  }

  body() {
    return StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .collection('conversations')
            .where("isDeleted", isEqualTo: false)
            .where("request_accepted", isEqualTo: requestAccepted)
            .where("type", isEqualTo: type)
            // .orderBy('last_interaction', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Column(
              children: [
                options(),
                const SizedBox(height: 10.0),
                Expanded(
                  child: ListView.builder(
                      itemCount: 20,
                      itemBuilder: (context, index) {
                        return Provider.of<SkeletonLoading>(context,
                                listen: false)
                            .profileDetLoading(context: context);
                      }),
                ),
              ],
            );
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Column(
              children: [
                options(),
                const SizedBox(height: 10.0),
                Provider.of<BasicCommonWidgets>(context, listen: false)
                    .nothingHere(
                  message: "No coversation available.",
                  context: context,
                ),
              ],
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

          return Column(
            children: [
              options(),
              const SizedBox(height: 10.0),
              Expanded(
                child: ListView(
                  children: conversations.map((DocumentSnapshot document) {
                    String displayM = "";
                    Map<String, dynamic> data =
                        document.data()! as Map<String, dynamic>;

                    if (data["type"] == "group_chat") {
                      return Container(
                        child: Provider.of<ChatWidgets>(context, listen: false)
                            .groupChatListTile(
                          context: context,
                          id: data["id"],
                          myLastInteraction: data['my_last_interaction'],
                        ),
                      );
                    }

                    if (data["type"] == "private_chat") {
                      return Container(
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
                      );
                    }

                    return Container();
                  }).toList(),
                ),
              ),
            ],
          );
        });
  }

  options() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('conversations')
                .where("isDeleted", isEqualTo: false)
                .where("type", isEqualTo: "private_chat")
                .where("request_accepted", isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              int unreadPrivateMessageCount = 0;
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  if (DateTime.fromMicrosecondsSinceEpoch(
                          doc['last_interaction'].microsecondsSinceEpoch)
                      .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                          doc['my_last_interaction'].microsecondsSinceEpoch))) {
                    if (doc['isDeleted'] == false) {
                      unreadPrivateMessageCount++;
                    }
                  }
                }
              }

              return unreadPrivateMessageCount > 0
                  ? Center(
                      child: Badge(
                        label: Text(
                          unreadPrivateMessageCount < 99
                              ? unreadPrivateMessageCount.toString()
                              : "99+",
                          style: TextStyle(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                        ),
                        backgroundColor:
                            Provider.of<ThemeServices>(context, listen: false)
                                .backgroundColor,
                        child: Provider.of<Buttons>(context, listen: false)
                            .button3(
                                context: context,
                                onTap: () {
                                  toConvo();
                                },
                                text: "Chats"),
                      ),
                    )
                  : Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () {
                        toConvo();
                      },
                      text: "Chats");
            }),
        StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('conversations')
                .where("isDeleted", isEqualTo: false)
                .where("type", isEqualTo: "group_chat")
                .where("request_accepted", isEqualTo: true)
                .snapshots(),
            builder: (context, snapshot) {
              int unreadGroupMessageCount = 0;
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  if (DateTime.fromMicrosecondsSinceEpoch(
                          doc['last_interaction'].microsecondsSinceEpoch)
                      .isAfter(DateTime.fromMicrosecondsSinceEpoch(
                          doc['my_last_interaction'].microsecondsSinceEpoch))) {
                    if (doc['isDeleted'] == false) {
                      unreadGroupMessageCount++;
                    }
                  }
                }
              }

              return unreadGroupMessageCount > 0
                  ? Center(
                      child: Badge(
                        label: Text(
                          unreadGroupMessageCount < 99
                              ? unreadGroupMessageCount.toString()
                              : "99+",
                          style: TextStyle(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                        ),
                        backgroundColor:
                            Provider.of<ThemeServices>(context, listen: false)
                                .backgroundColor,
                        child: Provider.of<Buttons>(context, listen: false)
                            .button3(
                                context: context,
                                onTap: () {
                                  toGroups();
                                },
                                text: "Groups"),
                      ),
                    )
                  : Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () {
                        toGroups();
                      },
                      text: "Groups");
            }),
        StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('conversations')
                .where("isDeleted", isEqualTo: false)
                .where("type", isEqualTo: "private_chat")
                .where("request_accepted", isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              int requestCount = 0;
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  requestCount++;
                }
              }

              return requestCount > 0
                  ? Center(
                      child: Badge(
                        label: Text(
                          requestCount < 99 ? requestCount.toString() : "99+",
                          style: TextStyle(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .textColor,
                          ),
                        ),
                        backgroundColor:
                            Provider.of<ThemeServices>(context, listen: false)
                                .backgroundColor,
                        child: Provider.of<Buttons>(context, listen: false)
                            .button3(
                                context: context,
                                onTap: () {
                                  toRequests();
                                },
                                text: "Requests"),
                      ),
                    )
                  : Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () {
                        toRequests();
                      },
                      text: "Requests");
            })
      ],
    );
  }

  leading() {
    return IconButton(
      onPressed: () {
        Provider.of<ChatWidgets>(context, listen: false)
            .createGroupWidget(context: context);
      },
      icon: Icon(
        Icons.add_box_outlined,
        color: Provider.of<ThemeServices>(context, listen: false).textColor,
      ),
    );
  }

  mobileBody() {
    return Scaffold(
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      appBar: AppBar(
        leading: leading(),
        iconTheme: IconThemeData(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        automaticallyImplyLeading: kIsWeb ? false : true,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        centerTitle: true,
        title: Text(
          'Chats',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        // actions: [
        //   requests(),
        //   const SizedBox(width: 20.0),
        // ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: body(),
      ),
    );
  }

  requests() {
    return Provider.of<AuthServices>(context, listen: false).getFinalUid != null
        ? StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(Provider.of<AuthServices>(context, listen: false)
                    .getFinalUid)
                .collection('conversations')
                .where("isDeleted", isEqualTo: false)
                .where("type", isEqualTo: "private_chat")
                .where("request_accepted", isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              int requestCount = 0;
              if (snapshot.hasData) {
                for (var doc in snapshot.data!.docs) {
                  requestCount++;
                }
              }

              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    context.pushNamed(RouteConstants.joinedPosts);
                  },
                  child: requestCount > 0
                      ? Center(
                          child: Badge(
                            label: Text(
                              requestCount < 99
                                  ? requestCount.toString()
                                  : "99+",
                              style: TextStyle(
                                color: Provider.of<ThemeServices>(context,
                                        listen: false)
                                    .textColor,
                              ),
                            ),
                            backgroundColor: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .backgroundColor,
                            child: TextButton(
                              onPressed: () {
                                context.pushNamed(RouteConstants.chatsRequests);
                              },
                              child: Text(
                                'requests',
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        )
                      : TextButton(
                          onPressed: () {
                            context.pushNamed(RouteConstants.chatsRequests);
                          },
                          child: Text(
                            'requests',
                            style: TextStyle(
                              color: Provider.of<ThemeServices>(context,
                                      listen: false)
                                  .textColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                ),
              );
            })
        : Container();
  }

  desktopBody() {
    return Scaffold(
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      appBar: AppBar(
        leading: leading(),
        iconTheme: IconThemeData(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        automaticallyImplyLeading: kIsWeb ? false : true,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        centerTitle: true,
        title: Text(
          'Chats',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
        // actions: [
        //   requests(),
        //   const SizedBox(width: 20.0),
        // ],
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
