import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/services/basic_common_services.dart';

import '../chat/group_chat_services.dart';
import '../chat/private_chat_services.dart';
import '../posts/query_post_data.dart';

class AppNotificationServices with ChangeNotifier {
  String token = 'none';
  String get getToken => token;

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  requestPermission(context) async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: false,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print("User granted permission");
      updateToken(context);
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print("User granted provisional permission");
    } else {
      print("User declined or has not accepted permission");
    }
  }

  // initInfo() {
  //   var androidInitialize =
  //       const AndroidInitializationSettings('@mipmap/ic_launcher');
  //   var iosInitialize = const DarwinInitializationSettings();
  //   var initializationSettings =
  //       InitializationSettings(android: androidInitialize, iOS: iosInitialize);
  //   flutterLocalNotificationsPlugin.initialize(initializationSettings);
  //   // onSelectNotification(String? payload) async {
  //   //   try {}
  //   // } catch(e) {
  //   // }
  //   // return;
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
  //     print("........... ON MESSAGE .............");
  //     print(
  //         "OnMessage ${message.notification?.title}/${message.notification?.body}");
  //     BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
  //       message.notification!.body.toString(),
  //       htmlFormatBigText: true,
  //       contentTitle: message.notification!.title.toString(),
  //       htmlFormatContentTitle: true,
  //     );
  //     AndroidNotificationDetails androidPlatformChannelSpecific =
  //         AndroidNotificationDetails(
  //       'mychannel',
  //       'mychannel',
  //       importance: Importance.high,
  //       styleInformation: bigTextStyleInformation,
  //       priority: Priority.high,
  //       playSound: true,
  //     );
  //     NotificationDetails platformChannelSpecifics = NotificationDetails(
  //       android: androidPlatformChannelSpecific,
  //       iOS: const DarwinNotificationDetails(),
  //     );
  //     await flutterLocalNotificationsPlugin.show(0, message.notification?.title,
  //         message.notification?.body, platformChannelSpecifics,
  //         payload: message.data['body']);
  //   });
  // }

  Future dToken() async {
    if (kIsWeb) {
      _firebaseMessaging.getToken().then((deviceToken) {
        print("Device Token :- $deviceToken");
        token = deviceToken!;
      });
    } else {
      _firebaseMessaging
          .getToken(
              vapidKey:
                  "BFVEA5dEqrp5tKf5nq5I5CSuWecv74zei7HFCA03dhZGgLfouUhovKsf8kgYQIduIwxzFdlW60xIUQq1Ew6XgYo")
          .then((deviceToken) {
        print("Device Token :- $deviceToken");
        token = deviceToken!;
      });
    }
  }

  Future updateToken(context) async {
    if (token != 'none' &&
        Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      print("updating $token");
      await FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .update({
        'token': token,
      });
    } else {
      print("no token to update");
    }
  }

  void handleMessage(
      {required BuildContext context, required RemoteMessage? message}) {
    if (message!.data['to'] == 'post-detail') {
      final postId = message.data['postId'];

      context.pushNamed(RouteConstants.postDetail,
          params: {'id': postId.toString().trim()});
    } else if (message.data['to'] == 'profile') {
      final profileId = message.data['profileId'];
      Provider.of<BasicCommonServices>(context, listen: false)
          .toProfileByUid(context: context, uid: profileId);
    } else if (message.data['to'] == 'postChatJoinRequestDetail') {
      final id = message.data['requestId'];
      context.pushNamed(RouteConstants.postChatJoinRequestDetail,
          params: {'id': id.toString().trim()});
    } else if (message.data['to'] == 'post-chat') {
      final postId = message.data['postId'];

      Provider.of<QueryPostDataClass>(context, listen: false)
          .updateMyJoinedPostLastInteration(
        context: context,
        postId: postId,
      );

      context.pushNamed(RouteConstants.postChat, params: {
        'id': postId,
      });
    } else if (message.data['to'] == 'group-chat') {
      final id = message.data['groupChatId'];
      Provider.of<GroupChatServices>(context, listen: false)
          .updateMyJoinedGroupLastInteration(
        context: context,
        id: id,
      );

      context.pushNamed(RouteConstants.groupChat, params: {
        'id': id,
      });
    } else if (message.data['to'] == 'private-chat') {
      final id = message.data['profileId'];
      Provider.of<PrivateChatServices>(context, listen: false).toPrivateChat(
        context: context,
        uid: id,
      );
    }
  }

  notificationLisn({required BuildContext context}) {
    FirebaseMessaging.instance.getInitialMessage().then((message) {
      handleMessage(context: context, message: message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((message) {
      handleMessage(context: context, message: message);
    });
  }

  // notificationLisn({required BuildContext context}) {
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     if (message.data['postId'] != null) {
  //       final postId = message.data['postId'];
  //       // Check if the app is already running
  //       //  if (Navigator.of(context).canPop()) {
  //       // App is in the foreground, push the post detail route directly
  // context.pushNamed(RouteConstants.postDetail,
  //     params: {'id': postId.toString().trim()});
  //       // } else {
  //       //   // App is not running, create an Intent to open the app and pass the post ID
  //       //   // // Check if the app is installed
  //       //   // if (await canLaunchIntent(intent)) {
  //       //   //   // App is installed, launch it with the post ID
  //       //   //   await launch(intent);
  //       //   // } else {
  //       //   //   // App is not installed, redirect to the app store
  //       //   //   final url =
  //       //   //       'https://apps.apple.com/app/your-app-id/id123456789';
  //       //   //   launch(url);
  //       //   // }
  //       // }
  //     }
  //   });
  //   FirebaseMessaging.onBackgroundMessage((RemoteMessage message) async {
  //     try {
  //       if (message.data['postId'] != null) {
  //         final postId = message.data['postId'];
  //         // App is in the background, push the post detail route directly
  //         context.pushNamed(RouteConstants.postDetail,
  //             params: {'id': postId.toString().trim()});
  //       }
  //     } catch (error) {
  //       // Handle error appropriately
  //       print('Error handling background message: $error');
  //     }
  //   });
  //   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //     if (message.data['postId'] != null) {
  //       final postId = message.data['postId'];
  //       // App is in the background, push the post detail route directly
  //       context.pushNamed(RouteConstants.postDetail,
  //           params: {'id': postId.toString().trim()});
  //     }
  //   });
  //   // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //   //   if (message.data['postId'] != null) {
  //   //     final postId = message.data['postId'];
  //   //     // Navigator.pushNamed(context, '/post-detail/$postId');
  //   //     context.pushNamed(RouteConstants.postDetail,
  //   //       params: {'id': postId.toString().trim()});
  //   //   }
  //   // });
  // }

//------------------ SEND --------------------//

  Future newPostNotification(
      {required BuildContext context, required String postId}) async {
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_followers')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) {
        FirebaseFirestore.instance
            .collection('users')
            .doc(doc['uid'])
            .get()
            .then((DocumentSnapshot documentSnapshot) async {
          if (documentSnapshot.exists) {
            String jUToken = documentSnapshot['token'];
            if (documentSnapshot['newPostByFollowingNotification'] == true) {
              print('JUTOKEN :---- $jUToken');
              final data = {
                'click_action': 'FLUTTER_NOTIFICATION_CLICK',
                'id': '1',
                'status': 'done',
                'message':
                    Provider.of<AuthServices>(context, listen: false).getName,
                'postId': postId,
                'requestId': '',
                'profileId': '',
                'groupChatId': '',
                'privateChatId': '',
                'to': 'post-detail',
              };

              try {
                http.Response response = await http.post(
                    Uri.parse('https://fcm.googleapis.com/fcm/send'),
                    headers: <String, String>{
                      'Content-Type': 'application/json',
                      'Authorization':
                          'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ',
                    },
                    body: jsonEncode(<String, dynamic>{
                      'notification': <String, dynamic>{
                        'title':
                            Provider.of<AuthServices>(context, listen: false)
                                .getName,
                        'body': 'Shared something',
                      },
                      'priority': 'high',
                      'data': data,
                      'to': '$jUToken',
                    }));

                if (response.statusCode == 200) {
                  print("Yeh notification is sent");
                } else {
                  print("Error");
                }
              } catch (e) {}
            }
          } else {
            print('Document does not exist on the database');
          }
        });
      });
    });
  }

  Future postMentionNotification(
      {required BuildContext context, required uName, required postId}) async {
    FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: uName)
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) async {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(doc['profileId'])
            .collection('user_notifications')
            .doc(
                '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId-post_mention')
            .set({
          'notification_id':
              '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$postId-post_mention',
          'time': DateTime.now(),
          'uid': Provider.of<AuthServices>(context, listen: false).getFinalUid,
          'receiver_uid': doc['profileId'],
          'unread': true,
          'type': 'post_mention',
          'groupChatId': '',
          'privateChatId': '',
          'requestId': '',
          'postId': postId,
          'message': 'mentioned you in a post'
        });

        /// ---------------------- ///

        if (doc["postMentionNotification"] == true) {
          print('token: ${doc['token']}');
          final data = {
            'click_action': 'FLUTTER_NOTIFICATION_CLICK',
            'id': '1',
            'status': 'done',
            'message':
                Provider.of<AuthServices>(context, listen: false).getName,
            'postId': postId,
            'profileId': '',
            'to': 'post-detail',
          };

          try {
            http.Response response = await http.post(
                Uri.parse('https://fcm.googleapis.com/fcm/send'),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'Authorization':
                      'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ'
                },
                body: jsonEncode(<String, dynamic>{
                  'notification': <String, dynamic>{
                    'title': Provider.of<AuthServices>(context, listen: false)
                        .getName,
                    'body': 'mentioned you in a post'
                  },
                  'priority': 'high',
                  'data': data,
                  'to': '${doc['token']}'
                }));

            if (response.statusCode == 200) {
              print("Yeh notification is sent");
            } else {
              print("Error");
            }
          } catch (e) {}
        }
      });
    });
  }

  Future sendFollowNotification({
    required BuildContext context,
    required token,
    required bool followNotification,
  }) async {
    if (followNotification == true) {
      final data = {
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'id': '1',
        'status': 'done',
        'message': Provider.of<AuthServices>(context, listen: false).getName,
        'postId': '',
        'requestId': '',
        'groupChatId': '',
        'privateChatId': '',
        'profileId':
            Provider.of<AuthServices>(context, listen: false).getFinalUid,
        'to': 'profile',
      };

      try {
        http.Response response =
            await http.post(Uri.parse('https://fcm.googleapis.com/fcm/send'),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'Authorization':
                      'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ'
                },
                body: jsonEncode(<String, dynamic>{
                  'notification': <String, dynamic>{
                    'title': Provider.of<AuthServices>(context, listen: false)
                        .getName,
                    'body': 'started following you'
                  },
                  'priority': 'high',
                  'data': data,
                  'to': token
                }));

        if (response.statusCode == 200) {
          print("Yeh notification is sent");
        } else {
          print("Error");
        }
      } catch (e) {}
    }
  }

  Future sendJoinRequestNotification(
      {required BuildContext context,
      required token,
      required bool requestToJoinPrivatePostChatNotification,
      required id}) async {
    if (requestToJoinPrivatePostChatNotification == true) {
      final data = {
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'id': '1',
        'status': 'done',
        'message': Provider.of<AuthServices>(context, listen: false).getName,
        'postId': '',
        'profileId': '',
        'groupChatId': '',
        'privateChatId': '',
        'requestId': id,
        'to': 'postChatJoinRequestDetail',
      };

      try {
        http.Response response =
            await http.post(Uri.parse('https://fcm.googleapis.com/fcm/send'),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'Authorization':
                      'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ'
                },
                body: jsonEncode(<String, dynamic>{
                  'notification': <String, dynamic>{
                    'title': Provider.of<AuthServices>(context, listen: false)
                        .getName,
                    'body': 'wants to join your post chat'
                  },
                  'priority': 'high',
                  'data': data,
                  'to': token
                }));

        if (response.statusCode == 200) {
          print("Yeh notification is sent");
        } else {
          print("Error");
        }
      } catch (e) {}
    }
  }

  Future sendJoinPostChatNotification({
    required BuildContext context,
    required token,
    required bool joinedPostChatNotification,
    required id,
  }) async {
    if (joinedPostChatNotification == true) {
      final data = {
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'id': '1',
        'status': 'done',
        'message': Provider.of<AuthServices>(context, listen: false).getName,
        'postId': id,
        'profileId': '',
        'requestId': '',
        'groupChatId': '',
        'privateChatId': '',
        'to': 'post-detail',
      };

      try {
        http.Response response =
            await http.post(Uri.parse('https://fcm.googleapis.com/fcm/send'),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'Authorization':
                      'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ'
                },
                body: jsonEncode(<String, dynamic>{
                  'notification': <String, dynamic>{
                    'title': Provider.of<AuthServices>(context, listen: false)
                        .getName,
                    'body': 'joined your post chat'
                  },
                  'priority': 'high',
                  'data': data,
                  'to': token
                }));

        if (response.statusCode == 200) {
          print("Yeh notification is sent");
        } else {
          print("Error");
        }
      } catch (e) {}
    }
  }

  Future sendRequestAcceptedNotification({
    required BuildContext context,
    required token,
    required postId,
  }) async {
    final data = {
      'click_action': 'FLUTTER_NOTIFICATION_CLICK',
      'id': '1',
      'status': 'done',
      'message': Provider.of<AuthServices>(context, listen: false).getName,
      'postId': postId,
      'requestId': '',
      'profileId': '',
      'groupChatId': '',
      'privateChatId': '',
      'to': 'post-detail',
    };

    try {
      http.Response response =
          await http.post(Uri.parse('https://fcm.googleapis.com/fcm/send'),
              headers: <String, String>{
                'Content-Type': 'application/json',
                'Authorization':
                    'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ'
              },
              body: jsonEncode(<String, dynamic>{
                'notification': <String, dynamic>{
                  'title':
                      Provider.of<AuthServices>(context, listen: false).getName,
                  'body': 'accepted your post chat join request'
                },
                'priority': 'high',
                'data': data,
                'to': token
              }));

      if (response.statusCode == 200) {
        print("Yeh notification is sent");
      } else {
        print("Error");
      }
    } catch (e) {}
  }

  Future sendNewPostMessageNotification({
    required BuildContext context,
    required String postId,
  }) async {
    FirebaseFirestore.instance
        .collection('all_posts')
        .doc(postId)
        .collection('joined')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) {
        if (doc["muted"] == false &&
            Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                doc['uid']) {
          FirebaseFirestore.instance
              .collection('users')
              .doc(doc['uid'])
              .get()
              .then((DocumentSnapshot documentSnapshot) async {
            if (documentSnapshot.exists) {
              String jUToken = documentSnapshot['token'];

              print('JUTOKEN :---- $jUToken');
              final data = {
                'click_action': 'FLUTTER_NOTIFICATION_CLICK',
                'id': '1',
                'status': 'done',
                'message': "You have new messages",
                'postId': postId,
                'requestId': '',
                'profileId': '',
                'groupChatId': '',
                'privateChatId': '',
                'to': 'post-chat',
              };

              try {
                http.Response response = await http.post(
                    Uri.parse('https://fcm.googleapis.com/fcm/send'),
                    headers: <String, String>{
                      'Content-Type': 'application/json',
                      'Authorization':
                          'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ',
                    },
                    body: jsonEncode(<String, dynamic>{
                      'notification': <String, dynamic>{
                        'title': "You have new messages",
                        'body': 'Check your joined posts',
                      },
                      'priority': 'high',
                      'data': data,
                      'to': '$jUToken',
                    }));

                if (response.statusCode == 200) {
                  print("Yeh notification is sent");
                } else {
                  print("Error");
                }
              } catch (e) {}
            } else {
              print('Document does not exist on the database');
            }
          });
        }
      });
    });
  }

  Future sendNewGroupMessageNotification({
    required BuildContext context,
    required String id,
    required groupName,
  }) async {
    FirebaseFirestore.instance
        .collection('groups')
        .doc(id)
        .collection('joined_users')
        .get()
        .then((QuerySnapshot querySnapshot) {
      querySnapshot.docs.forEach((doc) {
        if (doc["muted"] == false &&
            Provider.of<AuthServices>(context, listen: false).getFinalUid !=
                doc['uid']) {
          FirebaseFirestore.instance
              .collection('users')
              .doc(doc['uid'])
              .get()
              .then((DocumentSnapshot documentSnapshot) async {
            if (documentSnapshot.exists) {
              String jUToken = documentSnapshot['token'];

              print('JUTOKEN :---- $jUToken');
              final data = {
                'click_action': 'FLUTTER_NOTIFICATION_CLICK',
                'id': '1',
                'status': 'done',
                'message':
                    '${Provider.of<AuthServices>(context, listen: false).getUsername} sent a message',
                'postId': '',
                'requestId': '',
                'profileId': '',
                'groupChatId': id,
                'privateChatId': '',
                'to': 'group-chat',
              };

              try {
                http.Response response = await http.post(
                    Uri.parse('https://fcm.googleapis.com/fcm/send'),
                    headers: <String, String>{
                      'Content-Type': 'application/json',
                      'Authorization':
                          'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ',
                    },
                    body: jsonEncode(<String, dynamic>{
                      'notification': <String, dynamic>{
                        'title': groupName,
                        'body':
                            '${Provider.of<AuthServices>(context, listen: false).getUsername} sent a message',
                      },
                      'priority': 'high',
                      'data': data,
                      'to': '$jUToken',
                    }));

                if (response.statusCode == 200) {
                  print("Yeh notification is sent");
                } else {
                  print("Error");
                }
              } catch (e) {}
            } else {
              print('Document does not exist on the database');
            }
          });
        }
      });
    });
  }

  Future sendNewMessageNotification({
    required BuildContext context,
    required token,
    required bool muted,
    required bool isRequestAccepted,
  }) async {
    isRequestAccepted = true;
    if (muted == false && isRequestAccepted == true) {
      final data = {
        'click_action': 'FLUTTER_NOTIFICATION_CLICK',
        'id': '1',
        'status': 'done',
        'message': Provider.of<AuthServices>(context, listen: false).getName,
        'postId': '',
        'requestId': '',
        'groupChatId': '',
        'privateChatId': '',
        'profileId':
            Provider.of<AuthServices>(context, listen: false).getFinalUid,
        'to': 'private-chat',
      };

      try {
        http.Response response =
            await http.post(Uri.parse('https://fcm.googleapis.com/fcm/send'),
                headers: <String, String>{
                  'Content-Type': 'application/json',
                  'Authorization':
                      'key=AAAAJG35CK4:APA91bGy9zq9rAGnRW1ERDgLCW0Oel2rwWXpifObuOB1OqioVMWVx8KVsE8JoVAhShBK46OcEAhwnrGFLDhHJhHmGiWl2ON8dUza36km8yPKZHl0cxgFSaJ8VK8zyImTUU7CWD36OtKQ'
                },
                body: jsonEncode(<String, dynamic>{
                  'notification': <String, dynamic>{
                    'title': Provider.of<AuthServices>(context, listen: false)
                        .getName,
                    'body': 'sent you a message'
                  },
                  'priority': 'high',
                  'data': data,
                  'to': token
                }));

        if (response.statusCode == 200) {
          print("Yeh notification is sent");
        } else {
          print("Error");
        }
      } catch (e) {}
    }
  }
}
