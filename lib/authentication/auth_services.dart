// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:texrid/account/account_widget.dart';
import 'package:texrid/authentication/auth_widgets.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/services/app_and_device_detail.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/authentication/forgot_password.dart';
import '../app_notifications/app_notification_services.dart';
import '../widgets/basic_common_widgets.dart';
import 'package:texrid/offensive_words_filter/bad_words.dart' as b_word;

class AuthServices with ChangeNotifier {
  final FirebaseAuth auth = FirebaseAuth.instance;
  // final textFieldController = TextFieldEditorConstant();

  String? finalUid;
  String? get getFinalUid => finalUid;

  String? username;
  String? get getUsername => username;

  String? name;
  String? get getName => name;

  String? bio;
  String? get getBio => bio;

  String? link;
  String? get getLink => link;

  String? email;
  String? get getEmail => email;

  String? profilePic;
  String? get getProfilePic => profilePic;

  Timestamp? dob;
  Timestamp? get getDob => dob;

  bool? verified;
  bool? get getVerified => verified;

  bool? authenticated;
  bool? get getAuthenticated => authenticated;

  User? user;
  User? get getUser => user;
  String? userUid;
  String? get getUseruid => userUid;

  DateTime currentDate = DateTime.now();
  DateTime get getCurrentDate => currentDate;
  DateTime date = DateTime.now();
  DateTime get getDate => date;
  final filter = b_word.Filter();

  Future initUserData(BuildContext context) async {
    return FirebaseFirestore.instance
        .collection('users')
        .doc(finalUid)
        .get()
        .then((doc) {
      print('fetching user data!');
      username = doc.data()!['username'];
      name = doc.data()!['name'];
      bio = doc.data()!['bio'];
      link = doc.data()!['link'];
      email = doc.data()!['email'];
      profilePic = doc.data()!['profilePic'];
      dob = doc.data()!['D-O-B'];
      verified = doc.data()!['verified'];
      authenticated = doc.data()!['authenticated'];
      notifyListeners();
      print(username);
      print(name);
      print(bio);
      print(link);
      print(email);
      print(profilePic);
      print(dob);
      print(verified);
      print(authenticated);
    });
  }

  Future logIntoAccount({
    required BuildContext context,
    required String email,
    required String password,
  }) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      UserCredential userCredential = await auth.signInWithEmailAndPassword(
          email: email, password: password);
      user = userCredential.user;
      userUid = user!.uid;

      prefs.setString('uid', userUid!);
      finalUid = userUid;

