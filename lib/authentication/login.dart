import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:modal_progress_hud_alt/modal_progress_hud_alt.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/text_field/text_field_editor_constants.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';
import 'package:texrid/authentication/forgot_password.dart';
import 'package:texrid/text_field/text_fields.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import 'auth_widgets.dart';
import '../theme/theme_services.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  _LoginState createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final textFieldController = TextFieldEditorConstant();

  @override
  Widget build(BuildContext context) {
    double height = MediaQuery.of(context).size.height;
    double width = MediaQuery.of(context).size.width;
    return ResponsiveLayout(
      mobileBody: mobileBody(height: height, width: width),
      desktopBody: desktopBody(height: height, width: width),
    );
  }

  mobileBody({required height, required width}) {
    // final textFields = Provider.of<TextFields>(context, listen: false);
    //final buttons = Provider.of<Buttons>(context, listen: false);
    return Consumer4<AuthServices, BasicCommonWidgets, BasicCommonServices,
            AuthWidgets>(
        builder: (context, authSerices, basicCommonWidgets, basicCommonServices,
            authWidgets, _) {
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            Flexible(
                              child: TextButton(
                                onPressed: () {
                                  Provider.of<ForgotPassword>(context,
                                          listen: false)
                                      .forgotPasswordBox(context: context);
                                },
                                child: const Text(
                                  "Forgot Password",
                                  style: TextStyle(
                                    color: Colors.white,
                                  ),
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
                                    Provider.of<AuthServices>(context,
                                            listen: false)
                                        .login(
                                            context: context,
                                            textFieldController:
                                                textFieldController);
                                  },
                                  text: "Log in"),
                        ),
                        const SizedBox(height: 20.0),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.white,
                            ),
                            children: [
                              const TextSpan(
                                text: "Don't have an account? ",
                              ),
                              TextSpan(
                                text: "Sign up",
                                style: TextStyle(
                                  color: Provider.of<ThemeServices>(context,
                                          listen: false)
                                      .indicatorColor,
                                ),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () {
                                    context.pushReplacementNamed(
                                        RouteConstants.signup);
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
    return Consumer4<AuthServices, BasicCommonWidgets, BasicCommonServices,
            AuthWidgets>(
        builder: (context, authSerices, basicCommonWidgets, basicCommonServices,
            authWidgets, _) {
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                Flexible(
                                  child: TextButton(
                                    onPressed: () {
                                      Provider.of<ForgotPassword>(context,
                                              listen: false)
                                          .forgotPasswordBox(context: context);
                                    },
                                    child: const Text(
                                      "Forgot Password",
                                      style: TextStyle(
                                        color: Colors.white,
                                      ),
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
                                            Provider.of<AuthServices>(context,
                                                    listen: false)
                                                .login(
                                                    context: context,
                                                    textFieldController:
                                                        textFieldController);
                                          },
                                          text: "Log in"),
                            ),
                            const SizedBox(height: 20.0),
                            RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                                children: [
                                  const TextSpan(
                                    text: "Don't have an account? ",
                                  ),
                                  TextSpan(
                                    text: "Sign up",
                                    style: TextStyle(
                                      color: Provider.of<ThemeServices>(context,
                                              listen: false)
                                          .indicatorColor,
                                    ),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () {
                                        context.pushReplacementNamed(
                                            RouteConstants.signup);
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
