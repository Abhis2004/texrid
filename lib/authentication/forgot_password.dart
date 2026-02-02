import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/services/basic_common_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';
import 'package:texrid/text_field/text_fields.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';

class ForgotPassword with ChangeNotifier {
  final textFieldController = TextFieldEditorConstant();

  forgotPasswordBox({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/forgot_password.json',
          ),
        ),
        const SizedBox(height: 30.0),
        SizedBox(
          child: Provider.of<TextFields>(context, listen: false)
              .forgotPasswordInputField(
            context: context,
            controller: textFieldController.forgotPasswordController,
            label: "Email",
            keyboardType: TextInputType.emailAddress,
          ),
        ),
        const SizedBox(height: 20.0),
        SizedBox(
          child: Provider.of<Buttons>(context, listen: false).button2(
              context: context,
              onTap: () {
                Navigator.pop(context);
                Provider.of<BasicCommonServices>(context, listen: false)
                    .loadingTOrF(loadingBool: true);
                Provider.of<AuthServices>(context, listen: false)
                    .forgotPassword(
                  context: context,
                  email:
                      textFieldController.forgotPasswordController.text.trim(),
                );
              },
              text: "Request mail"),
        ),
      ],
    );
  }

  mailSent({required BuildContext context, required email}) {
    // Timer(const Duration(seconds: 5), () {
    //   Navigator.pop(context);
    // });
    textFieldController.forgotPasswordController.clear();
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/password_reset_mail_sent.json',
            repeat: false,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Column(
            children: [
              Text(
                textAlign: TextAlign.center,
                "Password reset email sent to $email.",
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              Text(
                textAlign: TextAlign.center,
                "Check SPAM BOX if you can't find the mail.",
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
