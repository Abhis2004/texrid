// ignore_for_file: use_build_context_synchronously

import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/edit_profile/edit_profile_services.dart';
import 'package:texrid/theme/theme_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../authentication/auth_services.dart';
import '../text_field/text_fields.dart';
import '../widgets/buttons.dart';

class EditProfileWidgets with ChangeNotifier {
  bool showAvatars = false;
  bool get getShowAvatars => showAvatars;

  TextEditingController nameC = TextEditingController();
  TextEditingController get getNameC => nameC;
  TextEditingController usernameC = TextEditingController();
  TextEditingController get getusernameC => usernameC;
  TextEditingController linkC = TextEditingController();
  TextEditingController get getLinkC => linkC;
  TextEditingController bioC = TextEditingController();
  TextEditingController get getBioC => bioC;

  showHideAvatars() {
    showAvatars = !showAvatars;
    notifyListeners();
  }

  profilePicOptions({required BuildContext context}) {
    int num = Random().nextInt(7) + 1;
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/gallery.json",
            name: "Gallery",
            onTap: () {
              if (kIsWeb) {
                Provider.of<EditProfileServices>(context, listen: false)
                    .pickImageFileWeb(context);
              } else {
                Provider.of<EditProfileServices>(context, listen: false)
                    .pickImageFile(context);
              }
              Navigator.pop(context);
            },
            context: context,
          ),
        ),
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animation_profile/p$num.json",
            name: "Avatars",
            onTap: () {
              showHideAvatars();
              Navigator.pop(context);
            },
            context: context,
          ),
        ),
        Container(
          child: Provider.of<Buttons>(context, listen: false).animationButton(
            path: "animations/delete.json",
            name: "Remove",
            onTap: () {
              Provider.of<EditProfileServices>(context, listen: false)
                  .setProfilePic(
                context: context,
                url:
                    "https://firebasestorage.googleapis.com/v0/b/texrid.appspot.com/o/no_profile_picture%2Fno_profile_picture.png?alt=media&token=5342822c-1b80-4e1d-9a00-eeb70a9e46c7",
              )
                  .whenComplete(() {
                Navigator.pop(context);
              });
            },
            context: context,
          ),
        ),
      ],
    );
  }

  showDefaultAvatar({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .suggestionBox(
      context: context,
      suggestionWidget: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("default_avatars")
            .orderBy("time", descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Provider.of<BasicCommonWidgets>(context, listen: false)
                .loadinganimation(context);
          }

          List<QueryDocumentSnapshot> documents = snapshot.data!.docs;

          return GridView.builder(
            itemCount: documents.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
            ),
            itemBuilder: (context, index) {
              DocumentSnapshot document = documents[index];
              return MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () {
                    avatarConfirmationWidget(
                      context: context,
                      url: document.get('avatar'),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .profilePicWidgetWithoutImageViewAndBadge(
                      context: context,
                      url: document.get('avatar'),
                      radius: 25.0,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  avatarConfirmationWidget({required BuildContext context, required url}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .alertBox(context: context, children: [
      Container(
        child: Provider.of<BasicCommonWidgets>(context, listen: false)
            .profilePicWidgetWithoutImageViewAndBadge(
          context: context,
          url: url,
          radius: 80.0,
        ),
      ),
      const SizedBox(height: 10.0),
      Container(
        child: Provider.of<Buttons>(context, listen: false).button2(
          context: context,
          onTap: () {
            showHideAvatars();
            Provider.of<EditProfileServices>(context, listen: false)
                .setProfilePic(context: context, url: url);
            Navigator.pop(context);
          },
          text: "Confirm",
        ),
      ),
    ]);
  }

  showDefaultAvatart({required BuildContext context}) {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return StreamBuilder(
          stream: FirebaseFirestore.instance
              .collection("default_avatars")
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(child: CircularProgressIndicator());
            }

            List<QueryDocumentSnapshot> documents = snapshot.data!.docs;

            return Container(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                itemCount: documents.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                ),
                itemBuilder: (context, index) {
                  DocumentSnapshot document = documents[index];
                  return Container(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .profilePicWidgetWithoutImageViewAndBadge(
                      context: context,
                      url: document.get('avatar'),
                      radius: 40.0,
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  nameWid({required BuildContext context}) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Provider.of<ThemeServices>(context, listen: false)
                  .backgroundColor,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                Container(
                  child: Provider.of<TextFields>(context, listen: false)
                      .inputField(
                    context: context,
                    controller: nameC,
                    label: "Name",
                    keyboardType: TextInputType.name,
                    obscureText: false,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(height: 10.0),
                Container(
                  child: Provider.of<Buttons>(context, listen: false).button2(
                    context: context,
                    onTap: () async {
                      if (nameC.text.length > 50 || nameC.text.length < 5) {
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .errorAlert(
                                context: context,
                                error:
                                    'Name should be between 5 to 50 characters.');
                      } else {
                        Provider.of<AuthServices>(context, listen: false).name =
                            nameC.text;
                        Navigator.pop(context);
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .successAlert(
                                context: context, text: "Changes saved!");

                        FirebaseFirestore.instance
                            .collection("users")
                            .doc(Provider.of<AuthServices>(context,
                                    listen: false)
                                .getFinalUid)
                            .update({
                          "name": nameC.text.trim(),
                        });
                      }
                    },
                    text: "Save",
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    // return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
    //   context: context,
    //   children: [
    //     Container(
    //       child: Provider.of<TextFields>(context, listen: false).inputField(
    //         context: context,
    //         controller: nameC,
    //         label: "Name",
    //         keyboardType: TextInputType.name,
    //         obscureText: false,
    //         textCapitalization: TextCapitalization.sentences,
    //       ),
    //     ),
    //     const SizedBox(height: 10.0),
    //     Container(
    //       child: Provider.of<Buttons>(context, listen: false).button2(
    //         context: context,
    //         onTap: () async {
    //           if (nameC.text.length > 50 || nameC.text.length < 5) {
    //             Provider.of<BasicCommonWidgets>(context, listen: false)
    //                 .errorAlert(
    //                     context: context,
    //                     error: 'Name should be between 5 to 50 characters.');
    //           } else {
    //             Provider.of<AuthServices>(context, listen: false).name =
    //                 nameC.text;

    //             Provider.of<BasicCommonWidgets>(context, listen: false)
    //                 .successAlert(context: context, text: "Changes saved!");
    //             FirebaseFirestore.instance
    //                 .collection("users")
    //                 .doc(Provider.of<AuthServices>(context, listen: false)
    //                     .getFinalUid)
    //                 .update({
    //               "name": nameC.text,
    //             });
    //             Navigator.pop(context);
    //           }
    //         },
    //         text: "Save",
    //       ),
    //     ),
    //   ],
    // );
  }

  usernameWid(
      {required BuildContext context, required String previousUsername}) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Provider.of<ThemeServices>(context, listen: false)
                  .backgroundColor,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                Container(
                  child: Provider.of<TextFields>(context, listen: false)
                      .usernameInputField(
                    context: context,
                    controller: usernameC,
                  ),
                ),
                const SizedBox(height: 10.0),
                Container(
                  child: Provider.of<Buttons>(context, listen: false).button2(
                    context: context,
                    onTap: () async {
                      final valid = await Provider.of<AuthServices>(context,
                              listen: false)
                          .usernameCheck(usernameC: usernameC);

                      if (usernameC.text.length > 15 ||
                          usernameC.text.length < 5) {
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .errorAlert(
                                context: context,
                                error:
                                    'Username should be between 5 to 15 characters.');
                      } else {
                        if (usernameC.text.trim() != previousUsername &&
                            !valid) {
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .errorAlert(
                                  context: context,
                                  error:
                                      'This Username is chosen by another user. Try another!');
                        } else {
                          Provider.of<AuthServices>(context, listen: false)
                              .username = usernameC.text.trim();
                          Navigator.pop(context);
                          Provider.of<BasicCommonWidgets>(context,
                                  listen: false)
                              .successAlert(
                                  context: context, text: "Changes saved!");
                          FirebaseFirestore.instance
                              .collection("users")
                              .doc(Provider.of<AuthServices>(context,
                                      listen: false)
                                  .getFinalUid)
                              .update({
                            "username": usernameC.text.trim(),
                          });
                        }
                      }
                    },
                    text: "Save",
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  linkWid({
    required BuildContext context,
  }) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Provider.of<ThemeServices>(context, listen: false)
                  .backgroundColor,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                Container(
                  child: Provider.of<TextFields>(context, listen: false)
                      .inputField(
                    context: context,
                    controller: linkC,
                    label: "Link",
                    keyboardType: TextInputType.name,
                    obscureText: false,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                ),
                const SizedBox(height: 10.0),
                Container(
                  child: Provider.of<Buttons>(context, listen: false).button2(
                    context: context,
                    onTap: () async {
                      Provider.of<AuthServices>(context, listen: false).link =
                          linkC.text;
                      Navigator.pop(context);
                      Provider.of<BasicCommonWidgets>(context, listen: false)
                          .successAlert(
                              context: context, text: "Changes saved!");
                      FirebaseFirestore.instance
                          .collection("users")
                          .doc(Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid)
                          .update({
                        "link": linkC.text.trim(),
                      });
                    },
                    text: "Save",
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  bioWid({
    required BuildContext context,
  }) {
    showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              color: Provider.of<ThemeServices>(context, listen: false)
                  .backgroundColor,
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Column(
              children: [
                Container(
                  child: Provider.of<TextFields>(context, listen: false)
                      .multiLineTextField(
                    context: context,
                    controller: bioC,
                    label: "Bio",
                  ),
                ),
                const SizedBox(height: 10.0),
                Container(
                  child: Provider.of<Buttons>(context, listen: false).button2(
                    context: context,
                    onTap: () async {
                      Provider.of<AuthServices>(context, listen: false).bio =
                          bioC.text;
                      Navigator.pop(context);
                      Provider.of<BasicCommonWidgets>(context, listen: false)
                          .successAlert(
                              context: context, text: "Changes saved!");
                      FirebaseFirestore.instance
                          .collection("users")
                          .doc(Provider.of<AuthServices>(context, listen: false)
                              .getFinalUid)
                          .update({
                        "bio": bioC.text.trim(),
                      });
                    },
                    text: "Save",
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // showDefaultAvatar({required BuildContext context}) {
  //   return showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return StreamBuilder(
  //         stream: FirebaseFirestore.instance
  //             .collection("default_avatars")
  //             .snapshots(),
  //         builder: (context, snapshot) {
  //           if (!snapshot.hasData) {
  //             return Center(child: CircularProgressIndicator());
  //           }
  //           List<QueryDocumentSnapshot> documents = snapshot.data!.docs;
  //           return AlertDialog(
  //             title: Text(
  //               'Data from Firebase',
  //               style: TextStyle(
  //                 color: Provider.of<ThemeServices>(context, listen: false)
  //                     .textColor,
  //               ),
  //             ),
  //             content: GridView.builder(
  //               itemCount: documents.length,
  //               gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
  //                 crossAxisCount: 3,
  //               ),
  //               itemBuilder: (context, index) {
  //                 DocumentSnapshot document = documents[index];
  //                 return Provider.of<BasicCommonWidgets>(context, listen: false)
  //                     .profilePicWidgetWithoutImageViewAndBadge(
  //                   context: context,
  //                   url: document.get('url'),
  //                   radius: 80.0,
  //                 );
  //               },
  //             ),
  //           );
  //         },
  //       );
  //     },
  //   );
  // }
}
