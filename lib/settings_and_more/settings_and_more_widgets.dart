import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/authentication/auth_widgets.dart';
import 'package:texrid/report_block_and_suggestions/report_block_and_suggestions_widget.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/settings_and_more/settings_and_more_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';
import '../theme/theme_services.dart';

class SettingsAndMoreWidgets with ChangeNotifier {
  moreWidget(
      {required BuildContext context, required toSettings, required toTheme}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .alertBox(context: context, children: [
      Container(
        child: themeButton(context: context, toTheme: toTheme),
      ),
      Container(
        child: safeModeButton(
          context: context,
          inDialog: true,
        ),
      ),
      Provider.of<AuthServices>(context, listen: false).getFinalUid == null
          ? Container()
          : Container(
              child: suggestionButton(context: context),
            ),
      Provider.of<AuthServices>(context, listen: false).getFinalUid == null
          ? Container()
          : Container(
              child: settingsButton(context: context, toSettings: toSettings),
            ),
    ]);
  }

  settingsButton({required BuildContext context, required toSettings}) {
    return Container(
      child: Provider.of<Buttons>(context, listen: false).animationButton(
        context: context,
        path: "animations/settings.json",
        name: "Settings",
        onTap: toSettings,
      ),
    );
  }

  suggestionButton({required BuildContext context}) {
    return Container(
      child: Provider.of<Buttons>(context, listen: false).animationButton(
        context: context,
        path: "animations/suggestion.json",
        name: "Suggestion",
        onTap: () {
          Provider.of<ReportBlockAndSuggestionWidget>(context, listen: false)
              .suggestionWidget(
            context: context,
          );
        },
      ),
    );
  }

  notificationButton({required BuildContext context}) {
    return Container(
      child: Provider.of<Buttons>(context, listen: false).animationButton(
        context: context,
        path: "animations/notification_setting.json",
        name: "Notification settings",
        onTap: () {
          context.pushNamed(RouteConstants.notificationSettings);
        },
      ),
    );
  }

  themeButton({required BuildContext context, required toTheme}) {
    return Container(
      child: Provider.of<Buttons>(context, listen: false).animationButton(
        path: "animations/theme.json",
        name: "Themes",
        onTap: toTheme,
        context: context,
      ),
    );
    // return Container(
    //   child: Provider.of<Buttons>(context, listen: false).animationButton(
    //     context: context,
    //     path: Provider.of<ThemeServices>(context, listen: false)
    //                 .backgroundColor ==
    //             Colors.black
    //         ? "animations/day.json"
    //         : "animations/night.json",
    //     name: Provider.of<ThemeServices>(context, listen: false)
    //                 .backgroundColor ==
    //             Colors.black
    //         ? "Turn light mode on"
    //         : "Turn dark mode on",
    //     onTap: () {
    //       Provider.of<SettingsAndMoreServices>(context, listen: false)
    //           .changeTheme(context: context);
    //     },
    //   ),
    // );
  }

  safeModeButton({required BuildContext context, required inDialog}) {
    return Container(
      child:
          Provider.of<Buttons>(context, listen: false).animationButtonWithABout(
        context: context,
        path: "animations/shield.json",
        name: Provider.of<BasicCommonServices>(context, listen: false)
                    .getSafeModeBool ==
                true
            ? "Turn Safe mode off"
            : "Turn Safe mode on",
        description:
            "After turning on the safe mode all posts, messages in the post chat containing sesitive content which some people may find offensive or disturbing will be hidden.",
        onTap: () {
          Provider.of<SettingsAndMoreServices>(context, listen: false)
              .safeModeFn(
            context: context,
            inDialog: inDialog,
          );
        },
      ),
    );
  }

  appSettingsBody({required BuildContext context}) {
    final button = Provider.of<Buttons>(context, listen: false);
    return Consumer2<SettingsAndMoreServices, ThemeServices>(
        builder: (context, settingsAndMoreServices, themeServices, _) {
      return Column(
        children: [
          const SizedBox(height: 20.0),
          Row(
            children: [
              const SizedBox(width: 20.0),
              Text(
                "App settings",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20.0),
          Container(
            child: themeButton(
                context: context,
                toTheme: () {
                  context.pushNamed(RouteConstants.theme);
                }),
          ),
          Container(
            child: suggestionButton(context: context),
          ),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/terms_of_use.json",
                name: "Terms of use",
                onTap: () {
                  context.pushNamed(RouteConstants.termsOfUse);
                }),
          ),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/privacy_policy.json",
                name: "Privacy policy",
                onTap: () {
                  context.pushNamed(RouteConstants.privacyPolicy);
                }),
          ),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/log_out.json",
                name: "Log out",
                onTap: () {
                  Provider.of<AuthWidgets>(context, listen: false)
                      .logoutConfirmationWidget(context: context);
                }),
          ),
        ],
      );
    });
  }

  accountSettingsBody({required BuildContext context}) {
    final button = Provider.of<Buttons>(context, listen: false);
    return Consumer2<SettingsAndMoreServices, ThemeServices>(
        builder: (context, settingsAndMoreService, themeServices, _) {
      return Column(
        children: [
          const SizedBox(height: 20.0),
          Row(
            children: [
              const SizedBox(width: 20.0),
              Text(
                "Account settings",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20.0),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/account.json",
                name: "Account",
                onTap: () {
                  context.pushNamed(RouteConstants.account);
                }),
          ),
          Container(
            child: safeModeButton(context: context, inDialog: false),
          ),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/devices.json",
                name: "Login activity",
                onTap: () {
                  context.pushNamed(RouteConstants.loginActivity);
                }),
          ),
          Container(
            child: notificationButton(context: context),
          ),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/blocked.json",
                name: "Blocked profiles",
                onTap: () {
                  context.pushNamed(RouteConstants.blockedProfiles);
                }),
          ),
          Container(
            child: button.animationButton(
                context: context,
                path: "animations/report.json",
                name: "Reported posts",
                onTap: () {
                  context.pushNamed(RouteConstants.reportedPosts);
                }),
          ),
        ],
      );
    });
  }

}
