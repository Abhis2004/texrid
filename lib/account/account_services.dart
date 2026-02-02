import 'dart:typed_data';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';

import '../authentication/auth_services.dart';
import '../text_field/text_field_editor_constants.dart';

class AccountServices with ChangeNotifier {
  final textFieldController = TextFieldEditorConstant();

  Uint8List? frontDocFileBytes;
  String? frontDocMediaPath;
  String? get getFrontDocMediaPath => frontDocMediaPath;
  String? docFrontextension;
  UploadTask? uploadDocFrontTask;
  String? uploadDocFrontUrl;
  String? get getUploadDocFrontUrl => uploadDocFrontUrl;
  bool docFrontUploading = false;
  bool get getDocFrontUploading => docFrontUploading;
  double frontDocUploadProgress = 0.0;
  double get getFrontDocUploadProgress => frontDocUploadProgress;
  File? frontDocFile;
  File? get getFrontDocFile => frontDocFile;

  Uint8List? backDocFileBytes;
  String? backDocMediaPath;
  String? get getBackDocMediaPath => backDocMediaPath;
  String? docBackextension;
  UploadTask? uploadDocBackTask;
  String? uploadDocBackUrl;
  String? get getUploadDocBackUrl => uploadDocBackUrl;
  bool docBackUploading = false;
  bool get getDocBackUploading => docBackUploading;
  double backDocUploadProgress = 0.0;
  double get getBackDocUploadProgress => backDocUploadProgress;
  File? backDocFile;
  File? get getBackDocFile => backDocFile;

  bool profileAuthDocExist = false;
  bool get getProfileAuthDocExist => profileAuthDocExist;

  Future<bool> checkAuthReview({required BuildContext context}) async {
    final result = await FirebaseFirestore.instance
        .collection('auth_review')
        .where('uid',
            isEqualTo: Provider.of<AuthServices>(context, listen: false)
                .getFinalUid
                .toString()
                .trim())
        .get();
    return result.docs.isEmpty;
  }

  Future pickFrontDocImageFileWeb(context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      docFrontextension = p.extension(result.files.first.name).toLowerCase();
      if (['.jpg', '.jpeg', '.png'].contains(docFrontextension)) {
        frontDocFileBytes = result.files.first.bytes;
        frontDocMediaPath = result.files.first.name;
      } else {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
        );
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    notifyListeners();
  }

  Future uploadDocFrontWeb(context) async {
    try {
      docFrontUploading = true;
      final newMetadata = SettableMetadata(
        contentType: docFrontextension,
      );
      Reference docFrontReference = FirebaseStorage.instance.ref().child(
          'profileAuthenticationMedia/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/doc_front$docFrontextension');
      uploadDocFrontTask =
          docFrontReference.putData(frontDocFileBytes!, newMetadata);

      uploadDocFrontTask!.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        frontDocUploadProgress = progress;
        notifyListeners();
      });

      await uploadDocFrontTask!.whenComplete(() {
        print('front media uploaded');
      });
      docFrontReference.getDownloadURL().then((docFrontUrl) {
        uploadDocFrontUrl = docFrontUrl;
        print('front media url => $uploadDocFrontUrl');
      }).whenComplete(() {
        if (uploadDocFrontUrl == null) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Something went wrong.",
          );
        }
      });
    } catch (e) {
      print(e);
    }
    notifyListeners();
  }

  Future pickFrontDocImageFile(context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      docFrontextension = p.extension(result.files.first.name).toLowerCase();
      if (['.jpg', '.jpeg', '.png'].contains(docFrontextension)) {
        frontDocFile = File(result.files.single.path!);
        frontDocMediaPath = frontDocFile!.path;
      } else {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
        );
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    notifyListeners();
  }

  Future uploadDocFront(context) async {
    try {
      docFrontUploading = true;
      final newMetadata = SettableMetadata(
        contentType: docFrontextension,
      );
      Reference docFrontReference = FirebaseStorage.instance.ref().child(
          'profileAuthenticationMedia/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/doc_front$docFrontextension');
      uploadDocFrontTask =
          docFrontReference.putFile(frontDocFile!, newMetadata);

      uploadDocFrontTask!.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        frontDocUploadProgress = progress;
        notifyListeners();
      });

      await uploadDocFrontTask!.whenComplete(() {
        print('front media uploaded');
      });
      docFrontReference.getDownloadURL().then((docFrontUrl) {
        uploadDocFrontUrl = docFrontUrl;
        print('front media url => $uploadDocFrontUrl');
      }).whenComplete(() {
        if (uploadDocFrontUrl == null) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Something went wrong.",
          );
        }
      });
    } catch (e) {
      print(e);
    }
    notifyListeners();
  }

