import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/services/app_and_device_detail.dart';

import '../theme/theme_services.dart';

class ResponsiveLayout extends StatelessWidget {
  final Widget mobileBody;
  final Widget desktopBody;

  const ResponsiveLayout({
    Key? key,
    required this.mobileBody,
    required this.desktopBody,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<AppAndDeviceDetail>(
        builder: (context, appAndDeviceDetail, _) {
      return appAndDeviceDetail.updateAvailable == true
          ? Scaffold(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              body: SafeArea(
                  child: Center(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Lottie.asset(
                        'animations/update.json',
                      ),
                      const SizedBox(height: 10.0),
                      Text(
                        "Update available!",
                        style: TextStyle(
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 20.0,
                        ),
                      )
                    ],
                  ),
                ),
              )),
            )
          : LayoutBuilder(builder: (context, constraints) {
              if (constraints.maxWidth < 768) {
                return mobileBody;
              } else {
                return desktopBody;
              }
            });
    });
  }
}
