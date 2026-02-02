import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:texrid/add_post/add_post.dart';
import 'package:texrid/authentication/login.dart';
import 'package:texrid/authentication/login_activity.dart';
import 'package:texrid/chat/chat_requests.dart';
import 'package:texrid/chat/chats_list.dart';
import 'package:texrid/chat/group_chat.dart';
import 'package:texrid/followers_and_followings/followers.dart';
import 'package:texrid/hashtag/hashtag.dart';
import 'package:texrid/joined_posts/join_post_request.dart';
import 'package:texrid/joined_posts/joined_posts.dart';
import 'package:texrid/link_post_detail/link_post_detail.dart';
import 'package:texrid/notification/notifications.dart';
import 'package:texrid/profile/profile.dart';
import 'package:texrid/report_block_and_suggestions/blocked_profiles.dart';
import 'package:texrid/report_block_and_suggestions/reported_posts.dart';
import 'package:texrid/search/search.dart';
import 'package:texrid/authentication/signup.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/settings_and_more/app_settings.dart';
import 'package:texrid/settings_and_more/notification_settings.dart';
import 'package:texrid/terms_of_use_and_privacy_policy/privacy_policy.dart';
import 'package:texrid/terms_of_use_and_privacy_policy/terms_of_use.dart';
import 'package:texrid/theme/custom_theme.dart';

import '../account/account.dart';
import '../chat/post_chat.dart';
import '../chat/private_chat.dart';
import '../edit_profile/edit_profile.dart';
import '../feeds/feeds.dart';
import '../followers_and_followings/followings.dart';
import '../home/home.dart';
import '../joined_posts/join_post_request_detail.dart';
import '../page_not_found.dart';

class AppRouter {
  GoRouter router = GoRouter(
    routes: [
      GoRoute(
        name: RouteConstants.home,
        path: '/',
        pageBuilder: (context, state) {
          return const MaterialPage(
            child: Home(),
          );
        },
        routes: [
          GoRoute(
            name: RouteConstants.feeds,
            path: 'feeds',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: Feeds(),
              );
            },
          ),

          ///feeds

          GoRoute(
            name: RouteConstants.search,
            path: 'search',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: Search(),
              );
            },
          ),

          ///search

          GoRoute(
            name: RouteConstants.addPost,
            path: 'add-post',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: AddPost(),
              );
            },
          ),

          ///add-post

          GoRoute(
            name: RouteConstants.notifications,
            path: 'notifications',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: Notifications(),
              );
            },
          ),

          ///notifications

          GoRoute(
            name: RouteConstants.blockedProfiles,
            path: 'blocked-profiles',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: BlockedProfiles(),
              );
            },
          ),

          ///blocked profiles

          GoRoute(
            name: RouteConstants.theme,
            path: 'theme',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: CustomTheme(),
              );
            },
          ),

          ///theme

          GoRoute(
            name: RouteConstants.account,
            path: 'account',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: Account(),
              );
            },
          ),

          ///account

          GoRoute(
            name: RouteConstants.reportedPosts,
            path: 'reported-posts',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: ReportedPosts(),
              );
            },
          ),

          ///reported posts

          GoRoute(
            name: RouteConstants.loginActivity,
            path: 'login-activity',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: LoginActivity(),
              );
            },
          ),

          ///login activity

          GoRoute(
            name: RouteConstants.profile,
            path: 'profile/:username',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: Profile(
                  username: state.params['username']!,
                ),
              );
            },
          ),

          ///profile

          GoRoute(
            name: RouteConstants.hashtag,
            path: 'hashtag/:hashtag',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: Hashtag(
                  hashtag: state.params['hashtag']!,
                ),
              );
            },
          ),

          ///hashtag

          GoRoute(
            name: RouteConstants.login,
            path: 'login',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: Login(),
              );
            },
          ),

          ///login

          GoRoute(
            name: RouteConstants.signup,
            path: 'signup',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: Signup(),
              );
            },
          ),

          ///signup

          GoRoute(
            name: RouteConstants.termsOfUse,
            path: 'terms-of-use',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: TermsOfUse(),
              );
            },
          ),

          ///terms of use

          GoRoute(
            name: RouteConstants.privacyPolicy,
            path: 'privacy-policy',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: PrivacyPolicy(),
              );
            },
          ),

          ///privacy policy

          GoRoute(
            name: RouteConstants.pageNotFound,
            path: 'page-not-found',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: PageNotFound(),
              );
            },
          ),

          ///page not found

          GoRoute(
            name: RouteConstants.settings,
            path: 'settings',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: AppSettings(),
              );
            },
          ),

          ///settings

          GoRoute(
            name: RouteConstants.editProfile,
            path: 'edit-profile',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: EditProfile(),
              );
            },
          ),

          ///edit profile

          GoRoute(
            name: RouteConstants.joinedPosts,
            path: 'joined-posts',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: JoinedPosts(),
              );
            },
          ),

          ///joined posts

          GoRoute(
            name: RouteConstants.postChatJoinRequest,
            path: 'post-chat-join-requests',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: JoinPostRequest(),
              );
            },
          ),

          ///Join Post Request

          GoRoute(
            name: RouteConstants.postChatJoinRequestDetail,
            path: 'post-chat-join-request/detail/:id',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: JoinPostRequestDetail(
                  id: state.params['id']!,
                ),
              );
            },
          ),

          ///Join post request detail
          
          // GoRoute(
          //   name: RouteConstants.postInfo,
          //   path: 'post-info/id/:id',
          //   pageBuilder: (context, state) {
          //     return MaterialPage(
          //       child: PostInfo(
          //         postId: state.params['id']!,
          //       ),
          //     );
          //   },
          // ),
          
           ///post info

          GoRoute(
            name: RouteConstants.chats,
            path: 'chats',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: ChatsList(),
              );
            },
          ),

          ///chats
          
          GoRoute(
            name: RouteConstants.chatsRequests,
            path: 'chats-requests',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: ChatRequests(),
              );
            },
          ),

          ///chats requests

          GoRoute(
            name: RouteConstants.privateChat,
            path: 'chat/id/:id',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: PrivateChat(
                  id: state.params['id']!,
                ),
              );
            },
          ),

          ///private chat page
          
          GoRoute(
            name: RouteConstants.postChat,
            path: 'post/chat/id/:id',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: PostChat(
                  id: state.params['id']!,
                ),
              );
            },
          ),

          ///post chat page
          
          GoRoute(
            name: RouteConstants.groupChat,
            path: 'group/chat/id/:id',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: GroupChat(
                  id: state.params['id']!,
                ),
              );
            },
          ),

          ///group chat page

          GoRoute(
            name: RouteConstants.notificationSettings,
            path: 'notification-settings',
            pageBuilder: (context, state) {
              return const MaterialPage(
                child: NotificationSettingsClass(),
              );
            },
          ),

          ///Notification Settings

          GoRoute(
            name: RouteConstants.postDetail,
            path: 'post-detail/id/:id',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: LinkPostDetail(
                  id: state.params['id']!,
                ),
              );
            },
          ),

          ///post detail

          GoRoute(
            name: RouteConstants.followers,
            path: 'followers/:username',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: Followers(
                  username: state.params['username']!,
                ),
              );
            },
          ),

          ///followers

          GoRoute(
            name: RouteConstants.followings,
            path: 'followings/:username',
            pageBuilder: (context, state) {
              return MaterialPage(
                child: Followings(
                  username: state.params['username']!,
                ),
              );
            },
          ),

          ///followings
        ],
      ),

      ///home
    ],
    errorBuilder: (context, state) => const PageNotFound(),
  );
}
