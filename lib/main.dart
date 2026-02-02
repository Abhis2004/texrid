import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/account/account_services.dart';
import 'package:texrid/authentication/auth_widgets.dart';
import 'package:texrid/chat/group_chat_services.dart';
import 'package:texrid/chat/message_widgets.dart';
import 'package:texrid/chat/private_chat_services.dart';
import 'package:texrid/profile/profile_services.dart';
import 'package:texrid/profile/profile_widgets.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/report_block_and_suggestions/report_block_and_suggestions_widget.dart';
import 'package:texrid/search/searchServices.dart';
import 'package:texrid/search/search_widgets.dart';
import 'package:texrid/settings_and_more/settings_and_more_services.dart';
import 'package:texrid/settings_and_more/settings_and_more_widgets.dart';
import 'package:texrid/text_field/special_text_fields.dart';
import 'package:texrid/theme/theme_services.dart';
import 'package:texrid/theme/theme_widget.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import 'package:texrid/routes/router.dart';
import 'package:texrid/services/app_and_device_detail.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/dynamic_link/dymaic_links_services.dart';
import 'package:texrid/app_notifications/app_notification_services.dart';
import 'package:texrid/posts/query_post_data.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/bottom_navigation_bar.dart';
import 'package:texrid/widgets/buttons.dart';
import 'package:texrid/authentication/forgot_password.dart';
import 'package:texrid/posts/posts_widget.dart';
import 'package:texrid/text_field/text_fields.dart';
import 'package:url_strategy/url_strategy.dart';
import 'account/account_widget.dart';
import 'add_post/add_post_widgets.dart';
import 'add_post/add_post_services.dart';
import 'chat/chat_services.dart';
import 'chat/chat_widgets.dart';
import 'chat/media_upload.dart';
import 'chat/post_chat_services.dart';
import 'edit_profile/edit_profile_services.dart';
import 'edit_profile/edit_profile_widgets.dart';
import 'firebase_options.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'followers_and_followings/followers_and_followings_services.dart';
import 'hashtag/hashtag_services.dart';
import 'hashtag/hashtag_widgets.dart';
import 'joined_posts/join_post_request_widgets_and_services.dart';
import 'notification/notification_services.dart';
import 'notification/notification_widgets.dart';

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling a background message ${message.messageId}");
}

void main() async {
  Provider.debugCheckInvalidValueType = null;
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await FirebaseMessaging.instance.getInitialMessage();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  // SystemChrome.setPreferredOrientations(
  //     [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  setPathUrlStrategy();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    // FirebaseMessaging.onMessage.listen(showFlutterNotification);
    FlutterNativeSplash.remove();
    super.initState();
  }

  // void showFlutterNotification(RemoteMessage message) {
  //   RemoteNotification? notification = message.notification;
  //   AndroidNotification? android = message.notification?.android;
  //   print(notification!.title);
  //   print("####################################" * 50);
  //   //do anything here
  // }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthServices()),
        ChangeNotifierProvider(create: (_) => BasicCommonWidgets()),
        ChangeNotifierProvider(create: (_) => BasicCommonServices()),
        ChangeNotifierProvider(create: (_) => TextFields()),
        ChangeNotifierProvider(create: (_) => SpecialTextFields()),
        ChangeNotifierProvider(create: (_) => Buttons()),
        ChangeNotifierProvider(create: (_) => ForgotPassword()),
        ChangeNotifierProvider(create: (_) => BottomNavigationBarClass()),
        ChangeNotifierProvider(create: (_) => AppAndDeviceDetail()),
        ChangeNotifierProvider(create: (_) => AppNotificationServices()),
        ChangeNotifierProvider(create: (_) => DynamicLinkServices()),
        ChangeNotifierProvider(create: (_) => SkeletonLoading()),
        ChangeNotifierProvider(create: (_) => QueryPostDataClass()),
        ChangeNotifierProvider(create: (_) => PostsWidget()),
        ChangeNotifierProvider(create: (_) => NotificationServices()),
        ChangeNotifierProvider(create: (_) => NotificationWidgets()),
        ChangeNotifierProvider(create: (_) => AuthWidgets()),
        ChangeNotifierProvider(
            create: (_) => ReportBlockAndSuggestionsServices()),
        ChangeNotifierProvider(create: (_) => ReportBlockAndSuggestionWidget()),
        ChangeNotifierProvider(create: (_) => SettingsAndMoreWidgets()),
        ChangeNotifierProvider(create: (_) => SettingsAndMoreServices()),
        ChangeNotifierProvider(create: (_) => HashtagWidgets()),
        ChangeNotifierProvider(create: (_) => HashtagServices()),
        ChangeNotifierProvider(create: (_) => ProfileWidgets()),
        ChangeNotifierProvider(create: (_) => ProfileServices()),
        ChangeNotifierProvider(create: (_) => ThemeServices()),
        ChangeNotifierProvider(create: (_) => ThemeWidget()),
        ChangeNotifierProvider(create: (_) => AccountWidget()),
        ChangeNotifierProvider(create: (_) => AccountServices()),
        ChangeNotifierProvider(create: (_) => SearchServices()),
        ChangeNotifierProvider(create: (_) => SearchWidgets()),
        ChangeNotifierProvider(create: (_) => EditProfileServices()),
        ChangeNotifierProvider(create: (_) => EditProfileWidgets()),
        ChangeNotifierProvider(create: (_) => AddPostWidgets()),
        ChangeNotifierProvider(create: (_) => AddPostServices()),
        ChangeNotifierProvider(create: (_) => ChatServices()),
        ChangeNotifierProvider(create: (_) => ChatWidgets()),
        ChangeNotifierProvider(create: (_) => PrivateChatServices()),
        ChangeNotifierProvider(create: (_) => FollowersAndFollowingsServices()),
        ChangeNotifierProvider(create: (_) => PostChatServices()),
        ChangeNotifierProvider(create: (_) => GroupChatServices()),
        ChangeNotifierProvider(create: (_) => JoinPostRequestWidgetsAndServices()),
        ChangeNotifierProvider(create: (_) => MessageWidgets()),
        ChangeNotifierProvider(create: (_) => MediaUpload()),
      ],
      child: AdaptiveTheme(
        light: ThemeData(
          brightness: Brightness.light,
          primaryColor: Colors.white,
          primarySwatch: Colors.grey,
          backgroundColor: Colors.white,
          indicatorColor: Colors.blue,
          cardColor: Colors.grey[700],
        ),
        dark: ThemeData(
          brightness: Brightness.dark,
          primarySwatch: Colors.grey,
          primaryColor: Colors.black,
          backgroundColor: Colors.black,
          indicatorColor: Colors.blue,
          cardColor: Colors.grey[700],
        ),
        initial: AdaptiveThemeMode.dark,
        builder: (theme, darkTheme) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          // title: 'teXrid',
          theme: theme,
          darkTheme: darkTheme,
          routeInformationParser: AppRouter().router.routeInformationParser,

          routerDelegate: AppRouter().router.routerDelegate,
          routeInformationProvider: AppRouter().router.routeInformationProvider,
        ),
      ),
    );
  }
}
