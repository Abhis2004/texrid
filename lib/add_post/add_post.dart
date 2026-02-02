import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:texrid/add_post/add_post_services.dart';
import 'package:texrid/add_post/add_post_widgets.dart';
import 'package:texrid/authentication/auth_services.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/services/responsive_layout.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';
import '../text_field/special_text_fields.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';

class AddPost extends StatefulWidget {
  const AddPost({Key? key}) : super(key: key);

  @override
  _AddPostState createState() => _AddPostState();
}

class _AddPostState extends State<AddPost> {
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
                mobileBody: mobileBody(), desktopBody: desktopBody());
      },
    );
  }

  mobileBody() {
    return Scaffold(
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        title: Text(
          'Express yourself!',
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
            fontSize: 25.0,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: body(),
    );
  }

  body() {
    return Consumer3<AddPostWidgets, SpecialTextFields, AddPostServices>(
        builder: (context, addPostWidgets, specialTextFields, addPostServices, _) {
      return SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 20.0),
            if (addPostServices.getMediaPicked == false)
              Provider.of<Buttons>(context, listen: false).animationButton(
                path: "animations/media.json",
                name: "Browse from device",
                onTap: () {
                  if (kIsWeb) {
                    addPostServices.pickMediaFileWeb(context: context);
                  } else {
                    addPostServices.pickMediaFile(context: context);
                  }
                },
                context: context,
              ),
            // Row(
            //   children: [
            //     IconButton(
            //       onPressed: () {
            //         if (kIsWeb) {
            //           // addPostServices.pickImageFileWeb(context);
            //           addPostServices.pickMediaFileWeb(context: context);
            //         } else {
            //           // addPostServices.pickImageFile(context);
            //         }
            //       },
            //       icon: Icon(
            //         Icons.image,
            //         size: 30.0,
            //         color: Provider.of<ThemeServices>(context, listen: false)
            //             .textColor,
            //       ),
            //     ),
            //     IconButton(
            //       onPressed: () {
            //         if (kIsWeb) {
            //           // addPostServices.pickVideoFileWeb(context);

            //         } else {
            //           // addPostServices.pickVideoFile(context);
            //         }
            //       },
            //       icon: Icon(
            //         Icons.video_camera_back,
            //         size: 30.0,
            //         color: Provider.of<ThemeServices>(context, listen: false)
            //             .textColor,
            //       ),
            //     ),
            //     // Container(
            //     //   child: Provider.of<Buttons>(context, listen: false)
            //     //       .animationIconButton(
            //     //           path: "animations/image.json",
            //     //           size: 30.0,
            //     //           onTap: () {
            //     // if (kIsWeb) {
            //     //   addPostServices.pickImageFileWeb(context);
            //     // }
            //     //           }),
            //     // ),
            //     // Container(
            //     //   child: Provider.of<Buttons>(context, listen: false)
            //     //       .animationIconButton(
            //     //           path: "animations/video.json",
            //     //           size: 30.0,
            //     //           onTap: () {}),
            //     // ),
            //   ],
            // ),
            const SizedBox(height: 20.0),
            Container(
              child: addPostWidgets.textFieldWidget(
                  context: context,
                  suffixIcon: IconButton(
                    onPressed: () {
                      addPostServices.showEmoji();
                    },
                    icon: Icon(
                      addPostServices.getShowingEmoji == true
                          ? Icons.emoji_emotions
                          : Icons.emoji_emotions_outlined,
                      color: Provider.of<ThemeServices>(context, listen: false)
                          .textColor,
                    ),
                  )),
            ),
            addPostServices.getShowingEmoji == true
                ? addPostWidgets.emojiSuggestionWidget(context: context)
                : specialTextFields.getShowMentionSuggestions == true
                    ?
                    //textFields.isItHashtag == false ?
                    Container(
                        child: addPostWidgets.profileSuggestionWidget(
                            context: context),
                      )
                    // : Container(
                    //     child: addPostWidgets.hashTagSuggestionWidget(
                    //         context: context),
                    //   )
                    : Container(),
            addPostServices.getMediaPicked == false
                ? Container()
                : addPostWidgets.mediaDisplay(context: context),
            // addPostServices.getMediaType == "image"
            //     ? Container(
            //         child: addPostWidgets.imageDisplay(context: context),
            //       )
            //     : addPostServices.getMediaType == "video"
            //         ? Container(
            //             child:
            //                 addPostWidgets.videoDisplay(context: context),
            //           )
            //         : Container(),
            addPostWidgets.bottomBody(context: context),
          ],
        ),
      );
    });
  }

  desktopBody() {
    return Scaffold(
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).appBarColor,
        title: Text(
          'Express yourself!',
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
}