      if (user != null) {
        FirebaseFirestore.instance
            .collection('users')
            .doc(userUid)
            .collection('devices')
            .doc(Provider.of<AppAndDeviceDetail>(context, listen: false).getDid)
            .set({
          'brand':
              Provider.of<AppAndDeviceDetail>(context, listen: false).getBrand,
          'model':
              Provider.of<AppAndDeviceDetail>(context, listen: false).getModel,
          'id': Provider.of<AppAndDeviceDetail>(context, listen: false).getDid,
          'token': Provider.of<AppNotificationServices>(context, listen: false)
              .getToken,
          'time': DateTime.now(),
        });
      }
    } catch (e) {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: e.toString());
    }
    notifyListeners();
  }

  login({required BuildContext context, required textFieldController}) {
    if (textFieldController.emailController.text.isEmpty ||
        textFieldController.passwordController.text.isEmpty) {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: 'Fill all the data!');
    } else {
      Provider.of<BasicCommonServices>(context, listen: false)
          .loadingTOrF(loadingBool: true);

      logIntoAccount(
        context: context,
        email: textFieldController.emailController.text,
        password: textFieldController.passwordController.text,
      ).whenComplete(() {
        if (finalUid == null) {
          Provider.of<BasicCommonServices>(context, listen: false)
              .loadingTOrF(loadingBool: false);
          // if (kIsWeb) {
          //   Provider.of<BasicCommonServices>(context, listen: false)
          //       .loadingTOrF(loadingBool: false);
          //   context.pushNamed(RouteConstants.homePage);
          // } else {

          //}
        } else {
          callIt(context: context, loginAlert: true);
        }
      });
    }
  }

  callIt({required BuildContext context, required bool loginAlert}) async {
    await getValidationData();
    initUserData(context);
    await Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getRPList(context);
    await Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBBlist(context: context);
    await Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .getBUList(context: context);
    Navigator.pop(context);
    if (loginAlert == true) {
      Provider.of<AuthWidgets>(context, listen: false).loggedIn(context);
    } else if (loginAlert == false) {
      Provider.of<AuthWidgets>(context, listen: false).tryTheme(context: context);
      Provider.of<AuthWidgets>(context, listen: false).signedUp(context: context);
      
    }
    Provider.of<BasicCommonServices>(context, listen: false)
        .loadingTOrF(loadingBool: false);
    Provider.of<AppAndDeviceDetail>(context, listen: false).gVer(context);
    await Provider.of<AppNotificationServices>(context, listen: false)
        .requestPermission(context);
    await Provider.of<AppNotificationServices>(context, listen: false).dToken();
    Provider.of<AppNotificationServices>(context, listen: false)
        .notificationLisn(context: context);
    Provider.of<AppNotificationServices>(context, listen: false)
        .updateToken(context);
    await Provider.of<AppAndDeviceDetail>(context, listen: false)
        .getDeviceValidationData();
    await Provider.of<AppAndDeviceDetail>(context, listen: false)
        .getDeviceInfo();

    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection('devices')
          .doc(Provider.of<AppAndDeviceDetail>(context, listen: false).getDid)
          .get();
      Provider.of<AppAndDeviceDetail>(context, listen: false).isDeviceExists =
          doc.exists;

      if (Provider.of<AppAndDeviceDetail>(context, listen: false)
              .isDeviceExists ==
          false) {
        Provider.of<AuthServices>(context, listen: false)
            .logOut(context: context, defaultLogout: true);
      }
    }
  }

  Future getValidationData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    finalUid = prefs.getString('uid');
  }

  Future forgotPassword({required BuildContext context, required email}) async {
    try {
      await auth.sendPasswordResetEmail(email: email);
      Provider.of<BasicCommonServices>(context, listen: false)
          .loadingTOrF(loadingBool: false);
      Provider.of<ForgotPassword>(context, listen: false)
          .mailSent(context: context, email: email);
      // final snackBar = SnackBar(
      //     content: Text(
      //         "Password reset email sent to $email. Check SPAM BOX if you can't find the mail."));
      // ScaffoldMessenger.of(context).showSnackBar(snackBar);
    } catch (e) {
      Provider.of<BasicCommonServices>(context, listen: false)
          .loadingTOrF(loadingBool: false);
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: e.toString());
      // final sBar = SnackBar(content: Text(e.toString()));
      // ScaffoldMessenger.of(context).showSnackBar(sBar);
    }
    notifyListeners();
  }

  Future logOut({required BuildContext context, required defaultLogout}) async {
    String tempUid = finalUid.toString();
    //todo: show modal progress indicator
    SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      String? themeColor = prefs.getString("themeColor");

      finalUid = null;
      if (defaultLogout == false) {
        Provider.of<AccountWidget>(context, listen: false)
            .mailSent(context: context);
      } else {
        Provider.of<AuthWidgets>(context, listen: false).gotLoggedOut(context);
      }

      await auth.signOut().whenComplete(() async {
        prefs.clear();
        prefs.setString("themeColor", themeColor!);

        await FirebaseFirestore.instance
            .collection('users')
            .doc(tempUid)
            .update({
          'token': '',
        }).whenComplete(
          () => tempUid = "",
        );

        await Provider.of<AppAndDeviceDetail>(context, listen: false)
            .getDeviceValidationData();
        Provider.of<AppAndDeviceDetail>(context, listen: false).getDeviceInfo();
        Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
            .blockedByUserList = [];
        Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
            .blockedUserList = [];
        Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
            .reportedPostList = [];
        // await FirebaseFirestore.instance
        //     .collection('users')
        //     .doc(Provider.of<HomeServices>(context, listen: false).getFinalUid)
        //     .collection('devices')
        //     .doc(Provider.of<HomeServices>(context, listen: false).getDid)
        //     .delete();

        // Provider.of<ProfileServices>(context, listen: false).blockedUserList =
        //     [];
        // Provider.of<ProfileServices>(context, listen: false).blockedByUserList =
        //     [];
        Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
            .reportedPostList = [];

        // Provider.of<HomeServices>(context, listen: false).isLoggedin = false;
        //todo: check isloggedin
      });
    } catch (e) {
      print("eeeeeeeeeeee $e");
    }
    notifyListeners();
  }

  Future createAccount({
    required BuildContext context,
    required String username,
    required String name,
    required String email,
    required String password,
    required DateTime dob,
  }) async {
    final appAndDeviceDetail =
        Provider.of<AppAndDeviceDetail>(context, listen: false);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    try {
      UserCredential userCredential = await auth.createUserWithEmailAndPassword(
          email: email, password: password);
      user = userCredential.user;
      userUid = user!.uid;

      prefs.setString('uid', userUid!);
      finalUid = userUid;

      if (user != null) {
        await FirebaseFirestore.instance.collection('users').doc(userUid).set({
          'username': username.trim(),
          'name': name.trim(),
          'banned': false,
          'bio': "",
          'link': "",
          'email': email.trim(),
          'follower': 0,
          'following': 0,
          'posts': 0,
          'D-O-B': dob,
          'profileId': userUid.toString().trim(),
          'profilePic': 'https://firebasestorage'
              '.googleapis.com/v0/b/texrid.ap'
              'pspot.com/o/no_profile_picture%2Fno_profi'
              'le_picture.png?alt=media&token=5342822c-1b'
              '80-4e1d-9a00-eeb70a9e46c7',
          'verified': false,
          'authenticated': false,
          'joined': DateTime.now(),
          'followNotification': true,
          'postMentionNotification': true,
          'newPostByFollowingNotification': true,
          'joinedPostChatNotification': true,
          'requestToJoinPrivatePostChatNotification': true,
        });
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userUid)
            .collection('devices')
            .doc(appAndDeviceDetail.getDid)
            .set({
          'brand': appAndDeviceDetail.getBrand,
          'model': appAndDeviceDetail.getModel,
          'id': appAndDeviceDetail.getDid,
          'token': Provider.of<AppNotificationServices>(context, listen: false)
              .getToken,
          'time': DateTime.now(),
        });
      }
    } catch (e) {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: e.toString());
    }
    notifyListeners();
  }

  Future signup(
      {required BuildContext context, required textFieldController}) async {
    final valid =
        await usernameCheck(usernameC: textFieldController.usernameController);
    Provider.of<BasicCommonServices>(context, listen: false)
        .loadingTOrF(loadingBool: true);
    if (textFieldController.usernameController.text.isNotEmpty &&
        textFieldController.nameController.text.isNotEmpty &&
        textFieldController.emailController.text.isNotEmpty &&
        textFieldController.passwordController.text.isNotEmpty) {
      if (textFieldController.nameController.text.trim().toString().length >
              50 ||
          textFieldController.nameController.text.trim().toString().length <
              5) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: 'Name should be between 5 to 50 characters.');
        Provider.of<BasicCommonServices>(context, listen: false)
            .loadingTOrF(loadingBool: false);
      } else {
        if (textFieldController.usernameController.text
                    .trim()
                    .toString()
                    .length >
                15 ||
            textFieldController.usernameController.text
                    .trim()
                    .toString()
                    .length <
                5) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
              context: context,
              error: 'Username should be between 5 to 15 characters.');
          Provider.of<BasicCommonServices>(context, listen: false)
              .loadingTOrF(loadingBool: false);
        } else {
          if (filter
              .isProfane(textFieldController.nameController.text.toString())) {
            Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
                context: context,
                error:
                    'Inappropriate text in name, like profanity or crude and offensive terms.');
            Provider.of<BasicCommonServices>(context, listen: false)
                .loadingTOrF(loadingBool: false);
          } else {
            if (filter.isProfane(
                textFieldController.usernameController.text.toString())) {
              Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
                  context: context,
                  error:
                      'Inappropriate text in username, like profanity or crude and offensive terms.');

              Provider.of<BasicCommonServices>(context, listen: false)
                  .loadingTOrF(loadingBool: false);
            } else {
              if (!valid) {
                Provider.of<BasicCommonServices>(context, listen: false)
                    .loadingTOrF(loadingBool: false);
                Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
                    context: context,
                    error:
                        'This Username is chosen by another user. Try another!');
              } else {
                createAccount(
                  context: context,
                  username: textFieldController.usernameController.text
                      .toLowerCase()
                      .trim(),
                  name: textFieldController.nameController.text.trim(),
                  email: textFieldController.emailController.text.trim(),
                  password: textFieldController.passwordController.text.trim(),
                  dob: date,
                ).whenComplete(() {
                  if (finalUid != null) {
                    callIt(context: context, loginAlert: false);
                  } else {
                    Provider.of<BasicCommonServices>(context, listen: false)
                        .loadingTOrF(loadingBool: false);
                  }
                });
              }
            }
          }
        }
      }
    } else {
      Provider.of<BasicCommonServices>(context, listen: false)
          .loadingTOrF(loadingBool: false);
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: 'Fill all the data!');
    }
  }

  Future<bool> usernameCheck({required usernameC}) async {
    final result = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: usernameC.text.trim())
        .get();
    return result.docs.isEmpty;
  }

  removeDevices({required id}) async {
    await FirebaseFirestore.instance
        .collection('users')
        .doc(finalUid)
        .collection('devices')
        .doc(id)
        .delete();
  }
}
