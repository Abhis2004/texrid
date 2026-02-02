// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:path/path.dart' as p;
import 'package:texrid/chat/group_chat_services.dart';
import 'package:texrid/chat/post_chat_services.dart';
import 'package:texrid/chat/private_chat_services.dart';
import '../app_notifications/app_notification_services.dart';
import '../authentication/auth_services.dart';
import '../widgets/basic_common_widgets.dart';

class MediaUpload with ChangeNotifier {
  //---------------------- POST CHAT ----------------------\\

  bool mediaPicked = false;
  bool get getMediaPicked => mediaPicked;

  bool mediaUploading = false;
  bool get getMediaUploading => mediaUploading;

  List<String> mediaExtensionList = [];
  List<Uint8List> mediaFileBytes = [];
  List<Uint8List> get getMediaFileBytes => mediaFileBytes;

  List<String> mediaPath = [];
  List<String> get getMediaPath => mediaPath;

  List<File> mediaFiles = [];
  List<File> get getMediaFiles => mediaFiles;

  String? mediaType;
  String? get getMediaType => mediaType;

  int uploadProgress = 0;
  int get getUploadProgress => uploadProgress;

  int uploadedFiles = 0;
  int get gtUploadedFiles => uploadedFiles;

  List downloadUrls = [];
  List get getDownloadUrls => downloadUrls;

  clearMedia() {
    mediaPicked = false;
    mediaExtensionList = [];
    mediaFileBytes = [];
    mediaPath = [];
    mediaFiles = [];
    mediaType = null;
    downloadUrls = [];
    mediaUploading = false;
    uploadProgress = 0;
    uploadedFiles = 0;
    notifyListeners();
  }

  sendPostMediaWeb(
      {required BuildContext context, required String postId}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFileByte in mediaFileBytes) {
      String docId =
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';
      // String mediaType = ['.jpg', '.jpeg', '.png']
      //         .contains(mediaExtensionList[count])
      //     ? "image"
      //     : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtensionList[count])
      //         ? "video"
      //         : mediaExtensionList[count];
      String forElse = mediaExtensionList[count].replaceFirst(RegExp(r'.'), '');
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "document/$forElse",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'post_chat_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : mediaExtensionList[count]}');