//-------------------------------------------------------------------------------------//

  Future pickBackDocImageFileWeb(context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      docBackextension = p.extension(result.files.first.name).toLowerCase();
      if (['.jpg', '.jpeg', '.png'].contains(docBackextension)) {
        backDocFileBytes = result.files.first.bytes;
        backDocMediaPath = result.files.first.name;
      } else {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
        );
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    notifyListeners();
  }

  Future uploadDocBackWeb(context) async {
    try {
      docBackUploading = true;
      final newMetadata = SettableMetadata(
        contentType: docBackextension,
      );
      Reference docBackReference = FirebaseStorage.instance.ref().child(
          'profileAuthenticationMedia/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/doc_back$docBackextension');
      uploadDocBackTask =
          docBackReference.putData(backDocFileBytes!, newMetadata);

      uploadDocBackTask!.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        backDocUploadProgress = progress;
        notifyListeners();
      });

      await uploadDocBackTask!.whenComplete(() {
        print('back media uploaded');
      });
      docBackReference.getDownloadURL().then((docBackUrl) {
        uploadDocBackUrl = docBackUrl;

        print('media url => $uploadDocBackUrl');
      }).whenComplete(() {
        if (uploadDocBackUrl == null) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Something went wrong.",
          );
        }
      });
    } catch (e) {
      print(e);
    }
    notifyListeners();
  }

  Future pickBackDocImageFile(context) async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      docBackextension = p.extension(result.files.first.name).toLowerCase();
      if (['.jpg', '.jpeg', '.png'].contains(docBackextension)) {
        backDocFile = File(result.files.single.path!);
        backDocMediaPath = backDocFile!.path;
      } else {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
        );
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    notifyListeners();
  }

  Future uploadDocBack(context) async {
    try {
      docBackUploading = true;
      final newMetadata = SettableMetadata(
        contentType: docBackextension,
      );
      Reference docBackReference = FirebaseStorage.instance.ref().child(
          'profileAuthenticationMedia/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/doc_back$docBackextension');
      uploadDocBackTask = docBackReference.putFile(backDocFile!, newMetadata);

      uploadDocBackTask!.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        backDocUploadProgress = progress;
        notifyListeners();
      });

      await uploadDocBackTask!.whenComplete(() {
        print('back media uploaded');
      });
      docBackReference.getDownloadURL().then((docBackUrl) {
        uploadDocBackUrl = docBackUrl;
        print('back media url => $uploadDocBackUrl');
      }).whenComplete(() {
        if (uploadDocBackUrl == null) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Something went wrong.",
          );
        }
      });
    } catch (e) {
      print(e);
    }
    notifyListeners();
  }

  Future submitProfileAuthRequest(
      {required BuildContext context, required fullName}) async {
    final docExist = await checkAuthReview(context: context);
    if (!docExist) {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: "Profile already in review.");
    } else if (fullName == "" ||
        uploadDocFrontUrl == null ||
        uploadDocBackUrl == null) {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .errorAlert(context: context, error: "Fill all the data.");
    } else {
      profileAuthDocExist = true;
      FirebaseFirestore.instance
          .collection("auth_review")
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .set({
        "uid": Provider.of<AuthServices>(context, listen: false).getFinalUid,
        "front_doc": uploadDocFrontUrl,
        "back_doc": uploadDocBackUrl,
        "full_name": fullName,
        "time": DateTime.now(),
      });
    }
    notifyListeners();
  }
}
