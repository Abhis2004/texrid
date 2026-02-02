// ignore_for_file: use_build_context_synchronously, unnecessary_null_comparison

import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';

import '../authentication/auth_services.dart';
import '../widgets/basic_common_widgets.dart';

class EditProfileServices with ChangeNotifier {
  bool filePicked = false;
  bool get getFilePicked => filePicked;

  bool fileUploading = false;
  bool get getFileUploading => fileUploading;

  String? fileDownloadUrl;
  String? get getFileDownloadUrl => fileDownloadUrl;

  double uploadProgress = 0.0;
  double get getUploadProgress => uploadProgress;

  String? fileExtension;

  Uint8List? fileBytes;
  Uint8List? get getfileBytes => fileBytes;

  String? filePath;
  String? get getFilePath => filePath;

  File? mediaFiles;
  File? get getMediaFiles => mediaFiles;

  String profilePic = "";
  String get getProfilePic => profilePic;

  QuerySnapshot? snapshotData;
  QuerySnapshot? get getSnapshotData => snapshotData;

  Future queryProfileData({required BuildContext context}) async {
    FirebaseFirestore.instance
        .collection('users')
        .where("profileIs",
            isEqualTo:
                Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .limit(1)
        .get()
        .then((value) {
      snapshotData = value;
      notifyListeners();
    });
  }

  Future pickImageFile(context) async {
    clear();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      for (final file in result.files) {
        final imageMediaextension = p.extension(file.name).toLowerCase();

        if (!['.jpg', '.jpeg', '.png'].contains(imageMediaextension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
          );
        } else {
          fileExtension = imageMediaextension;

          mediaFiles = File(file.path!);

          filePath = file.name;
        }
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    if (mediaFiles != null) {
      filePicked = true;
    } else {
      clear();
    }
    notifyListeners();
  }

  Future uploadMediaFilesToStorage({required BuildContext context}) async {
    final newMetadata = SettableMetadata(
      contentType: "image/png",
    );
    fileUploading = true;
    notifyListeners();

    Reference storageReference = FirebaseStorage.instance.ref().child(
        'profilePics/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}');

    UploadTask uploadTask = storageReference.putFile(mediaFiles!, newMetadata);

    uploadTask.snapshotEvents.listen((snapshot) {
      final progress = snapshot.bytesTransferred / snapshot.totalBytes;

      uploadProgress = progress;
      notifyListeners();
    });

    await uploadTask.whenComplete(() async {
      String downloadUrl = await storageReference.getDownloadURL();

      if (downloadUrl != null || downloadUrl == "") {
        setProfilePic(context: context, url: downloadUrl);
      } else {
        Provider.of<BasicCommonWidgets>(context, listen: false)
            .errorAlert(context: context, error: "Something went wrong");
        clear();
      }

      fileDownloadUrl = downloadUrl;
      notifyListeners();
    });
  }

  Future pickImageFileWeb(context) async {
    clear();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      for (final file in result.files) {
        final imageMediaextension = p.extension(file.name).toLowerCase();

        if (!['.jpg', '.jpeg', '.png'].contains(imageMediaextension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
          );
        } else {
          fileExtension = imageMediaextension;

          fileBytes = file.bytes!;

          filePath = file.name;
        }
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    if (fileBytes != null) {
      filePicked = true;
    } else {
      clear();
    }
    notifyListeners();
  }

  Future uploadMediaFilesToStorageWeb({required BuildContext context}) async {
    final newMetadata = SettableMetadata(
      contentType: "image/png",
    );
    fileUploading = true;
    notifyListeners();

    Reference storageReference = FirebaseStorage.instance.ref().child(
        'profilePics/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}.png');

    UploadTask uploadTask = storageReference.putData(fileBytes!, newMetadata);

    uploadTask.snapshotEvents.listen((snapshot) {
      final progress = snapshot.bytesTransferred / snapshot.totalBytes;

      uploadProgress = progress;
      notifyListeners();
    });

    await uploadTask.whenComplete(() async {
      String downloadUrl = await storageReference.getDownloadURL();

      if (downloadUrl != null || downloadUrl == "") {
        setProfilePic(context: context, url: downloadUrl);
      } else {
        Provider.of<BasicCommonWidgets>(context, listen: false)
            .errorAlert(context: context, error: "Something went wrong");
        clear();
      }

      fileDownloadUrl = downloadUrl;

      notifyListeners();
    });
  }

  Future setProfilePic({required BuildContext context, required url}) async {
    Provider.of<AuthServices>(context, listen: false).profilePic = url;
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .update({
      'profilePic': url,
    }).whenComplete(() {
      clear();
    });
  }

  // Future pickImageFileWeb(context) async {
  //   clear();
  //   FilePickerResult? result = await FilePicker.platform.pickFiles(
  //     allowMultiple: true,
  //     type: FileType.custom,
  //     allowedExtensions: ['jpg', 'jpeg', 'png', 'gif'],
  //   );

  //   if (result != null) {
  //     for (final file in result.files) {
  //       final imageMediaextension = p.extension(file.name).toLowerCase();

  //       if (!['.jpg', '.jpeg', '.png', '.gif'].contains(imageMediaextension)) {
  //         Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //           context: context,
  //           error: "Only '.jpg', '.jpeg', '.png', file types are allowed.",
  //         );
  //       } else {
  //         fileExtension = imageMediaextension;

  //         fileBytes = file.bytes!;

  //         filePath = file.name;
  //       }
  //     }
  //   } else {
  //     Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //       context: context,
  //       error: "No file was selected.",
  //     );
  //   }
  //   if (fileBytes != null) {
  //     filePicked = true;
  //   } else {
  //     clear();
  //   }
  //   notifyListeners();
  // }

  // Future uploadMediaFilesToStorageWeb({required BuildContext context}) async {
  //   final newMetadata = SettableMetadata(
  //     contentType: "GIF/gif",
  //   );
  //   fileUploading = true;
  //   notifyListeners();

  //   Reference storageReference = FirebaseStorage.instance
  //       .ref()
  //       .child('avatars/default_avatars/${DateTime.now()}.gif');
  //   //'profilePics/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}');

  //   UploadTask uploadTask = storageReference.putData(fileBytes!, newMetadata);

  //   uploadTask.snapshotEvents.listen((snapshot) {
  //     final progress = snapshot.bytesTransferred / snapshot.totalBytes;

  //     uploadProgress = progress;
  //     notifyListeners();
  //   });

  //   await uploadTask.whenComplete(() async {
  //     String downloadUrl = await storageReference.getDownloadURL();

  //     if (downloadUrl != null || downloadUrl == "") {
  //       setProfilePic(context: context, url: downloadUrl);
  //     } else {
  //       Provider.of<BasicCommonWidgets>(context, listen: false)
  //           .errorAlert(context: context, error: "Something went wrong");
  //       clear();
  //     }

  //     fileDownloadUrl = downloadUrl;

  //     notifyListeners();
  //   });
  // }

  // Future setProfilePic({required BuildContext context, required url}) async {
  //   FirebaseFirestore.instance
  //       //   .collection('users')
  //       //   .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
  //       //   .update({
  //       // 'profilePic': url,
  //       .collection('default_avatars')
  //       .add({
  //     'avatar': url,
  //     'time': DateTime.now(),
  //   }).whenComplete(() {
  //     clear();
  //   });
  // }

  clear() {
    fileUploading = false;
    fileDownloadUrl = null;
    filePicked = false;
    fileExtension = null;
    fileBytes = null;
    filePath = null;
    mediaFiles = null;
    notifyListeners();
  }

  saveName({
    required BuildContext context,
    required String name,
  }) async {
    if (name.length > 50 || name.length < 5) {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: 'Name should be between 5 to 50 characters.');
    } else {
      Provider.of<AuthServices>(context, listen: false).name = name;

      Provider.of<BasicCommonWidgets>(context, listen: false)
          .successAlert(context: context, text: "Changes saved!");
      FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .update({
        "name": name,
      });
    }
  }

  saveUsername({
    required BuildContext context,
    required String previousUsername,
    required TextEditingController username,
  }) async {
    final valid = await Provider.of<AuthServices>(context, listen: false)
        .usernameCheck(usernameC: username);

    if (username.text.length > 15 || username.text.length < 5) {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: 'Username should be between 5 to 15 characters.');
    } else {
      if (username.text.trim() != previousUsername && !valid) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: 'This Username is chosen by another user. Try another!');
      } else {
        Provider.of<AuthServices>(context, listen: false).username =
            username.text.trim();

        Provider.of<BasicCommonWidgets>(context, listen: false)
            .successAlert(context: context, text: "Changes saved!");
        FirebaseFirestore.instance
            .collection("users")
            .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
            .update({
          "username": username.text.trim(),
        });
      }
    }
  }

  saveLink({
    required BuildContext context,
    required String link,
  }) async {
    Provider.of<AuthServices>(context, listen: false).link = link;

    Provider.of<BasicCommonWidgets>(context, listen: false)
        .successAlert(context: context, text: "Changes saved!");
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .update({
      "link": link,
    });
  }

  saveBio({
    required BuildContext context,
    required String bio,
  }) async {
    Provider.of<AuthServices>(context, listen: false).bio = bio;
    Provider.of<BasicCommonWidgets>(context, listen: false)
        .successAlert(context: context, text: "Changes saved!");
    FirebaseFirestore.instance
        .collection("users")
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .update({
      "bio": bio,
    });
  }

}
