import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texrid/posts/query_post_data.dart';
import '../theme/theme_services.dart';
import '../services/basic_common_services.dart';

class SettingsAndMoreServices with ChangeNotifier {
  changeTheme({required BuildContext context}) {
    if (Provider.of<ThemeServices>(context, listen: false).backgroundColor ==
        Colors.black) {
      AdaptiveTheme.of(context).setLight();
    } else {
      AdaptiveTheme.of(context).setDark();
    }
  }

  safeModeFn({required BuildContext context, required inDialog}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (Provider.of<BasicCommonServices>(context, listen: false)
            .getSafeModeBool ==
        false) {
      prefs.setBool('safeMode', true);
      Provider.of<BasicCommonServices>(context, listen: false).safeModeFn();
    } else {
      prefs.setBool('safeMode', false);
      Provider.of<BasicCommonServices>(context, listen: false).safeModeFn();
    }
    if (inDialog == true) {
      Navigator.pop(context);
    }
    Provider.of<QueryPostDataClass>(context, listen: false)
        .queryFeedsPostData();
    notifyListeners();
  }
}