      UploadTask uploadTask =
          storageReference.putData(mediaFileByte, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress.toInt();
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();

          downloadUrls.add(downloadUrl);
          FirebaseFirestore.instance
              .collection('all_posts')
              .doc(postId)
              .collection('chat')
              .doc(docId)
              .set({
            'sender_uid':
                Provider.of<AuthServices>(context, listen: false).getFinalUid,
            'message_id': docId,
            'isDeleted': false,
            'mentioned_users_map': {},
            'sending_time': DateTime.now(),
            'message': null,
            //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
            //'media_type': mediaType,
            'media_url': [downloadUrls[count]],
            'media_type': mediaType,
          });

          if (Provider.of<PostChatServices>(context, listen: false)
                  .getNewMessageNotificationSent ==
              false) {
            Provider.of<AppNotificationServices>(context, listen: false)
                .sendNewPostMessageNotification(
                    context: context, postId: postId);
            Provider.of<PostChatServices>(context, listen: false)
                .newMessageNotificationSent = true;
          }
          Provider.of<PostChatServices>(context, listen: false).mentions = [];
          Provider.of<PostChatServices>(context, listen: false)
              .updatePostLastInteraction(postId: postId);
          Provider.of<PostChatServices>(context, listen: false)
              .updateJoinedUserPostLastInteraction(
                  context: context, postId: postId);

          uploadedFiles++;
          count++;

          notifyListeners();
        } catch (e) {
          print(e);
        }
      });
    }
    clearMedia();
  }

  sendPostMedia({required BuildContext context, required String postId}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFile in mediaFiles) {
      String docId =
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';
      // String mediaType = ['.jpg', '.jpeg', '.png']
      //         .contains(mediaExtensionList[count])
      //     ? "image"
      //     : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtensionList[count])
      //         ? "video"
      //         : mediaExtensionList[count];
      String forElse = mediaExtensionList[count].replaceFirst(RegExp(r'.'), '');
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "document/$forElse",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'post_chat_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : mediaExtensionList[count]}');

      UploadTask uploadTask = storageReference.putFile(mediaFile, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress.toInt();
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();

          downloadUrls.add(downloadUrl);
          FirebaseFirestore.instance
              .collection('all_posts')
              .doc(postId)
              .collection('chat')
              .doc(docId)
              .set({
            'sender_uid':
                Provider.of<AuthServices>(context, listen: false).getFinalUid,
            'message_id': docId,
            'isDeleted': false,
            'mentioned_users_map': {},
            'sending_time': DateTime.now(),
            'message': null,
            //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
            //'media_type': mediaType,
            'media_url': [downloadUrls[count]],
            'media_type': mediaType,
          });
          if (Provider.of<PostChatServices>(context, listen: false)
                  .getNewMessageNotificationSent ==
              false) {
            Provider.of<AppNotificationServices>(context, listen: false)
                .sendNewPostMessageNotification(
                    context: context, postId: postId);
            Provider.of<PostChatServices>(context, listen: false)
                .newMessageNotificationSent = true;
          }
          Provider.of<PostChatServices>(context, listen: false).mentions = [];
          Provider.of<PostChatServices>(context, listen: false)
              .updatePostLastInteraction(postId: postId);
          Provider.of<PostChatServices>(context, listen: false)
              .updateJoinedUserPostLastInteraction(
                  context: context, postId: postId);

          uploadedFiles++;
          count++;
          notifyListeners();
        } catch (e) {
          print(e);
        }
      });
    }
    clearMedia();
  }

  sendGroupMediaWeb({required BuildContext context, required String id}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFileByte in mediaFileBytes) {
      String docId =
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';
      // String mediaType = ['.jpg', '.jpeg', '.png']
      //         .contains(mediaExtensionList[count])
      //     ? "image"
      //     : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtensionList[count])
      //         ? "video"
      //         : mediaExtensionList[count];
      String forElse = mediaExtensionList[count].replaceFirst(RegExp(r'.'), '');
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "document/$forElse",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'group_chat_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : mediaExtensionList[count]}');

      UploadTask uploadTask =
          storageReference.putData(mediaFileByte, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress.toInt();
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();

          downloadUrls.add(downloadUrl);
          FirebaseFirestore.instance
              .collection('groups')
              .doc(id)
              .collection('chat')
              .doc(docId)
              .set({
            'sender_uid':
                Provider.of<AuthServices>(context, listen: false).getFinalUid,
            'message_id': docId,
            'isDeleted': false,
            'mentioned_users_map': {},
            'sending_time': DateTime.now(),
            'message': null,
            //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
            //'media_type': mediaType,
            'media_url': [downloadUrls[count]],
            'media_type': mediaType,
          });

          FirebaseFirestore.instance.collection("groups").doc(id).update({
            "display_message":
                "${Provider.of<AuthServices>(context, listen: false).getUsername}: 📎attachment"
          });
          Provider.of<AppNotificationServices>(context, listen: false)
              .sendNewGroupMessageNotification(
            context: context,
            id: id,
            groupName: Provider.of<GroupChatServices>(context, listen: false)
                .getGroupName,
          );
          Provider.of<GroupChatServices>(context, listen: false).mentions = [];
          Provider.of<GroupChatServices>(context, listen: false)
              .updateGroupLastInteraction(id: id);
          Provider.of<GroupChatServices>(context, listen: false)
              .updateJoinedUserGroupLastInteraction(context: context, id: id);

          uploadedFiles++;
          count++;

          notifyListeners();
        } catch (e) {
          print(e);
        }
      });
    }
    clearMedia();
  }

  sendGroupMedia({required BuildContext context, required String id}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFile in mediaFiles) {
      String docId =
          '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';
      // String mediaType = ['.jpg', '.jpeg', '.png']
      //         .contains(mediaExtensionList[count])
      //     ? "image"
      //     : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtensionList[count])
      //         ? "video"
      //         : mediaExtensionList[count];
      String forElse = mediaExtensionList[count].replaceFirst(RegExp(r'.'), '');
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "document/$forElse",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'group_chat_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : mediaExtensionList[count]}');

      UploadTask uploadTask = storageReference.putFile(mediaFile, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress.toInt();
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();

          downloadUrls.add(downloadUrl);
          FirebaseFirestore.instance
              .collection('groups')
              .doc(id)
              .collection('chat')
              .doc(docId)
              .set({
            'sender_uid':
                Provider.of<AuthServices>(context, listen: false).getFinalUid,
            'message_id': docId,
            'isDeleted': false,
            'mentioned_users_map': {},
            'sending_time': DateTime.now(),
            'message': null,
            //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
            //'media_type': mediaType,
            'media_url': [downloadUrls[count]],
            'media_type': mediaType,
          });
          FirebaseFirestore.instance.collection("groups").doc(id).update({
            "display_message":
                "${Provider.of<AuthServices>(context, listen: false).getUsername}: 📎 attachment"
          });
          Provider.of<AppNotificationServices>(context, listen: false)
              .sendNewGroupMessageNotification(
            context: context,
            id: id,
            groupName: Provider.of<GroupChatServices>(context, listen: false)
                .getGroupName,
          );
          Provider.of<GroupChatServices>(context, listen: false).mentions = [];
          Provider.of<GroupChatServices>(context, listen: false)
              .updateGroupLastInteraction(id: id);
          Provider.of<GroupChatServices>(context, listen: false)
              .updateJoinedUserGroupLastInteraction(context: context, id: id);

          uploadedFiles++;
          count++;
          notifyListeners();
        } catch (e) {
          print(e);
        }
      });
    }
    clearMedia();
  }

  sendPrivateChatMedia(
      {required BuildContext context, required String id}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFile in mediaFiles) {
      // String mediaType = ['.jpg', '.jpeg', '.png']
      //         .contains(mediaExtensionList[count])
      //     ? "image"
      //     : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtensionList[count])
      //         ? "video"
      //         : mediaExtensionList[count];
      String forElse = mediaExtensionList[count].replaceFirst(RegExp(r'.'), '');
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "document/$forElse",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'private_chat_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : mediaExtensionList[count]}');

      UploadTask uploadTask = storageReference.putFile(mediaFile, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress.toInt();
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();

          downloadUrls.add(downloadUrl);
          privateChatMediaDetail(context: context, id: id, count: count);

          Provider.of<PrivateChatServices>(context, listen: false).mentions =
              [];
          Provider.of<PrivateChatServices>(context, listen: false)
              .updateChatLastInteraction(id: id, context: context);

          uploadedFiles++;
          count++;
          notifyListeners();
        } catch (e) {
          print(e);
        }
      });
    }
    clearMedia();
  }

  sendPrivateChatMediaWeb(
      {required BuildContext context, required String id}) async {
    int count = 0;
    mediaUploading = true;
    notifyListeners();
    for (final mediaFileByte in mediaFileBytes) {
      // String mediaType = ['.jpg', '.jpeg', '.png']
      //         .contains(mediaExtensionList[count])
      //     ? "image"
      //     : ['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtensionList[count])
      //         ? "video"
      //         : mediaExtensionList[count];
      String forElse = mediaExtensionList[count].replaceFirst(RegExp(r'.'), '');
      final newMetadata = SettableMetadata(
        contentType: mediaType == 'image'
            ? "image/png"
            : mediaType == 'video'
                ? "video/mp4"
                : "document/$forElse",
      );
      Reference storageReference = FirebaseStorage.instance.ref().child(
          'private_chat_media/${Provider.of<AuthServices>(context, listen: false).getFinalUid}/${DateTime.now()}${mediaType == 'image' ? ".png" : mediaType == 'video' ? ".mp4" : mediaExtensionList[count]}');

      UploadTask uploadTask =
          storageReference.putData(mediaFileByte, newMetadata);

      uploadTask.snapshotEvents.listen((snapshot) {
        final progress = snapshot.bytesTransferred / snapshot.totalBytes;

        uploadProgress = progress.toInt();
        notifyListeners();
      });

      await uploadTask.whenComplete(() async {
        try {
          String downloadUrl = await storageReference.getDownloadURL();

          downloadUrls.add(downloadUrl);
          privateChatMediaDetail(context: context, id: id, count: count);

          Provider.of<PrivateChatServices>(context, listen: false).mentions =
              [];
          Provider.of<PrivateChatServices>(context, listen: false)
              .updateChatLastInteraction(id: id, context: context);

          uploadedFiles++;
          count++;

          notifyListeners();
        } catch (e) {
          print(e);
        }
      });
    }
    clearMedia();
  }

  privateChatMediaDetail(
      {required BuildContext context, required id, required int count}) {
    String docId =
        '${Provider.of<AuthServices>(context, listen: false).getFinalUid}-${DateTime.now()}';
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .doc(id)
        .collection("chat")
        .doc(docId)
        .set({
      'sender_uid':
          Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'message_id': docId,
      'isDeleted': false,
      'mentioned_users_map': {},
      'sending_time': DateTime.now(),
      'message': null,
      //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
      //'media_type': mediaType,
      'media_url': [downloadUrls[count]],
      'media_type': mediaType,
    });
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
        .collection('conversations')
        .doc(id)
        .update({
      "display_message":
          "${Provider.of<AuthServices>(context, listen: false).getUsername}: 📎attachment"
    });

    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<PrivateChatServices>(context, listen: false).getOUid)
        .collection('conversations')
        .doc(id)
        .collection("chat")
        .doc(docId)
        .set({
      'sender_uid':
          Provider.of<AuthServices>(context, listen: false).getFinalUid,
      'message_id': docId,
      'isDeleted': false,
      'mentioned_users_map': {},
      'sending_time': DateTime.now(),
      'message': null,
      //'media_url': downloadUrls.isEmpty ? null : downloadUrls,
      //'media_type': mediaType,
      'media_url': [downloadUrls[count]],
      'media_type': mediaType,
    });
    FirebaseFirestore.instance
        .collection('users')
        .doc(Provider.of<PrivateChatServices>(context, listen: false).getOUid)
        .collection('conversations')
        .doc(id)
        .update({
      "display_message":
          "${Provider.of<AuthServices>(context, listen: false).getUsername}: 📎attachment"
    });
    Provider.of<PrivateChatServices>(context, listen: false)
        .deletionRequestManager(context: context, id: id);
    if (Provider.of<PrivateChatServices>(context, listen: false)
            .getNewMessageNotificationSent ==
        false) {
      Provider.of<AppNotificationServices>(context, listen: false)
          .sendNewMessageNotification(
        context: context,
        token:
            Provider.of<PrivateChatServices>(context, listen: false).getToken,
        muted: Provider.of<PrivateChatServices>(context, listen: false)
            .getOUserMuted!,
            isRequestAccepted: Provider.of<PrivateChatServices>(context, listen: false).getIsRequestAccepted!,
      );
    }

    Provider.of<PrivateChatServices>(context, listen: false)
        .newMessageNotificationSent = true;
  }

  Future pickImageFile({required BuildContext context}) async {
    clearMedia();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        if (!['.jpg', '.jpeg', '.png'].contains(mediaExtension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
          );
        } else {
          mediaExtensionList.add(mediaExtension);

          mediaFiles.add(File(file.path!));

          mediaPath.add(file.name);

          mediaType = "image";
        }
      }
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

      clearMedia();
    }
    notifyListeners();
  }

  Future pickVideoFile({required BuildContext context}) async {
    clearMedia();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mov', 'avi', 'mkv'],
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        if (!['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error:
                "Only '.mp4', '.mov', '.avi', '.mkv' file types are allowed.",
          );
        } else {
          mediaExtensionList.add(mediaExtension);

          mediaFiles.add(File(file.path!));

          mediaPath.add(file.path!);

          mediaType = "video";
        }
      }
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

      clearMedia();
    }
    notifyListeners();
  }

  Future pickDocumentFile({required BuildContext context}) async {
    clearMedia();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        mediaExtensionList.add(mediaExtension);

        mediaFiles.add(File(file.path!));

        mediaPath.add(file.name);

        mediaType = "document";
      }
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

      clearMedia();
    }
    notifyListeners();
  }

  Future pickImageFileWeb({required BuildContext context}) async {
    clearMedia();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        if (!['.jpg', '.jpeg', '.png'].contains(mediaExtension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error: "Only '.jpg', '.jpeg', '.png' file types are allowed.",
          );
        } else {
          mediaExtensionList.add(mediaExtension);

          mediaFileBytes.add(file.bytes!);

          mediaPath.add(file.name);

          mediaType = "image";
        }
      }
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

      clearMedia();
    }
    notifyListeners();
  }

  Future pickVideoFileWeb({required BuildContext context}) async {
    clearMedia();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.custom,
      allowedExtensions: ['mp4', 'mov', 'avi', 'mkv'],
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        if (!['.mp4', '.mov', '.avi', '.mkv'].contains(mediaExtension)) {
          Provider.of<BasicCommonWidgets>(context, listen: false).errorAlert(
            context: context,
            error:
                "Only '.mp4', '.mov', '.avi', '.mkv' file types are allowed.",
          );
        } else {
          mediaExtensionList.add(mediaExtension);

          mediaFileBytes.add(file.bytes!);

          mediaPath.add(file.name);

          mediaType = "video";
        }
      }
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

      clearMedia();
    }
    notifyListeners();
  }

  Future pickDocumentFileWeb({required BuildContext context}) async {
    clearMedia();
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: true,
      type: FileType.any,
    );

    if (result != null) {
      for (final file in result.files) {
        final mediaExtension = p.extension(file.name).toLowerCase();

        mediaExtensionList.add(mediaExtension);

        mediaFileBytes.add(file.bytes!);

        mediaPath.add(file.name);

        mediaType = "document";
      }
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

      clearMedia();
    }
    notifyListeners();
  }

  //--------------------------------------------------------\\
}
