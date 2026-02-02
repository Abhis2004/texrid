import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/services/app_and_device_detail.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/theme_services.dart';
import '../widgets/buttons.dart';

class AuthWidgets with ChangeNotifier {
  loginAndSignupTextFieldCover(
      {required BuildContext context,
      required width,
      required columnChildren}) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(18.0),
      decoration: BoxDecoration(
        border: Border.all(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          width: 2.0,
        ),
        color: Colors.black,
        borderRadius: BorderRadius.circular(12.0),
      ),
      child: Column(
        children: columnChildren,
      ),
    );
  }

  texridLogo({required size, required BuildContext context}) {
    return Text(
      'teXrid',
      style: GoogleFonts.merriweather(
        color: Colors.white,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w700,
        fontSize: size,
      ),
    );
  }

  gotLoggedOut(context) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/got_logged_out.json',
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
                "You have been logged out.",
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              Text(
                textAlign: TextAlign.center,
                "Login again and check login activities in settings.",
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

  deviceWidget({
    required BuildContext context,
    required model,
    required brand,
    required id,
  }) {
    return ListTile(
      title: Text(
        model,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
          fontSize: 20.0,
        ),
      ),
      subtitle: Text(
        brand,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
      ),
      trailing:
          id == Provider.of<AppAndDeviceDetail>(context, listen: false).getDid
              ? const Text(
                  "● Current device",
                  style: TextStyle(
                    color: Colors.green,
                  ),
                )
              : IconButton(
                  onPressed: () {
                    Provider.of<AuthServices>(context, listen: false)
                        .removeDevices(id: id);
                  },
                  icon: Icon(
                    Icons.cancel,
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  )),
    );
  }

  loggedIn(context) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            "Welcome back!",
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
              fontSize: 25.0,
            ),
          ),
        ),
        // const SizedBox(height: 20.0),
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/sign_in.json',
            repeat: false,
          ),
        ),
        // const SizedBox(height: 20.0),
        Container(
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Column(
            children: [
              Text(
                textAlign: TextAlign.center,
                "Login successful",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  tryTheme({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            "Try different theme!",
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
              fontSize: 25.0,
            ),
          ),
        ),
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/theme.json',
            repeat: false,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Column(
            children: [
              Text(
                "Change theme to your favourite in settings",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0,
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

  signedUp({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            "Welcome To teXrid Family!",
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
              fontSize: 25.0,
            ),
          ),
        ),
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/registration_completed.json',
            repeat: false,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Column(
            children: [
              Text(
                "Your account has been successfully registered",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16.0,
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

  logoutConfirmationWidget({required BuildContext context}) {
    return Container(
      child: Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
        context: context,
        children: [
          Text(
            "Log out of teXrid?",
            textAlign: TextAlign.center,
            style: GoogleFonts.merriweather(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontStyle: FontStyle.italic,
              fontWeight: FontWeight.w700,
              fontSize: 25.0,
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/log_out.json',
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child:
                Provider.of<Buttons>(context, listen: false).button2WithColor(
              context: context,
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
                Provider.of<AuthServices>(context, listen: false)
                    .logOut(context: context, defaultLogout: true);
              },
              text: "Log out",
              color: Colors.red,
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child: Provider.of<Buttons>(context, listen: false).button2(
              context: context,
              onTap: () {
                Navigator.pop(context);
              },
              text: "Cancel",
            ),
          ),
        ],
      ),
    );
  }
}
