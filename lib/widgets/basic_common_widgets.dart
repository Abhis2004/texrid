import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/routes/route_constants.dart';
import 'package:texrid/widgets/buttons.dart';
import 'package:texrid/widgets/skeleton_loading.dart';
import '../theme/theme_services.dart';

class BasicCommonWidgets with ChangeNotifier {
  loadinganimation(context) {
    return Center(
      child: LoadingAnimationWidget.inkDrop(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          size: 40.0),
    );
  }

  texridLogo({required size, required BuildContext context}) {
    return Text(
      'teXrid',
      style: GoogleFonts.merriweather(
        color: Provider.of<ThemeServices>(context, listen: false).textColor,
        fontStyle: FontStyle.italic,
        fontWeight: FontWeight.w700,
        fontSize: size,
      ),
    );
  }

  poster(context) {
    return Center(
      child: Container(
        height: 600,
        width: 500,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12.0),
          image: const DecorationImage(
              image: AssetImage('assets/poster_image.png'), fit: BoxFit.fill),
        ),
      ),
    );
  }

  alertBox({required BuildContext context, required children}) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .backgroundColor,
          elevation: 10.0,
          contentPadding: EdgeInsets.zero,
          content: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
          ),
        );
      },
    );
  }

  transparentAlertBox({required BuildContext context, required children}) {
    return showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          elevation: 10.0,
          contentPadding: EdgeInsets.zero,
          content: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: children,
              ),
            ),
          ),
        );
      },
    );
  }

  profilePicWidget({
    required BuildContext context,
    required url,
    required double radius,
    required toProfile,
    required showButton,
    required authenticated,
    required verified,
  }) {
    // List<String> separatedText = [];
    // separatedText.addAll(url.toString().split('/'));
    return GestureDetector(
      onTap: () {
        transparentAlertBox(
          context: context,
          children: [
            // url.toString().contains('offine-default-avatars')
            //     ? CircleAvatar(
            //         radius: 100.0,
            //         backgroundColor:
            //             Provider.of<ThemeServices>(context, listen: false)
            //                 .backgroundColor,
            //         child: Lottie.asset(
            //           'animation_profile/${separatedText[1]}.json',
            //         ),
            //       )
            //     : 
                CircleAvatar(
                    radius: 100.0,
                    backgroundColor:
                        Provider.of<ThemeServices>(context, listen: false)
                            .backgroundColor,
                    backgroundImage: CachedNetworkImageProvider(url),
                  ),
            const SizedBox(
              height: 10.0,
            ),
            showButton == true
                ? Container(
                    child: Provider.of<Buttons>(context, listen: false).button2(
                      context: context,
                      onTap: toProfile,
                      text: "View profile",
                    ),
                  )
                : Container(),
          ],
        );
      },
      // child: url.toString().contains('offine-default-avatars')
      //     ? Stack(
      //         children: [
      //           CircleAvatar(
      //             radius: radius,
      //             backgroundColor:
      //                 Provider.of<ThemeServices>(context, listen: false)
      //                     .backgroundColor,
      //             child: Lottie.asset(
      //               'animation_profile/${separatedText[1]}.json',
      //             ),
      //           ),
      //           Positioned(
      //             bottom: 0,
      //             right: 0,
      //             child: authenticated == false && verified == false
      //                 ? Container()
      //                 : Container(
      //                     width: radius / 2,
      //                     height: radius / 2,
      //                     decoration: BoxDecoration(
      //                       color: Provider.of<ThemeServices>(context,
      //                               listen: false)
      //                           .backgroundColor,
      //                       shape: BoxShape.circle,
      //                     ),
      //                     child: Center(
      //                       child: verified == true
      //                           ? const Icon(
      //                               Icons.verified,
      //                               color: Colors.blue,
      //                               size: 17,
      //                             )
      //                           : authenticated == true
      //                               ? const Icon(
      //                                   Icons.check_circle,
      //                                   color: Colors.green,
      //                                   size: 17,
      //                                 )
      //                               : Container(),
      //                     ),
      //                   ),
      //           ),
      //         ],
      //       )
      //     :
          child: Stack(
              children: [
                CircleAvatar(
                  radius: radius,
                  backgroundColor:
                      Provider.of<ThemeServices>(context, listen: false)
                          .backgroundColor,
                  backgroundImage: CachedNetworkImageProvider(url),
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: authenticated == false && verified == false
                      ? Container()
                      : Container(
                          width: radius / 2,
                          height: radius / 2,
                          decoration: BoxDecoration(
                            color: Provider.of<ThemeServices>(context,
                                    listen: false)
                                .backgroundColor,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: verified == true
                                ? const Icon(
                                    Icons.verified,
                                    color: Colors.blue,
                                    size: 17,
                                  )
                                : authenticated == true
                                    ? const Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                        size: 17,
                                      )
                                    : Container(),
                          ),
                        ),
                ),
              ],
            ),
    );
  }

  profilePicWidgetWithoutImageView({
    required BuildContext context,
    required url,
    required double radius,
    required authenticated,
    required verified,
  }) {
    // List<String> separatedText = [];
    // separatedText.addAll(url.toString().split('/'));
    // return url.toString().contains('offine-default-avatars')
    //     ? Stack(
    //         children: [
    //           CircleAvatar(
    //             radius: radius,
    //             backgroundColor:
    //                 Provider.of<ThemeServices>(context, listen: false)
    //                     .backgroundColor,
    //             child: Lottie.asset(
    //               'animation_profile/${separatedText[1]}.json',
    //             ),
    //           ),
    //           Positioned(
    //             bottom: 0,
    //             right: 0,
    //             child: authenticated == false && verified == false
    //                 ? Container()
    //                 : Container(
    //                     width: radius / 2,
    //                     height: radius / 2,
    //                     decoration: BoxDecoration(
    //                       color:
    //                           Provider.of<ThemeServices>(context, listen: false)
    //                               .backgroundColor,
    //                       shape: BoxShape.circle,
    //                     ),
    //                     child: Center(
    //                       child: verified == true
    //                           ? const Icon(
    //                               Icons.verified,
    //                               color: Colors.blue,
    //                               size: 17,
    //                             )
    //                           : authenticated == true
    //                               ? const Icon(
    //                                   Icons.check_circle,
    //                                   color: Colors.green,
    //                                   size: 17,
    //                                 )
    //                               : Container(),
    //                     ),
    //                   ),
    //           ),
    //         ],
    //       )
    //     :
        return Stack(
            children: [
              CircleAvatar(
                radius: radius,
                backgroundColor:
                    Provider.of<ThemeServices>(context, listen: false)
                        .backgroundColor,
                backgroundImage: CachedNetworkImageProvider(url),
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: authenticated == false && verified == false
                    ? Container()
                    : Container(
                        width: radius / 2,
                        height: radius / 2,
                        decoration: BoxDecoration(
                          color:
                              Provider.of<ThemeServices>(context, listen: false)
                                  .backgroundColor,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: verified == true
                              ? const Icon(
                                  Icons.verified,
                                  color: Colors.blue,
                                  size: 17,
                                )
                              : authenticated == true
                                  ? const Icon(
                                      Icons.check_circle,
                                      color: Colors.green,
                                      size: 17,
                                    )
                                  : Container(),
                        ),
                      ),
              ),
            ],
          );
  }

  suggestionBox({required BuildContext context, required suggestionWidget}) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: 200.0,
      padding: const EdgeInsets.all(12.0),
      margin: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        border: Border.all(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
        ),
        color:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        borderRadius: BorderRadius.circular(8.0),
      ),
      child: suggestionWidget,
    );
  }

  profilePicWidgetWithoutImageViewAndBadge({
    required BuildContext context,
    required url,
    required double radius,
  }) {
    // List<String> separatedText = [];
    // separatedText.addAll(url.toString().split('/'));
    // return url.toString().contains('offine-default-avatars')
    //     ? CircleAvatar(
    //         radius: radius,
    //         backgroundColor: Provider.of<ThemeServices>(context, listen: false)
    //             .backgroundColor,
    //         child: Lottie.asset(
    //           'animation_profile/${separatedText[1]}.json',
    //         ),
    //       )
    //     : 
        return CircleAvatar(
            radius: radius,
            backgroundColor: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
            backgroundImage: CachedNetworkImageProvider(url),
          );
  }

  profileDetWidget({
    required BuildContext context,
    required userId,
    required trailing,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Provider.of<SkeletonLoading>(context, listen: false)
                  .profileDetLoading(context: context);
            }
            final username = snapshot.data!['username'];
            final name = snapshot.data!['name'];
            final profilePic = snapshot.data!['profilePic'];
            final authenticated = snapshot.data!['authenticated'];
            final verified = snapshot.data!['verified'];
            List<String> separatedText = [];
            separatedText.addAll(profilePic.toString().split('/'));

            // return Row(
            //   children: [
            //     profilePicWidget(
            //       context: context,
            //       url: profilePic,
            //       radius: 15,
            //       toProfile: () {
            // context.pushNamed(RouteConstants.profile, params: {
            //   'username': userName.toString().trim(),
            // });
            //       },
            //       showButton: false,
            //     ),
            //     const SizedBox(
            //       width: 5.0,
            //     ),
            //     GestureDetector(
            //       onTap: () {
            //         context.pushNamed(RouteConstants.profile, params: {
            //           'username': userName.toString().trim(),
            //         });
            //       },
            //       child: Text(
            //         userName,
            //         style: const TextStyle(
            //           fontSize: 16.0,
            //         ),
            //       ),
            //     ),
            //     Container(
            //       child: authenticated == false
            //           ? Container()
            //           : verified == false
            //               ? const Icon(
            //                   Icons.verified_user_rounded,
            //                   color: Colors.green,
            //                   size: 15,
            //                 )
            //               : const Icon(
            //                   Icons.verified,
            //                   color: Provider.of<ThemeServices>(context, listen: false).indicatorColor,
            //                   size: 15,
            //                 ),
            //     ),
            //   ],
            // );

            return ListTile(
              onTap: () {
                context.pushNamed(RouteConstants.profile, params: {
                  'username': username.toString().trim(),
                });
              },
              leading: profilePicWidget(
                context: context,
                url: profilePic,
                radius: 20.0,
                toProfile: () {},
                showButton: false,
                authenticated: authenticated,
                verified: verified,
              ),
              title: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 15.0,
                ),
              ),
              subtitle: Text(
                "@$username",
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15.0,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                ),
              ),
              trailing: trailing,
            );
          }),
    );
  }

  nothingHere({required message, required BuildContext context}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const SizedBox(
          height: 20.0,
        ),
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/nothing_here.json',
          ),
        ),
        Container(
          width: 450.0,
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Center(
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
                fontSize: 16.0,
              ),
            ),
          ),
        )
      ],
    );
  }

  errorScreen({required BuildContext context, required error}) {
    return Center(
      child: Column(
        children: [
          const SizedBox(
            height: 20.0,
          ),
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/error.json',
            ),
          ),
          Container(
            width: 450.0,
            padding: const EdgeInsets.all(8.0),
            // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
            child: Center(
              child: Text(
                error,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  successScreen({required BuildContext context, required text}) {
    return Center(
      child: Column(
        children: [
          const SizedBox(
            height: 20.0,
          ),
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/success.json',
              repeat: false,
            ),
          ),
          Container(
            width: 450.0,
            padding: const EdgeInsets.all(8.0),
            // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  signInToaccessScreen({required BuildContext context, required onSingIn}) {
    return Center(
      child: Column(
        children: [
          const SizedBox(
            height: 20.0,
          ),
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/error.json',
            ),
          ),
          Container(
            width: 450.0,
            padding: const EdgeInsets.all(8.0),
            // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
            child: Center(
              child: Text(
                "Can't access this page!",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
              ),
            ),
          ),
          Container(
            child: Provider.of<Buttons>(context, listen: false)
                .button2WithColor(
                    context: context,
                    onTap: onSingIn,
                    text: "Sign In",
                    color: Provider.of<ThemeServices>(context, listen: false)
                        .indicatorColor),
          ),
        ],
      ),
    );
  }

  errorAlert({required BuildContext context, required error}) {
    return alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/error.json',
          ),
        ),
        Container(
          width: 450.0,
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Center(
            child: Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
          ),
        )
      ],
    );
  }

  Stack progressIndicator({
    required BuildContext context,
    required double progress,
  }) {
    return Stack(
      alignment: Alignment.center,
      children: [
        LinearProgressIndicator(
          minHeight: 20.0,
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          backgroundColor: Provider.of<ThemeServices>(context, listen: false)
              .backgroundColor,
          value: progress,
        ),
        Text(
          '${(progress * 100).toStringAsFixed(2)}%',
          style: TextStyle(
            fontSize: 16.0,
            fontWeight: FontWeight.bold,
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
        ),
      ],
    );
  }

  successAlert({required BuildContext context, required text}) {
    return alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/success.json',
            repeat: false,
          ),
        ),
        Container(
          width: 450.0,
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
          ),
        )
      ],
    );
  }

  alert({
    required BuildContext context,
    required text,
    required onTap,
    required buttonName,
  }) {
    return alertBox(
      context: context,
      children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/alert.json',
          ),
        ),
        Container(
          width: 450.0,
          padding: const EdgeInsets.all(8.0),
          child: Center(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          child: Provider.of<Buttons>(context, listen: false)
              .button2(context: context, onTap: onTap, text: buttonName),
        ),
      ],
    );
  }

  alertScreen({required BuildContext context, required text}) {
    return Center(
      child: Column(
        children: [
          const SizedBox(
            height: 20.0,
          ),
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/alert.json',
            ),
          ),
          Container(
            width: 450.0,
            padding: const EdgeInsets.all(8.0),
            // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
            child: Center(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
              ),
            ),
          )
        ],
      ),
    );
  }

  // avatarConfirmationWidget({required BuildContext context, required index}) {
  //   return alertBox(context: context, children: [
  //     CircleAvatar(
  //       radius: 110.0,
  //       backgroundColor:
  //           Provider.of<ThemeServices>(context, listen: false).backgroundColor,
  //       child: Lottie.asset(
  //         'animation_profile/p$index.json',
  //       ),
  //     ),
  //     const SizedBox(height: 10.0),
  //     Container(
  //       child: Provider.of<Buttons>(context, listen: false).button2(
  //         context: context,
  //         onTap: () {
  //           Provider.of<BasicCommonServices>(context, listen: false)
  //               .setAvatarProfilePic(context: context, index: index);
  //         },
  //         text: "Confirm",
  //       ),
  //     ),
  //   ]);
  // }

  // avatarCircleAvatar({required BuildContext context, required index}) {
  //   return GestureDetector(
  //     onTap: () {
  //       Navigator.pop(context);
  //       avatarConfirmationWidget(context: context, index: index);
  //     },
  //     child: MouseRegion(
  //       cursor: SystemMouseCursors.click,
  //       child: CircleAvatar(
  //         radius: 45.0,
  //         backgroundColor: Provider.of<ThemeServices>(context, listen: false)
  //             .backgroundColor,
  //         child: Lottie.asset(
  //           'animation_profile/p$index.json',
  //         ),
  //       ),
  //     ),
  //   );
  // }

  // avatarSelection({required BuildContext context}) {
  //   return alertBox(
  //     context: context,
  //     children: [
  //       Text(
  //         "Select your avatar",
  //         textAlign: TextAlign.center,
  //         style: GoogleFonts.merriweather(
  //           color: Provider.of<ThemeServices>(context, listen: false).textColor,
  //           fontStyle: FontStyle.italic,
  //           fontWeight: FontWeight.w700,
  //           fontSize: 25.0,
  //         ),
  //       ),
  //       const SizedBox(
  //         height: 10.0,
  //       ),
  //       Container(
  //         height: 200.0,
  //         child: SingleChildScrollView(
  //           child: Column(
  //             children: [
  //               Row(
  //                 children: [
  //                   avatarCircleAvatar(context: context, index: 1),
  //                   avatarCircleAvatar(context: context, index: 2),
  //                   avatarCircleAvatar(context: context, index: 3),
  //                 ],
  //               ),
  //               Row(
  //                 children: [
  //                   avatarCircleAvatar(context: context, index: 4),
  //                   avatarCircleAvatar(context: context, index: 5),
  //                   avatarCircleAvatar(context: context, index: 6),
  //                 ],
  //               ),
  //               Row(
  //                 children: [
  //                   avatarCircleAvatar(context: context, index: 7),
  //                   avatarCircleAvatar(context: context, index: 8),
  //                   avatarCircleAvatar(context: context, index: 9),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  testAnimation(context) {
    return Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
      context: context,
      children: [
        Container(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            textAlign: TextAlign.center,
            "Test!",
            style: TextStyle(
              fontWeight: FontWeight.w900,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
              fontSize: 25.0,
            ),
          ),
        ),
        // const SizedBox(height: 20.0),
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/report.json',
          ),
        ),
        // const SizedBox(height: 20.0),
        Container(
          padding: const EdgeInsets.all(8.0),
          // decoration: BoxDecoration(borderRadius: BorderRadius.circular(12.0)),
          child: Column(
            children: [
              Text(
                textAlign: TextAlign.center,
                "Test",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 16.0,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  
}
