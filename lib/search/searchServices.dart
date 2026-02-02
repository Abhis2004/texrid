import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/authentication/auth_services.dart';

class SearchServices with ChangeNotifier {
  QuerySnapshot? snapshotData;
  QuerySnapshot? get getSnapshotData => snapshotData;

  Future queryData({required username}) async {
    if (username != "") {
      return FirebaseFirestore.instance
          .collection('users')
          .where('username',
              isGreaterThanOrEqualTo: username.toString().toLowerCase().trim())
          .get()
          .then((value) {
        snapshotData = value;
        notifyListeners();
      });
    }
  }

  saveSearchHistory({required BuildContext context, required uid}) {
    if (Provider.of<AuthServices>(context, listen: false).getFinalUid != null) {
      FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .collection("search_history")
          .doc(uid)
          .set({
        "uid": uid,
        "time": DateTime.now(),
      });
    }
  }

  clear({required field}) {
    snapshotData = null;
    field.clear();
    notifyListeners();
  }
}
