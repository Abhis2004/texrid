// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:url_launcher/url_launcher.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';

class BasicCommonServices with ChangeNotifier {
  bool loading = false;
  bool get getLoading => loading;

  bool allDone = false;
  bool get getAllDone => allDone;

  bool passwordObscureText = true;
  bool get getPasswordObscureText => passwordObscureText;

  bool safeModeBool = true;
  bool get getSafeModeBool => safeModeBool;

  allDoneTOrF({required bool des}) {
    allDone = des;
    notifyListeners();
  }

  showHidePassword() {
    passwordObscureText = !passwordObscureText;
    notifyListeners();
  }

  loadingTOrF({required loadingBool}) {
    loading = loadingBool;
    notifyListeners();
  }

  Future safeModeFn() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getBool('safeMode') == true) {
      safeModeBool = true;
    } else if (prefs.getBool('safeMode') == null ||
        prefs.getBool('safeMode') == false) {
      safeModeBool = false;
    }
  }

  launchUrls({required link}) async {
    print(link);
    if (link.contains('http')) {
      if (!await launch(link)) throw 'Could not launch $link';
    } else {
      if (!await launch('https://$link')) throw 'Could not launch $link';
    }
  }

  setAvatarProfilePic({required BuildContext context, required index}) async {
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .update({"profilePic": "offine-default-avatars/p$index"});
    Provider.of<AuthServices>(context, listen: false).profilePic =
        "offine-default-avatars/p$index";
    Navigator.pop(context);

    Provider.of<BasicCommonWidgets>(context, listen: false)
        .successAlert(context: context, text: "Profile avatar updated!");
    notifyListeners();
  }

  Future toProfileByUid({
    required BuildContext context,
    required String uid,
  }) async {
    var docSnapshot =
        await FirebaseFirestore.instance.collection("users").doc(uid).get();
    if (docSnapshot.exists) {
      Map<String, dynamic>? data = docSnapshot.data();
      var uName = data?['username'];
      context.pushNamed(RouteConstants.profile, params: {
        'username': uName.toString().trim(),
      });
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: "Can't find the user.");
    }
  }

  String getExtensionFromUrl({required String url}) {
    Uri uri = Uri.parse(url);
    String path = uri.path;

    List<String> parts = path.split('.');
    String potentialExtension =
        parts.isNotEmpty ? parts.last.split('?').first : '';

    return potentialExtension.isNotEmpty
        ? potentialExtension.toLowerCase()
        : '';
  }
}
