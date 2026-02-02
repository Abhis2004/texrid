import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:modal_progress_hud_alt/modal_progress_hud_alt.dart';
import 'package:provider/provider.dart';
import 'package:texrid/services/responsive_layout.dart';
import '../theme/theme_services.dart';
import '../routes/route_constants.dart';
import 'auth_services.dart';
import '../services/basic_common_services.dart';
import '../text_field/text_field_editor_constants.dart';
import '../widgets/basic_common_widgets.dart';
import '../widgets/buttons.dart';
import '../text_field/text_fields.dart';
import 'auth_widgets.dart';

class Signup extends StatefulWidget {
  const Signup({Key? key}) : super(key: key);

  @override
  _SignupState createState() => _SignupState();
}

class _SignupState extends State<Signup> {
  final textFieldController = TextFieldEditorConstant();
  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return ResponsiveLayout(
      mobileBody: mobileBody(
        height: height,
        width: width,
      ),
      desktopBody: desktopBody(
        height: height,
        width: width,
      ),
    );
  }

  mobileBody({required height, required width}) {
    return Consumer4<AuthServices, AuthWidgets, BasicCommonServices,
            BasicCommonWidgets>(
        builder: (context, authSerices, authWidgets, basicCommonServices,
            basicCommonWidgets, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        body: SafeArea(
          child: ModalProgressHUD(
            inAsyncCall: basicCommonServices.loading,
            progressIndicator: basicCommonWidgets.loadinganimation(context),
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                    image: AssetImage('assets/poster_image_blur.png'),
                    fit: BoxFit.fill),
              ),
              height: height,
              width: width,
              child: Center(
                child: SingleChildScrollView(
                  child: Container(
                    child: authWidgets.loginAndSignupTextFieldCover(
                      context: context,
                      width: width * 0.9,
                      columnChildren: [
                        Container(
                          child: authWidgets.texridLogo(
                              context: context, size: 35.0),
                        ),
                        const SizedBox(height: 20.0),
                        Container(
                          child: Provider.of<TextFields>(context, listen: false)
                              .inputFieldWithColor(
                            context: context,
                            controller: textFieldController.nameController,
                            label: "Name",
                            keyboardType: TextInputType.name,
                            obscureText: false,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Container(
                          child: Provider.of<TextFields>(context, listen: false)
                              .usernameInputFieldWithColor(
                            context: context,
                            controller: textFieldController.usernameController,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Container(
                          child: Provider.of<TextFields>(context, listen: false)
                              .pickDOB(
                            onTap: () async {
                              DateTime? newDate = await showDatePicker(
                                context: context,
                                initialDate: authSerices.getDate,
                                firstDate: DateTime(1900),
                                lastDate: DateTime(
                                  authSerices.getCurrentDate.year,
                                  authSerices.getCurrentDate.month,
                                  authSerices.getCurrentDate.day,
                                ),
                              );

                              if (newDate == null) return;
                              setState(() => authSerices.date = newDate);
                            },
                            date: authSerices.getDate,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Container(
                          child: Provider.of<TextFields>(context, listen: false)
                              .inputFieldWithColor(
                            context: context,
                            controller: textFieldController.emailController,
                            label: "Email",
                            keyboardType: TextInputType.emailAddress,
                            obscureText: false,
                          ),
                        ),
                        const SizedBox(height: 10.0),
                        Container(
                          child: Provider.of<TextFields>(context, listen: false)
                              .inputFieldWithColor(
                            context: context,
                            controller: textFieldController.passwordController,
                            label: "Password",
                            keyboardType: TextInputType.visiblePassword,
                            obscureText:
                                basicCommonServices.passwordObscureText,
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            TextButton(
                              onPressed: () {
                                basicCommonServices.showHidePassword();
                              },
                              child: Text(
                                basicCommonServices.getPasswordObscureText ==
                                        true
                                    ? "Show password"
                                    : "Hide password",
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20.0),
                        Container(
                          child: Provider.of<Buttons>(context, listen: false)
                              .signinButton(
                                  context: context,
                                  onTap: () {
                                    authSerices.signup(
                                        context: context,
                                        textFieldController:
                                            textFieldController);
                                  },
                                  text: "Sign up"),
                        ),
                        const SizedBox(height: 20.0),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                            children: [
                              const TextSpan(
                                text: "Have an account? ",
                              ),
                              TextSpan(
                                text: "Log in",
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .indicatorColor,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context.pushReplacementNamed(
                                        RouteConstants.login);
                                  },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20.0),
                        const Text(
                          "By signing up you agree to our",
                          style: TextStyle(
                            color: Colors.white,
                          ),
                        ),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                            children: [
                              TextSpan(
                                text: "Terms of Use",
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .indicatorColor,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context
                                        .pushNamed(RouteConstants.termsOfUse);
                                  },
                              ),
                              const TextSpan(
                                text: " & ",
                              ),
                              TextSpan(
                                text: "Privacy Policy",
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .indicatorColor,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context.pushNamed(
                                        RouteConstants.privacyPolicy);
                                  },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  desktopBody({required height, required width}) {
    return Consumer4<AuthServices, AuthWidgets, BasicCommonServices,
            BasicCommonWidgets>(
        builder: (context, authSerices, authWidgets, basicCommonServices,
            basicCommonWidgets, _) {
      return Scaffold(
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        body: SafeArea(
          child: ModalProgressHUD(
            inAsyncCall: basicCommonServices.loading,
            progressIndicator: basicCommonWidgets.loadinganimation(context),
            child: Container(
              decoration: const BoxDecoration(
                image: DecorationImage(
                    image: AssetImage('assets/blur_poster_background.png'),
                    fit: BoxFit.fill),
              ),
              height: height,
              width: width,
              child: Center(
                child: SingleChildScrollView(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Container(
                        child: basicCommonWidgets.poster(context),
                      ),
                      Container(
                        child: authWidgets.loginAndSignupTextFieldCover(
                          context: context,
                          width: 500.0,
                          columnChildren: [
                            Container(
                              child: authWidgets.texridLogo(
                                  context: context, size: 35.0),
                            ),
                            const SizedBox(height: 20.0),
                            Container(
                              child: Provider.of<TextFields>(context,
                                      listen: false)
                                  .inputFieldWithColor(
                                context: context,
                                controller: textFieldController.nameController,
                                label: "Name",
                                keyboardType: TextInputType.name,
                                obscureText: false,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Container(
                              child: Provider.of<TextFields>(context,
                                      listen: false)
                                  .usernameInputFieldWithColor(
                                context: context,
                                controller:
                                    textFieldController.usernameController,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Container(
                              child: Provider.of<TextFields>(context,
                                      listen: false)
                                  .pickDOB(
                                onTap: () async {
                                  DateTime? newDate = await showDatePicker(
                                    context: context,
                                    initialDate: authSerices.getDate,
                                    firstDate: DateTime(1900),
                                    lastDate: DateTime(
                                      authSerices.getCurrentDate.year,
                                      authSerices.getCurrentDate.month,
                                      authSerices.getCurrentDate.day,
                                    ),
                                  );

                                  if (newDate == null) return;
                                  setState(() => authSerices.date = newDate);
                                },
                                date: authSerices.getDate,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Container(
                              child: Provider.of<TextFields>(context,
                                      listen: false)
                                  .inputFieldWithColor(
                                context: context,
                                controller: textFieldController.emailController,
                                label: "Email",
                                keyboardType: TextInputType.emailAddress,
                                obscureText: false,
                              ),
                            ),
                            const SizedBox(height: 10.0),
                            Container(
                              child: Provider.of<TextFields>(context,
                                      listen: false)
                                  .inputFieldWithColor(
                                context: context,
                                controller:
                                    textFieldController.passwordController,
                                label: "Password",
                                keyboardType: TextInputType.visiblePassword,
                                obscureText:
                                    basicCommonServices.passwordObscureText,
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                TextButton(
                                  onPressed: () {
                                    basicCommonServices.showHidePassword();
                                  },
                                  child: Text(
                                    basicCommonServices
                                                .getPasswordObscureText ==
                                            true
                                        ? "Show password"
                                        : "Hide password",
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20.0),
                            Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .signinButton(
                                          context: context,
                                          onTap: () {
                                            authSerices.signup(
                                                context: context,
                                                textFieldController:
                                                    textFieldController);
                                          },
                                          text: "Sign up"),
                            ),
                            const SizedBox(height: 20.0),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Have an account? ",
                                  ),
                                  TextSpan(
                                    text: "Log in",
                                    style: TextStyle(
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .indicatorColor,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        context.pushReplacementNamed(
                                            RouteConstants.login);
                                      },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20.0),
                            const Text(
                              "By signing up you agree to our",
                              style: TextStyle(
                                color: Colors.white,
                              ),
                            ),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                                children: [
                                  TextSpan(
                                    text: "Terms of Use",
                                    style: TextStyle(
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .indicatorColor,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        context.pushNamed(
                                            RouteConstants.termsOfUse);
                                      },
                                  ),
                                  const TextSpan(
                                    text: " & ",
                                  ),
                                  TextSpan(
                                    text: "Privacy Policy",
                                    style: TextStyle(
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .indicatorColor,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        context.pushNamed(
                                            RouteConstants.privacyPolicy);
                                      },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
