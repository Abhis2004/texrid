import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/settings_and_more/settings_and_more_widgets.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../theme/theme_services.dart';

class AppSettings extends StatefulWidget {
  const AppSettings({Key? key}) : super(key: key);

  @override
  _AppSettingsState createState() => _AppSettingsState();
}

class _AppSettingsState extends State<AppSettings> {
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
    return Consumer2<SettingsAndMoreWidgets, ThemeServices>(
        builder: (context, settingsAndMoreWidgets, themeServices, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        appBar: AppBar(
        iconTheme: IconThemeData(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          automaticallyImplyLeading: kIsWeb ? false : true,
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .appBarColor,
          title: Text(
            'Settings',
            style: TextStyle(
              color: Provider.of<ThemeServices>(context, listen: false).textColor,
              fontSize: 25.0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              settingsAndMoreWidgets.accountSettingsBody(context: context),
              settingsAndMoreWidgets.appSettingsBody(context: context),
            ],
          ),
        ),
      );
    });
  }

  desktopBody() {
    return Consumer2<SettingsAndMoreWidgets, ThemeServices>(
        builder: (context, settingsAndMoreWidgets, themeServices, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        appBar: AppBar(
        iconTheme: IconThemeData(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          automaticallyImplyLeading: kIsWeb ? false : true,
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .appBarColor,
          title: Text(
            'Settings',
            style: TextStyle(
              color: Provider.of<ThemeServices>(context, listen: false).textColor,
              fontSize: 25.0,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Expanded(
                flex: 2,
                child: settingsAndMoreWidgets.accountSettingsBody(
                    context: context),
              ),
              Container(
                width: 1,
                height: MediaQuery.of(context).size.height,
                //color: Colors.grey,
              ),
              Expanded(
                flex: 2,
                child: settingsAndMoreWidgets.appSettingsBody(context: context),
              ),
              Expanded(
                flex: 3,
                child: Container(),
              ),
            ],
          ),
        ),
      );
    });
  }
}
