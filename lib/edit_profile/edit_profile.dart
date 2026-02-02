import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/edit_profile/edit_profile_services.dart';
import 'package:texrid/edit_profile/edit_profile_widgets.dart';
import 'package:texrid/services/basic_common_services.dart';

import '../authentication/auth_services.dart';
import '../routes/route_constants.dart';
import '../services/responsive_layout.dart';
import '../text_field/text_field_editor_constants.dart';

import '../theme/theme_services.dart';
import '../widgets/basic_common_widgets.dart';
import '../widgets/buttons.dart';

class EditProfile extends StatefulWidget {
  const EditProfile({Key? key}) : super(key: key);

  @override
  _EditProfileState createState() => _EditProfileState();
}

class _EditProfileState extends State<EditProfile> {
  final textFieldController = TextFieldEditorConstant();
  @override
  Widget build(BuildContext context) {
    return Consumer<AuthServices>(
      builder: (context, authServices, child) {
        return authServices.finalUid == null
            ? Scaffold(
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                body: Center(
                  child: SingleChildScrollView(
                    child:
                        Provider.of<BasicCommonWidgets>(context, listen: false)
                            .signInToaccessScreen(
                                context: context,
                                onSingIn: () {
                                  context.pushNamed(RouteConstants.login);
                                }),
                  ),
                ),
              )
            : ResponsiveLayout(
                mobileBody: mobileBody(),
                desktopBody: desktopBody(),
              );
      },
    );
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
        centerTitle: true,
        title: Text(
          'Edit profile',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: Center(
        child: body(),
      ),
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
          'Edit profile',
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
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection("users")
          .doc(Provider.of<AuthServices>(context, listen: false).getFinalUid)
          .snapshots(),
      builder: ((context, snapshot) {
        if (snapshot.hasError) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .errorScreen(
            context: context,
            error: "Something went wrong",
          );
        }

        if (snapshot.hasData && !snapshot.data!.exists) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .errorScreen(
            context: context,
            error: "Document does not exist",
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Provider.of<BasicCommonWidgets>(context, listen: false)
              .loadinganimation(context);
        }

        Map<String, dynamic> data =
            snapshot.data!.data() as Map<String, dynamic>;

        return Consumer2<EditProfileServices, EditProfileWidgets>(
            builder: (context, editProfileServices, editProfileWidgets, _) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  editProfileServices.getFilePicked == false
                      ? MouseRegion(
                          cursor: SystemMouseCursors.click,
                          child: GestureDetector(
                            onTap: () {
                              editProfileWidgets.profilePicOptions(
                                context: context,
                              );
                            },
                            child: Provider.of<BasicCommonWidgets>(context,
                                    listen: false)
                                .profilePicWidgetWithoutImageViewAndBadge(
                              context: context,
                              url: data["profilePic"],
                              radius: 80.0,
                            ),
                          ),
                        )
                      : Column(
                          children: [
                            kIsWeb
                                ? CircleAvatar(
                                    radius: 80.0,
                                    backgroundColor: Provider.of<ThemeServices>(
                                            context,
                                            listen: false)
                                        .backgroundColor,
                                    backgroundImage: MemoryImage(
                                        editProfileServices.getfileBytes!),
                                  )
                                : CircleAvatar(
                                    radius: 80.0,
                                    backgroundColor: Provider.of<ThemeServices>(
                                            context,
                                            listen: false)
                                        .backgroundColor,
                                    backgroundImage: FileImage(
                                      editProfileServices.getMediaFiles!,
                                    ),
                                  ),
                            editProfileServices.getFileUploading == false
                                ? Container(
                                    child: Provider.of<Buttons>(context,
                                            listen: false)
                                        .animationButton(
                                      path: "animations/upload.json",
                                      name: "Upload",
                                      onTap: () {
                                        if (kIsWeb) {
                                          editProfileServices
                                              .uploadMediaFilesToStorageWeb(
                                                  context: context);
                                        } else {
                                          editProfileServices
                                              .uploadMediaFilesToStorage(
                                                  context: context);
                                        }
                                      },
                                      context: context,
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 10.0, horizontal: 100.0),
                                    child: Provider.of<BasicCommonWidgets>(
                                            context,
                                            listen: false)
                                        .progressIndicator(
                                      progress:
                                          editProfileServices.getUploadProgress,
                                      context: context,
                                    ),
                                  ),
                            editProfileServices.getFileUploading == false
                                ? Container(
                                    child: Provider.of<Buttons>(context,
                                            listen: false)
                                        .animationButton(
                                      path: "animations/cancel.json",
                                      name: "Cancel",
                                      onTap: () {
                                        editProfileServices.clear();
                                      },
                                      context: context,
                                    ),
                                  )
                                : Container(),
                          ],
                        ),
                  editProfileWidgets.getShowAvatars == false
                      ? Container()
                      : Column(
                          children: [
                            const SizedBox(height: 10.0),
                            Provider.of<Buttons>(context, listen: false)
                                .button3(
                                    context: context,
                                    onTap: () {
                                      editProfileWidgets.showHideAvatars();
                                    },
                                    text: "Hide"),
                            Container(
                              child: editProfileWidgets.showDefaultAvatar(
                                  context: context),
                            ),
                          ],
                        ),
                  const SizedBox(height: 10.0),
                  ListTile(
                    leading: Text(
                      "Name:",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    title: Text(
                      data["name"],
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        editProfileWidgets.nameC = TextEditingController(
                            text: data['name'].toString().trim());
                        editProfileWidgets.nameWid(
                          context: context,
                        );
                      },
                      icon: Icon(
                        Icons.edit,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Text(
                      "Username:",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    title: Text(
                      "@${data["username"]}",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        editProfileWidgets.usernameC = TextEditingController(
                            text: data['username'].toString().trim());
                        editProfileWidgets.usernameWid(
                          context: context,
                          previousUsername: data["username"],
                        );
                      },
                      icon: Icon(
                        Icons.edit,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ),
                  ListTile(
                    onTap: () {
                      Provider.of<BasicCommonServices>(context, listen: false)
                          .launchUrls(
                        link: data["link"],
                      );
                    },
                    leading: Text(
                      "Link:",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    title: Text(
                      data["link"],
                      style: const TextStyle(
                        color: Colors.blue,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        editProfileWidgets.linkC = TextEditingController(
                            text: data['link'].toString().trim());
                        editProfileWidgets.linkWid(
                          context: context,
                        );
                      },
                      icon: Icon(
                        Icons.edit,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: Text(
                      "Bio:",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    title: Text(
                      data["bio"],
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        editProfileWidgets.bioC = TextEditingController(
                            text: data['bio'].toString().trim());
                        editProfileWidgets.bioWid(
                          context: context,
                        );
                      },
                      icon: Icon(
                        Icons.edit,
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 40.0),
                ],
              ),
            ),
          );
        });
      }),
    );
  }
}
