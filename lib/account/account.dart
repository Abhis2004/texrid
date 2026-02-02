// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/account/account_services.dart';
import 'package:texrid/account/account_widget.dart';
import 'package:texrid/widgets/skeleton_loading.dart';

import '../authentication/auth_services.dart';
import '../authentication/forgot_password.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import '../widgets/buttons.dart';

class Account extends StatefulWidget {
  const Account({Key? key}) : super(key: key);

  @override
  _AccountState createState() => _AccountState();
}

class _AccountState extends State<Account> {
  User? user = FirebaseAuth.instance.currentUser;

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
          'Account',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: body(isDesktop: false),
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
          'Account',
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
          child: body(isDesktop: true),
        ),
      ),
    );
  }

  FutureBuilder<DocumentSnapshot<Object?>> body({required bool isDesktop}) {
    return FutureBuilder<DocumentSnapshot>(
      future: FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .get(),
      builder:
          (BuildContext context, AsyncSnapshot<DocumentSnapshot> snapshot) {
        if (snapshot.hasError) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .errorScreen(
            context: context,
            error: "Something went wrong",
          );
        }

        if (snapshot.hasData && !snapshot.data!.exists) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .errorScreen(
            context: context,
            error: "Document does not exist",
          );
        }

        if (snapshot.connectionState == ConnectionState.done) {
          Map<String, dynamic> data =
              snapshot.data!.data() as Map<String, dynamic>;
          DateTime currentDate = DateTime.now();
          DateTime dob = data["D-O-B"].toDate();
          DateTime joinedOn = data["joined"].toDate();
          return SingleChildScrollView(
            child: Center(
              child: Column(
                children: [
                  const SizedBox(height: 20.0),
                  Provider.of<BasicCommonWidgets>(context, listen: false)
                      .profilePicWidgetWithoutImageView(
                    context: context,
                    url: data["profilePic"],
                    radius: 60.0,
                    authenticated: data["authenticated"],
                    verified: data["verified"],
                  ),

                  ///Profile pic

                  const SizedBox(height: 20.0),
                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Name:",
                    title: data["name"],
                  ),

                  ///Name

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Username:",
                    title: "@${data["username"]}",
                  ),

                  ///Username

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Email:",
                    title: data["email"],
                  ),

                  ///Email

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Password:",
                    title: "**********",
                    trailing:
                        Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () {
                        Provider.of<ForgotPassword>(context, listen: false)
                            .forgotPasswordBox(context: context);
                      },
                      text: "Change password",
                    ),
                  ),

                  ///password

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "D-O-B:",
                    title: "${dob.day}/${dob.month}/${dob.year}",
                    trailing:
                        Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () async {
                        DateTime? newDate = await showDatePicker(
                          context: context,
                          initialDate: dob,
                          firstDate: DateTime(1900),
                          lastDate: DateTime(
                            currentDate.year,
                            currentDate.month,
                            currentDate.day,
                          ),
                        );
                        if (newDate == null) return;
                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "D-O-B": newDate,
                        }).whenComplete(() {
                          setState(() {});
                        });
                      },
                      text: "Update",
                    ),
                  ),

                  ///DOB

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Email verification:",
                    title: user != null && user!.emailVerified
                        ? "Completed"
                        : "Incomplete",
                    trailing:
                        Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () {
                        if (user != null && user!.emailVerified) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .successAlert(
                                  context: context,
                                  text: "This email is verified.");
                        } else {
                          Provider.of<AccountWidget>(context, listen: false)
                              .emailVerificationWidget(
                                  context: context,
                                  email: data["email"],
                                  onTap: () async {
                                    Navigator.pop(context);
                                    await user!.sendEmailVerification();
                                    Provider.of<AuthServices>(context,
                                            listen: false)
                                        .logOut(
                                            context: context,
                                            defaultLogout: false);
                                  });
                        }
                      },
                      text: user != null && user!.emailVerified
                          ? "Verfied"
                          : "Verify",
                    ),
                  ),

                  ///Email verification

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Profile authentication:",
                    title: data["authenticated"] == true
                        ? "Completed"
                        : "Incomplete",
                    trailing:
                        Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () async {
                        final docExist = await Provider.of<AccountServices>(
                                context,
                                listen: false)
                            .checkAuthReview(context: context);
                        if (data["authenticated"] == true) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .successAlert(
                                  context: context,
                                  text: "Profile authentication completed.");
                        } else if (!user!.emailVerified) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .errorAlert(
                                  context: context,
                                  error: "Email not verified.");
                        } else if (!docExist) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .successAlert(
                                  context: context,
                                  text: "Profile is in review.");
                        } else {
                          Provider.of<AccountWidget>(context, listen: false)
                              .profileAuthWidget(
                                  context: context, isDesktop: isDesktop);
                        }
                      },
                      text:
                          data["authenticated"] == true ? "completed" : "Start",
                    ),
                  ),

                  ///Profile authentication

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Profile verification:",
                    title:
                        data["verified"] == true ? "Completed" : "Incomplete",
                    trailing:
                        Provider.of<Buttons>(context, listen: false).button3(
                      context: context,
                      onTap: () {
                        if (data["verified"] == true) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .successAlert(
                                  context: context,
                                  text: "Profile verification completed.");
                        } else if (!user!.emailVerified) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .errorAlert(
                                  context: context,
                                  error: "Email not verified.");
                        } else if (data["authenticated"] == false) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .errorAlert(
                                  context: context,
                                  error:
                                      "Profile authentication not completed.");
                        } else {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .alert(
                            context: context,
                            text:
                                "Profile verification will be available for users soon.",
                            onTap: () {
                              Navigator.pop(context);
                            },
                            buttonName: "Close",
                          );
                        }
                      },
                      text: data["verified"] == true ? "completed" : "Start",
                    ),
                  ),

                  ///Profile verification

                  Provider.of<AccountWidget>(context, listen: false)
                      .accountInfo(
                    context: context,
                    leading: "Member since:",
                    title: "${joinedOn.day}/${joinedOn.month}/${joinedOn.year}",
                  ),

                  ///Member since

                  Divider(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                  const SizedBox(height: 20.0),
                ],
              ),
            ),
          );
        }

        return Provider.of<SkeletonLoading>(context, listen: false)
            .accountPageLoading(context: context);
      },
    );
  }
}
