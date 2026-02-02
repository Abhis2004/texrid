import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:uuid/uuid.dart';

class AppAndDeviceDetail with ChangeNotifier {
  int version = 0;
  int get getVersion => version;

  int dVersion = 95;
  int get getDVersion => dVersion;

  dynamic displayVersion = "v1.9.5";
  dynamic get getDisplayVersion => displayVersion;

  bool? updateAvailable;
  bool? get getUpdateAvailable => updateAvailable;

  String? did;
  String? get getDid => did;

  var uuid = const Uuid();

  String brand = "";
  String get getBrand => brand;

  String model = "";
  String get getModel => model;

  bool isDeviceExists = false;
  bool get getIsDeviceExists => isDeviceExists;

  Future gVer(context) async {
    await FirebaseFirestore.instance
        .collection('version')
        .doc('v1')
        .get()
        .then((doc) {
      version = doc.data()!['version'];
      print('=======> $version <=======');
      // if (version > dVersion) {
      //   print("UPDATE AVAILABLE");
      //   return updateAvailable = true;
      //   // context.pushReplacementNamed(RouteConstants.updatePage);
      // } else {
      //   return updateAvailable = false;
      // }

      // else {
      //   updateAvailable = false;
      // }
    }).whenComplete(() {
      if (version > dVersion) {
        print("UPDATE AVAILABLE");
        return updateAvailable = true;
        // context.pushReplacementNamed(RouteConstants.updatePage);
      } else {
        return updateAvailable = false;
      }
    });
  }

  Future getDeviceValidationData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    did = prefs.getString('deviceId');
  }

  Future ifDidNull(webBrowserInfo, deviceInfo, localBName) async {
    brand = webBrowserInfo.vendor.toString();
    localBName = webBrowserInfo.browserName.toString().split(".");
    model = localBName[1];
    notifyListeners();
  }

  Future getDeviceInfo() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String id = uuid.v1();
    List<String> localBName = [];
    if (kIsWeb) {
      WebBrowserInfo webBrowserInfo = await deviceInfo.webBrowserInfo;
      if (did == null) {
        await prefs.setString('deviceId', id);
        did = id;
        await ifDidNull(webBrowserInfo, deviceInfo, localBName);
        print(brand);
        print(model);
        print(did);
      } else {
        brand = webBrowserInfo.vendor.toString();
        localBName = webBrowserInfo.browserName.toString().split(".");
        model = localBName[1];
        print(brand);
        print(model);
        print(did);
      }
    } else {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      brand = androidInfo.brand;
      model = androidInfo.model;
      did = "${androidInfo.id}${androidInfo.model}";
      print(brand);
      print(model);
      print(did);
    }
  }
}
