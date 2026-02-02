import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/account/account_services.dart';
import 'package:texrid/text_field/text_field_editor_constants.dart';
import 'package:texrid/text_field/text_fields.dart';
import 'package:texrid/theme/theme_services.dart';

import '../widgets/basic_common_widgets.dart';
import '../widgets/buttons.dart';
import '../widgets/image_viewer.dart';

class AccountWidget with ChangeNotifier {
  final textFieldController = TextFieldEditorConstant();

  accountInfo({
    required BuildContext context,
    required leading,
    required title,
    trailing,
  }) {
    return Column(
      children: [
        Divider(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        ListTile(
          leading: Text(
            leading,
            style: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          trailing: trailing,
        ),
      ],
    );
  }

  emailVerificationWidget(
      {required BuildContext context, required email, required onTap}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alert(
      context: context,
      text:
          "After clicking the button below a verification email will be send to $email. You will also get logged out after clicking the button below, log in again after verifying you email address.",
      onTap: onTap,
      buttonName: "Send Email",
    );
  }

  mailSent({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/password_reset_mail_sent.json',
            repeat: false,
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Text(
                textAlign: TextAlign.center,
                "Verification email sent!",
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              Text(
                textAlign: TextAlign.center,
                "Check SPAM BOX if you can't find the mail.",
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  profileAuthWidget({required BuildContext context, required bool isDesktop}) {
    return showModalBottomSheet(
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.only(top: 150.0),
          child: Scaffold(
            backgroundColor: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
            appBar: AppBar(
              iconTheme: IconThemeData(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
              automaticallyImplyLeading: false,
              centerTitle: true,
              backgroundColor: Provider.of<ThemeServices>(context, listen: false).appBarColor,
              title: Text(
                'Profile Authentication',
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 25.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: const Icon(
                    Icons.close,
                  ),
                ),
              ],
            ),
            body: Consumer<AccountServices>(
                builder: (context, accountServices, _) {
              return accountServices.profileAuthDocExist == true
                  ? Container(
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .successScreen(
                              context: context, text: "Profile is in review."),
                    )
                  : SingleChildScrollView(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: isDesktop
                                ? MediaQuery.of(context).size.width * 0.1
                                : 8.0),
                        child: Column(
                          children: [
                            const SizedBox(height: 10.0),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Person in the document will be responsible '
                                  'for any activity from this account.',
                                  style: TextStyle(
                                    color: Provider.of<ThemeServices>(context,
                                            listen: false)
                                        .indicatorColor,
                                    fontSize: 16.0,
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                Text(
                                  "1. Government-issued IDs (driver's license, passport or other national ID cards).",
                                  style: TextStyle(
                                    color: Provider.of<ThemeServices>(context,
                                            listen: false)
                                        .textColor,
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                Text(
                                  "2. Picture should be of original ID (photocopy, xerox, etc are not accepted).",
                                  style: TextStyle(
                                    color: Provider.of<ThemeServices>(context,
                                            listen: false)
                                        .textColor,
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                Text(
                                  "3. Make sure the document and the things written in the document "
                                  "is clearly visible.",
                                  style: TextStyle(
                                    color: Provider.of<ThemeServices>(context,
                                            listen: false)
                                        .textColor,
                                  ),
                                ),
                                const SizedBox(height: 10.0),
                                Text(
                                  "4. Name should match the name on the document.",
                                  style: TextStyle(
                                    color: Provider.of<ThemeServices>(context,
                                            listen: false)
                                        .textColor,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20.0),
                            Container(
                              child: Provider.of<TextFields>(context,
                                      listen: false)
                                  .inputField(
                                textCapitalization:
                                    TextCapitalization.sentences,
                                context: context,
                                controller:
                                    textFieldController.fullNameController,
                                label: "Full Name",
                                keyboardType: TextInputType.name,
                                obscureText: false,
                              ),
                            ),
                            const SizedBox(height: 20.0),
                            kIsWeb
                                ? Container(
                                    child: accountServices
                                                .getFrontDocMediaPath ==
                                            null
                                        ? Provider.of<Buttons>(context,
                                                listen: false)
                                            .animationButton(
                                            path:
                                                "animations/identity_front.json",
                                            name: "ID Front",
                                            onTap: () {
                                              accountServices
                                                  .pickFrontDocImageFileWeb(
                                                      context);
                                            },
                                            context: context,
                                          )
                                        : Column(
                                            children: [
                                              SizedBox(
                                                height: 200.0,
                                                child: AspectRatio(
                                                  aspectRatio: 16.0 / 9.0,
                                                  child: ImageViewer(
                                                    child: Image(
                                                        image: MemoryImage(
                                                            accountServices
                                                                .frontDocFileBytes!)),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 10.0),
                                              accountServices
                                                          .getDocFrontUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/upload.json",
                                                        name: "Upload",
                                                        onTap: () {
                                                          accountServices
                                                              .uploadDocFrontWeb(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Padding(
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 100.0),
                                                      child: Provider.of<
                                                                  BasicCommonWidgets>(
                                                              context,
                                                              listen: false)
                                                          .progressIndicator(
                                                        progress: accountServices
                                                            .getFrontDocUploadProgress,
                                                        context: context,
                                                      ),
                                                    ),
                                              accountServices
                                                          .getDocFrontUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/retry.json",
                                                        name: "Retry",
                                                        onTap: () {
                                                          accountServices
                                                              .pickFrontDocImageFileWeb(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Container(),
                                            ],
                                          ),
                                  )
                                : Container(
                                    child: accountServices
                                                .getFrontDocMediaPath ==
                                            null
                                        ? Provider.of<Buttons>(context,
                                                listen: false)
                                            .animationButton(
                                            path:
                                                "animations/identity_front.json",
                                            name: "ID Front",
                                            onTap: () {
                                              accountServices
                                                  .pickFrontDocImageFile(
                                                      context);
                                            },
                                            context: context,
                                          )
                                        : Column(
                                            children: [
                                              SizedBox(
                                                height: 200.0,
                                                child: AspectRatio(
                                                  aspectRatio: 16.0 / 9.0,
                                                  child: ImageViewer(
                                                    child: Image(
                                                      image: FileImage(
                                                        accountServices
                                                            .getFrontDocFile!,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 10.0),
                                              accountServices
                                                          .getDocFrontUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/upload.json",
                                                        name: "Upload",
                                                        onTap: () {
                                                          accountServices
                                                              .uploadDocFront(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Padding(
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 100.0),
                                                      child: Provider.of<
                                                                  BasicCommonWidgets>(
                                                              context,
                                                              listen: false)
                                                          .progressIndicator(
                                                        progress: accountServices
                                                            .getFrontDocUploadProgress,
                                                        context: context,
                                                      ),
                                                    ),
                                              accountServices
                                                          .getDocFrontUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/retry.json",
                                                        name: "Retry",
                                                        onTap: () {
                                                          accountServices
                                                              .pickFrontDocImageFile(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Container(),
                                            ],
                                          ),
                                  ),
                            Divider(
                              color: Provider.of<ThemeServices>(context,
                                      listen: false)
                                  .indicatorColor,
                            ),
                            kIsWeb
                                ? Container(
                                    child: accountServices
                                                .getBackDocMediaPath ==
                                            null
                                        ? Provider.of<Buttons>(context,
                                                listen: false)
                                            .animationButton(
                                            path:
                                                "animations/identity_back.json",
                                            name: "ID Back",
                                            onTap: () {
                                              accountServices
                                                  .pickBackDocImageFileWeb(
                                                      context);
                                            },
                                            context: context,
                                          )
                                        : Column(
                                            children: [
                                              SizedBox(
                                                height: 200.0,
                                                child: AspectRatio(
                                                  aspectRatio: 16.0 / 9.0,
                                                  child: ImageViewer(
                                                    child: Image(
                                                        image: MemoryImage(
                                                            accountServices
                                                                .backDocFileBytes!)),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 10.0),
                                              accountServices
                                                          .getDocBackUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/upload.json",
                                                        name: "Upload",
                                                        onTap: () {
                                                          accountServices
                                                              .uploadDocBackWeb(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Padding(
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 100.0),
                                                      child: Provider.of<
                                                                  BasicCommonWidgets>(
                                                              context,
                                                              listen: false)
                                                          .progressIndicator(
                                                        progress: accountServices
                                                            .getBackDocUploadProgress,
                                                        context: context,
                                                      ),
                                                    ),
                                              accountServices
                                                          .getDocBackUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/retry.json",
                                                        name: "Retry",
                                                        onTap: () {
                                                          accountServices
                                                              .pickBackDocImageFileWeb(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Container(),
                                            ],
                                          ),
                                  )
                                : Container(
                                    child: accountServices
                                                .getBackDocMediaPath ==
                                            null
                                        ? Provider.of<Buttons>(context,
                                                listen: false)
                                            .animationButton(
                                            path:
                                                "animations/identity_back.json",
                                            name: "ID Back",
                                            onTap: () {
                                              accountServices
                                                  .pickBackDocImageFile(
                                                      context);
                                            },
                                            context: context,
                                          )
                                        : Column(
                                            children: [
                                              SizedBox(
                                                height: 200.0,
                                                child: AspectRatio(
                                                  aspectRatio: 16.0 / 9.0,
                                                  child: ImageViewer(
                                                    child: Image(
                                                      image: FileImage(
                                                        accountServices
                                                            .getBackDocFile!,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 10.0),
                                              accountServices
                                                          .getDocBackUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/upload.json",
                                                        name: "Upload",
                                                        onTap: () {
                                                          accountServices
                                                              .uploadDocBack(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Padding(
                                                      padding: const EdgeInsets
                                                              .symmetric(
                                                          horizontal: 100.0),
                                                      child: Provider.of<
                                                                  BasicCommonWidgets>(
                                                              context,
                                                              listen: false)
                                                          .progressIndicator(
                                                        progress: accountServices
                                                            .getBackDocUploadProgress,
                                                        context: context,
                                                      ),
                                                    ),
                                              accountServices
                                                          .getDocBackUploading ==
                                                      false
                                                  ? Container(
                                                      child:
                                                          Provider.of<Buttons>(
                                                                  context,
                                                                  listen: false)
                                                              .animationButton(
                                                        path:
                                                            "animations/retry.json",
                                                        name: "Retry",
                                                        onTap: () {
                                                          accountServices
                                                              .pickBackDocImageFile(
                                                                  context);
                                                        },
                                                        context: context,
                                                      ),
                                                    )
                                                  : Container(),
                                            ],
                                          ),
                                  ),
                            const SizedBox(height: 20.0),
                            Container(
                              child:
                                  Provider.of<Buttons>(context, listen: false)
                                      .button2(
                                context: context,
                                onTap: () {
                                  accountServices.submitProfileAuthRequest(
                                    context: context,
                                    fullName: textFieldController
                                        .fullNameController.text
                                        .trim(),
                                  );
                                },
                                text: "Submit",
                              ),
                            ),
                            const SizedBox(height: 20.0),
                          ],
                        ),
                      ),
                    );
            }),
          ),
        );
      },
    );
  }

  profileVerificationWidget({required BuildContext context}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Column(
          children: [
            Text('Profile verification'),
          ],
        );
      },
    );
  }
}
