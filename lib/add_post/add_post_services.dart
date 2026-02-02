// ignore_for_file: use_build_context_synchronously

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;
import 'package:texrid/app_notifications/app_notification_services.dart';
import 'package:texrid/services/app_and_device_detail.dart';
import 'package:uuid/uuid.dart';
import '../authentication/auth_services.dart';
import '../widgets/basic_common_widgets.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/functions.dart';

class AddPostServices with ChangeNotifier {
  bool mediaPicked = false;
  bool get getMediaPicked => mediaPicked;

  List<String> mediaextensionList = [];
  List<Uint8List> mediaFileBytes = [];
  List<Uint8List> get getMediaFileBytes => mediaFileBytes;

  List<String> mediaPath = [];
  List<String> get getMediaPath => mediaPath;

  List<File> mediaFiles = [];
  List<File> get getMediaFiles => mediaFiles;

  bool mediaUploading = false;
  bool get getMediaUploading => mediaUploading;

  List<String> downloadUrls = [];

  double uploadProgress = 0.0;
  double get getUploadProgress => uploadProgress;

  int uploadedFiles = 0;
  int get gtUploadedFiles => uploadedFiles;

  List tags = [];
  List mentions = [];
  var uuid = const Uuid();

  bool shareSucessfull = false;
  bool get getShareSucessfull => shareSucessfull;

  bool showingEmoji = false;
  bool get getShowingEmoji => showingEmoji;

  showEmoji() {
    showingEmoji = !showingEmoji;
    notifyListeners();
  }

