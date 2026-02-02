import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/theme/theme_services.dart';
import 'package:texrid/theme/theme_widget.dart';

class CustomTheme extends StatefulWidget {
  const CustomTheme({Key? key}) : super(key: key);

  @override
  _CustomThemeState createState() => _CustomThemeState();
}

class _CustomThemeState extends State<CustomTheme> {
  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
        mobileBody: mobileBody(), desktopBody: desktopBody());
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
        title: Text(
          'Theme',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: body(),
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
          'Theme',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: SizedBox(
          width: MediaQuery.of(context).size.width * 0.5,
          child: body(),
        ),
      ),
    );
  }

  body() {
    final themeWidget = Provider.of<ThemeWidget>(context);
    final themeServices = Provider.of<ThemeServices>(context);
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: GridView.count(
        crossAxisCount: 3,
        children: [
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.black,
            secondColor: Colors.black,
            onTap: () {
              themeServices.setColor(name: "black");
            },
          ),

          ///Black
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.white,
            secondColor: Colors.white,
            onTap: () {
              themeServices.setColor(name: "white");
            },
          ),

          ///light
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.orange,
            secondColor: Colors.orange[100],
            onTap: () {
              themeServices.setColor(name: "orange");
            },
          ),

          ///Orange light
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.orange,
            secondColor: Colors.black,
            onTap: () {
              themeServices.setColor(name: "orangeDark");
            },
          ),

          ///Orange dark
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.green,
            secondColor: Colors.green[100],
            onTap: () {
              themeServices.setColor(name: "green");
            },
          ),

          ///Green light
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.green,
            secondColor: Colors.black,
            onTap: () {
              themeServices.setColor(name: "greenDark");
            },
          ),

          ///Green dark
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Color(0xff32CD32),
            secondColor: Colors.green[100],
            onTap: () {
              themeServices.setColor(name: "lime");
            },
          ),

          ///Lime light
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Color(0xff32CD32),
            secondColor: Colors.black,
            onTap: () {
              themeServices.setColor(name: "limeDark");
            },
          ),

          ///Lime dark
          
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.blue,
            secondColor: Colors.blue[100],
            onTap: () {
              themeServices.setColor(name: "blue");
            },
          ),

          ///Lime blue
          themeWidget.themeColorsWidget(
            context: context,
            firstColor: Colors.blue,
            secondColor: Colors.black,
            onTap: () {
              themeServices.setColor(name: "blueDark");
            },
          ),

          ///blue dark
        ],
      ),
    );
  }
}
