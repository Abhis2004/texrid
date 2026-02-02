import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../theme/theme_services.dart';

class Buttons with ChangeNotifier {
  signinButton({required BuildContext context, required onTap, required text}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
          decoration: BoxDecoration(
            border: Border.all(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
                width: 2.0),
            borderRadius: BorderRadius.circular(8.0),
            color: Colors.black,
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 20.0,
            ),
          ),
        ),
      ),
    );
  }

  button2({required BuildContext context, required onTap, required text}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
          decoration: BoxDecoration(
            border: Border.all(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
                width: 2.0),
            borderRadius: BorderRadius.circular(8.0),
            color: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontSize: 20.0,
            ),
          ),
        ),
      ),
    );
  }

  button2WithColor(
      {required BuildContext context,
      required onTap,
      required text,
      required color}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 5.0),
          decoration: BoxDecoration(
            border: Border.all(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
                width: 2.0),
            borderRadius: BorderRadius.circular(8.0),
            color: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 20.0,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  button3({required BuildContext context, required onTap, required text}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5.0, vertical: 5.0),
          decoration: BoxDecoration(
            border: Border.all(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
                width: 2.0),
            borderRadius: BorderRadius.circular(8.0),
            color: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
          ),
          child: Text(
            text,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
        ),
      ),
    );
  }

  openButton({required BuildContext context, required toChat}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: toChat,
        child: Container(
          height: 30.0,
          width: 120.0,
          decoration: BoxDecoration(
            border: Border.all(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
                width: 2.0),
            borderRadius: BorderRadius.circular(12.0),
            color: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
          ),
          child: Center(
            child: Text(
              'Open',
              style: TextStyle(
                fontSize: 16.0,
                fontWeight: FontWeight.w700,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  animationButton({
    required path,
    required name,
    required onTap,
    required BuildContext context,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Lottie.asset(
        path,
      ),
      title: Text(
        name,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
      ),
    );
  }

  animationButtonWithABout({
    required BuildContext context,
    required path,
    required name,
    required String description,
    required onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Lottie.asset(
        path,
      ),
      title: Text(
        name,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
      ),
      trailing: IconButton(
        onPressed: () {
          Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
            context: context,
            children: [
              SizedBox(
                height: 150.0,
                width: 200.0,
                child: Lottie.asset(
                  path,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  description,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .textColor,
                  ),
                ),
              ),
            ],
          );
        },
        icon: Icon(
          Icons.info_outline,
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
      ),
    );
  }

  animationIconButton({
    required path,
    required size,
    required onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CircleAvatar(
            backgroundColor: Colors.transparent,
            radius: size,
            child: Lottie.asset(
              path,
            ),
          ),
        ),
      ),
    );
  }
}