  share({required String text, required BuildContext context}) async {
    shareSucessfull = false;
    mentions.addAll(extractDetections(text.toString().trim(),
        atSignRegExp)); //todo: not storing name after "."
    tags.addAll(
        extractDetections(text.toString().trim().toLowerCase(), hashTagRegExp));
    // shareSucessfull = false;
    // mentions.addAll(extractDetections(text.toString().trim(),
    //     atSignRegExp)); //todo: not storing name after "."
    // tags.addAll(
    //     extractDetections(text.toString().trim().toLowerCase(), hashTagRegExp));
    // if (text == "" && mediaFileBytes.isEmpty && mediaFiles.isEmpty) {
    // Provider.of<BasicCommonWidgets>(context, listen: false)
    //     .errorAlert(context: context, error: "Nothing to share.");
    // } else if (mediaType != null) {
    // if (downloadUrls!.isEmpty) {
    //   Provider.of<BasicCommonWidgets>(context, listen: false)
    //       .errorAlert(context: context, error: "Files not uploaded.");
    // } else if (uploadedFiles != mediaFileBytes.length) {
    //   Provider.of<BasicCommonWidgets>(context, listen: false)
    //       .errorAlert(context: context, error: "Files are still uploading.");
    // }
    // } else {
    //   shareSucessfull = true;
    //   addPost(context: context, text: text).whenComplete(() {
    //     clear();
    //   });
    // }
    if (kIsWeb) {
      if (text == "" && mediaFileBytes.isEmpty) {
        Provider.of<BasicCommonWidgets>(context, listen: false)
            .errorAlert(context: context, error: "Nothing to share.");
      } else {
        if (mediaPicked == true) {
          if (downloadUrls.isEmpty) {
            Provider.of<BasicCommonWidgets>(context, listen: false)
                .errorAlert(context: context, error: "Files not uploaded.");
          } else if (uploadedFiles != mediaFileBytes.length) {
            Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
                context: context, error: "Files are still uploading.");
          } else {
            shareSucessfull = true;
            addPost(context: context, text: text).whenComplete(() {
              clear();
            });
          }
        } else {
          shareSucessfull = true;
          addPost(context: context, text: text).whenComplete(() {
            clear();
          });
        }
      }
    } else {
      if (text == "" && mediaFiles.isEmpty) {
        Provider.of<BasicCommonWidgets>(context, listen: false)
            .errorAlert(context: context, error: "Nothing to share.");
      } else {
        if (mediaPicked == true) {
          if (downloadUrls.isEmpty) {
            Provider.of<BasicCommonWidgets>(context, listen: false)
                .errorAlert(context: context, error: "Files not uploaded.");
          } else if (uploadedFiles != mediaFiles.length) {
            Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
                context: context, error: "Files are still uploading.");
          } else {
            shareSucessfull = true;
            addPost(context: context, text: text).whenComplete(() {
              clear();
            });
          }
        } else {
          shareSucessfull = true;
          addPost(context: context, text: text).whenComplete(() {
            clear();
          });
        }
      }
    }
  }

  Future addPost({required BuildContext context, required String text}) async {
    var v1 = uuid.v1();
    var tm = DateTime.now();

    Map<String, String> mentionedUserUidMap = Map();
    for (var i = 0; i < mentions.length; i++) {
      print(i);
      print(mentions[i]);
      String uName = mentions[i].toString().replaceAll(RegExp('@'), '');
      await FirebaseFirestore.instance
          .collection('users')
          .where('username', isEqualTo: uName)
          .get()
          .then(
        (QuerySnapshot querySnapshot) {
          querySnapshot.docs.forEach((doc) async {
            mentionedUserUidMap[mentions[i]] = doc['profileId'];
          });
        },
      );
    }

    FirebaseFirestore.instance
        .collection("all_posts")
        .doc(
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$v1')
        .set({
      'postId':
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$v1',
      'ownerId': Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'joined': 0,
      'like': 0,
      'dislike': 0,
      'text': text,
      'tags': tags,
      'mentioned_users_map': mentionedUserUidMap,
      'time': tm,
      // 'media_type': mediaType,
      'media_url': downloadUrls.isEmpty ? null : downloadUrls,
      'last_interaction': tm,
      'messageSharing': true,
      'privateChat': false,
      'postExist': true,
      'device_brand': kIsWeb
          ? "web"
          : Provider.of<AppAndDeviceDetail>(context, listen: false).getBrand,
    });
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('user_posts')
        .doc(
            '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$v1')
        .set({
      'postId':
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$v1',
      'ownerId': Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'joined': 0,
      'like': 0,
      'dislike': 0,
      'text': text,
      'tags': tags,
      'mentioned_users_map': mentionedUserUidMap,
      'time': tm,
      // 'media_type': mediaType,
      'media_url': downloadUrls.isEmpty ? null : downloadUrls,
      'last_interaction': tm,
      'messageSharing': true,
      'privateChat': false,
      'postExist': true,
      'device_brand': kIsWeb
          ? "web"
          : Provider.of<AppAndDeviceDetail>(context, listen: false).getBrand,
    });
    Provider.of<BasicCommonWidgets>(context, listen: false)
        .successAlert(context: context, text: "Shared!");
    Provider.of<AppNotificationServices>(context, listen: false)
        .newPostNotification(
      context: context,
      postId:
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$v1',
    );
    for (var i = 0; i < mentions.length; i++) {
      String uName = mentions[i].toString().replaceAll(RegExp('@'), '');
      if (uName !=
          Provider.of<AuthServices>(context, listen: false).getUsername) {
        Provider.of<AppNotificationServices>(context, listen: false)
            .postMentionNotification(
                context: context,
                uName: uName,
                postId:
                    '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-$v1');
        print(mentions[i]);
      }
    }
  }

  Future pickMediaFileWeb({required BuildContext context}) async {
    clear();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov', 'avi', 'mkv'],
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        if (!['.jpg', '.jpeg', '.png', '.mp4', '.mov', '.avi', '.mkv']
            .contains(mediaExtension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error:
                "Only '.jpg', '.jpeg', '.png', '.mp4', '.mov', '.avi', '.mkv' file types are allowed.",
          );
        } else {
          mediaextensionList.add(mediaExtension);

          mediaFileBytes.add(file.bytes!);

          mediaPath.add(file.name);
        }
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    if (mediaFileBytes.isNotEmpty && mediaFileBytes.length <= 5) {
      mediaPicked = true;
    } else {
      if (mediaFileBytes.length > 5) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Please select no more than 5 files.",
        );
      }

      clear();
    }
    notifyListeners();
  }

  Future uploadMediaFilesToStorageWeb({required BuildContext context}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFileByte in mediaFileBytes) {
      String mediaType = ['.jpg', '.jpeg', '.png']
              .contains(mediaextensionList[count])
          ? "image"
          : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaextensionList[count])
              ? "video"
              : "";
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'post_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : ""}');

      UploadTask uploadTask =
          storageReference.putData(mediaFileByte, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress;
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        String downloadUrl = await storageReference.getDownloadURL();

        downloadUrls.add(downloadUrl);
        uploadedFiles++;
        count++;
        notifyListeners();
      });
    }
  }

  Future pickMediaFile({required BuildContext context}) async {
    clear();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'mp4', 'mov', 'avi', 'mkv'],
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        if (!['.jpg', '.jpeg', '.png', '.mp4', '.mov', '.avi', '.mkv']
            .contains(mediaExtension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error:
                "Only '.jpg', '.jpeg', '.png', '.mp4', '.mov', '.avi', '.mkv' file types are allowed.",
          );
        } else {
          mediaextensionList.add(mediaExtension);

          mediaFiles.add(File(file.path!));

          ['.jpg', '.jpeg', '.png'].contains(mediaExtension)
              ? mediaPath.add(file.name)
              : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtension)
                  ? mediaPath.add(file.path!)
                  : "";
        }
      }
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
        context: context,
        error: "No file was selected.",
      );
    }
    if (mediaFiles.isNotEmpty && mediaFiles.length <= 5) {
      mediaPicked = true;
    } else {
      if (mediaFiles.length > 5) {
        Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
          context: context,
          error: "Please select no more than 5 files.",
        );
      }

      clear();
    }
    notifyListeners();
  }

  Future uploadMediaFilesToStorage({required BuildContext context}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFile in mediaFiles) {
      String mediaType = ['.jpg', '.jpeg', '.png']
              .contains(mediaextensionList[count])
          ? "image"
          : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaextensionList[count])
              ? "video"
              : "";
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'post_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : ""}');

      UploadTask uploadTask = storageReference.putFile(mediaFile, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress;
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();
         
          downloadUrls.add(downloadUrl);
        } catch (e) {
         
        }

        uploadedFiles++;
        count++;

      

        notifyListeners();
      });
    }
  }

  // not showing Upload
  // not saving .mp4 extension

  // Future pickImageFileWeb(context) async {
  //   clear();
  // FilePickerResult? result = await FilePicker.platform.pickFiles(
  //   allowMultiple: true,
  //   type: FileType.custom,
  //   allowedExtensions: ['jpg', 'jpeg', 'png'],
  // );
  //   if (result != null) {
  //     for (final file in result.files) {
  //       final imageMediaextension = p.extension(file.name).toLowerCase();
  // if (!['.jpg', '.jpeg', '.png'].contains(imageMediaextension)) {
  //   Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //     context: context,
  //     error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
  //   );
  // } else {
  //         mediaextensionList.add(imageMediaextension);
  //         mediaFileBytes.add(file.bytes!);
  //         mediaPath.add(file.name);
  //         mediaType = "image";
  //       }
  //     }
  // } else {
  //   Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //     context: context,
  //     error: "No file was selected.",
  //   );
  // }
  // if (mediaFileBytes.isNotEmpty && mediaFileBytes.length <= 5) {
  //   mediaPicked = true;
  // } else {
  //   if (mediaFileBytes.length > 5) {
  //     Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //       context: context,
  //       error: "Please select no more than 5 files.",
  //     );
  //   }
  //   clear();
  // }
  // notifyListeners();
  // }

  // Future pickImageFile(context) async {
  //   clear();
  //   FilePickerResult? result = await FilePicker.platform.pickFiles(
  //     allowMultiple: true,
  //     type: FileType.custom,
  //     allowedExtensions: ['jpg', 'jpeg', 'png'],
  //   );
  //   if (result != null) {
  //     for (final file in result.files) {
  //       final imageMediaextension = p.extension(file.name).toLowerCase();
  //       if (!['.jpg', '.jpeg', '.png'].contains(imageMediaextension)) {
  //         Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //           context: context,
  //           error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
  //         );
  //       } else {
  // mediaextensionList.add(imageMediaextension);
  // mediaFiles.add(File(file.path!));
  // mediaPath.add(file.name);
  //         mediaType = "image";
  //       }
  //     }
  //   } else {
  //     Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //       context: context,
  //       error: "No file was selected.",
  //     );
  //   }
  //   if (mediaFiles.isNotEmpty && mediaFiles.length <= 5) {
  //     mediaPicked = true;
  //   } else {
  //     if (mediaFiles.length > 5) {
  //       Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //         context: context,
  //         error: "Please select no more than 5 files.",
  //       );
  //     }
  //     clear();
  //   }
  //   notifyListeners();
  // }

  // Future pickVideoFile(context) async {
  //   clear();
  //   FilePickerResult? result = await FilePicker.platform.pickFiles(
  //     allowMultiple: true,
  //     type: FileType.custom,
  //     allowedExtensions: ['mp4', 'mov', 'avi', 'mkv'],
  //   );
  //   if (result != null) {
  //     for (final file in result.files) {
  //       final mediaextension = p.extension(file.name).toLowerCase();
  //       if (!['.mp4', '.mov', '.avi', '.mkv'].contains(mediaextension)) {
  //         Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //           context: context,
  //           error:
  //               "Only '.mp4', '.mov', '.avi', '.mkv' file types are allowed.",
  //         );
  //       } else {
  // mediaextensionList.add(mediaextension);
  // mediaFiles.add(File(file.path!));
  // mediaPath.add(file.path!);
  //         mediaType = "video";
  //       }
  //     }
  //   } else {
  //     Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //       context: context,
  //       error: "No file was selected.",
  //     );
  //   }
  //   if (mediaFiles.isNotEmpty && mediaFiles.length <= 5) {
  //     mediaPicked = true;
  //   } else {
  //     if (mediaFiles.length > 5) {
  //       Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //         context: context,
  //         error: "Please select no more than 5 files.",
  //       );
  //     }
  //     clear();
  //   }
  //   notifyListeners();
  // }

  // Future pickVideoFileWeb(context) async {
  //   clear();
  //   FilePickerResult? result = await FilePicker.platform.pickFiles(
  //     allowMultiple: true,
  //     type: FileType.custom,
  //     allowedExtensions: ['mp4', 'mov', 'avi', 'mkv'],
  //   );
  //   if (result != null) {
  //     for (final file in result.files) {
  //       final imageMediaextension = p.extension(file.name).toLowerCase();
  //       if (!['.mp4', '.mov', '.avi', '.mkv'].contains(imageMediaextension)) {
  //         Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //           context: context,
  //           error:
  //               "Only '.mp4', '.mov', '.avi', '.mkv' file types are allowed.",
  //         );
  //       } else {
  //         mediaextensionList.add(imageMediaextension);
  //         mediaFileBytes.add(file.bytes!);
  //         mediaPath.add(file.name);
  //         mediaType = "video";
  //       }
  //     }
  //   } else {
  //     Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //       context: context,
  //       error: "No file was selected.",
  //     );
  //   }
  //   if (mediaFileBytes.isNotEmpty && mediaFileBytes.length <= 5) {
  //     mediaPicked = true;
  //   } else {
  //     if (mediaFileBytes.length > 5) {
  //       Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
  //         context: context,
  //         error: "Please select no more than 5 files.",
  //       );
  //     }
  //     mediaFiles.clear();
  //   }
  //   notifyListeners();
  // }

  // Future uploadMediaFilesToStorageWeb({required BuildContext context}) async {
  //   final newMetadata = SettableMetadata(
  //     contentType: mediaType == 'image'
  //         ? "image/png"
  //         : mediaType == 'video'
  //             ? "video/mp4"
  //             : "",
  //   );
  //   mediaUploading = true;
  //   notifyListeners();
  //   for (final mediaFileByte in mediaFileBytes) {
  //     Reference storageReference = FirebaseStorage.instance.ref().child(
  //         'post_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : ""}');
  //     UploadTask uploadTask =
  //         storageReference.putData(mediaFileByte, newMetadata);
  //     uploadTask.snapshotEvents.listen((snapshot) {
  //       final progress = snapshot.bytesTransferred / snapshot.totalBytes;
  //       uploadProgress = progress;
  //       notifyListeners();
  //     });
  //     await uploadTask.whenComplete(() async {
  //       String downloadUrl = await storageReference.getDownloadURL();
  //       downloadUrls!.add(downloadUrl);
  //       uploadedFiles++;
  //       notifyListeners();
  //     });
  //   }
  // }

  // Future uploadMediaFilesToStorage({required BuildContext context}) async {
  //   final newMetadata = SettableMetadata(
  //     contentType: mediaType == 'image'
  //         ? "image/png"
  //         : mediaType == 'video'
  //             ? "video/mp4"
  //             : "",
  //   );
  //   mediaUploading = true;
  //   notifyListeners();
  //   for (final mediaFile in mediaFiles) {
  //     Reference storageReference = FirebaseStorage.instance.ref().child(
  //         'post_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}');
  //     UploadTask uploadTask = storageReference.putFile(mediaFile, newMetadata);
  //     uploadTask.snapshotEvents.listen((snapshot) {
  //       final progress = snapshot.bytesTransferred / snapshot.totalBytes;
  //       uploadProgress = progress;
  //       notifyListeners();
  //     });
  //     await uploadTask.whenComplete(() async {
  //       String downloadUrl = await storageReference.getDownloadURL();
  //       downloadUrls!.add(downloadUrl);
  //       uploadedFiles++;
  //       notifyListeners();
  //     });
  //   }
  // }

  clear() {
    tags = [];
    mentions = [];
    uploadedFiles = 0;
    mediaUploading = false;
    downloadUrls = [];
    mediaPicked = false;
    mediaextensionList = [];
    mediaFileBytes = [];
    mediaPath = [];
    mediaFiles = [];
    //mediaType = null;
    shareSucessfull = false;

    notifyListeners();
  }
}
