import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeServices with ChangeNotifier {
  Color _backgroundColor = Colors.black;
  Color get backgroundColor => _backgroundColor;
  Color _appBarColor = Colors.black;
  Color get appBarColor => _appBarColor;
  Color _indicatorColor = Colors.blue;
  Color get indicatorColor => _indicatorColor;
  Color _textColor = Colors.white;
  Color get textColor => _textColor;
  Color? _themeColor;
  Color? get themeColor => _themeColor;

  setColor({required name}) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString("themeColor", name);
    checkColors();
  }

  checkColors() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (prefs.getString("themeColor") == null) {
      _backgroundColor = Colors.black;
      _appBarColor = Colors.black;
      _indicatorColor = Colors.blue;
      _textColor = Colors.white;
      prefs.setString("themeColor", "black");
    }

    ///null
    else if (prefs.getString("themeColor") == "black") {
      _backgroundColor = Colors.black;
      _appBarColor = Colors.black;
      _indicatorColor = Colors.blue;
      _textColor = Colors.white;
      prefs.setString("themeColor", "black");
    }

    ///black
    else if (prefs.getString("themeColor") == "white") {
      _backgroundColor = Colors.white;
      _appBarColor = Colors.white;
      _indicatorColor = Colors.blue;
      _textColor = Colors.black;
      prefs.setString("themeColor", "white");
    }

    ///white
    else if (prefs.getString("themeColor") == "orange") {
      _backgroundColor = Colors.orange[100]!;
      _appBarColor = Colors.orange;
      _indicatorColor = Colors.orange;
      _textColor = Colors.black;
      prefs.setString("themeColor", "orange");
    }

    ///orange

    else if (prefs.getString("themeColor") == "orangeDark") {
      _backgroundColor = Colors.black;
      _appBarColor = Colors.orange;
      _indicatorColor = Colors.orange;
      _textColor = Colors.white;
      prefs.setString("themeColor", "orangeDark");
    }

    ///dark orange
    else if (prefs.getString("themeColor") == "green") {
      _backgroundColor = Colors.green[100]!;
      _appBarColor = Colors.green;
      _indicatorColor = Colors.green;
      _textColor = Colors.black;
      prefs.setString("themeColor", "green");
    }

    ///green

    else if (prefs.getString("themeColor") == "greenDark") {
      _backgroundColor = Colors.black;
      _appBarColor = Colors.green;
      _indicatorColor = Colors.green;
      _textColor = Colors.white;
      prefs.setString("themeColor", "greenDark");
    }

    ///dark green

    else if (prefs.getString("themeColor") == "lime") {
      _backgroundColor = Colors.green[100]!;
      _appBarColor = Color(0xff32CD32);
      _indicatorColor = Color(0xff32CD32);
      _textColor = Colors.black;
      prefs.setString("themeColor", "lime");
    }

    ///lime

    else if (prefs.getString("themeColor") == "limeDark") {
      _backgroundColor = Colors.black;
      _appBarColor = Color(0xff32CD32);
      _indicatorColor = Color(0xff32CD32);
      _textColor = Colors.white;
      prefs.setString("themeColor", "limeDark");
    }

    ///dark lime
    
    else if (prefs.getString("themeColor") == "blue") {
      _backgroundColor = Colors.blue[100]!;
      _appBarColor = Colors.blue;
      _indicatorColor = Colors.blue;
      _textColor = Colors.black;
      prefs.setString("themeColor", "blue");
    }

    ///blue

    else if (prefs.getString("themeColor") == "blueDark") {
      _backgroundColor = Colors.black;
      _appBarColor = Colors.blue;
      _indicatorColor = Colors.blue;
      _textColor = Colors.white;
      prefs.setString("themeColor", "blueDark");
    }

    ///dark blue

    notifyListeners();
  }
}
