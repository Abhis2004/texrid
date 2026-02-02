import 'package:carousel_slider/carousel_slider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:emoji_picker_flutter/emoji_picker_flutter.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/add_post/add_post_services.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import '../profile/profile_widgets.dart';
import '../text_field/special_text_fields.dart';
import '../text_field/text_field_editor_constants.dart';
import '../theme/theme_services.dart';
import '../video_player/video_player.dart';
import '../widgets/buttons.dart';
import '../widgets/image_viewer.dart';

class AddPostWidgets with ChangeNotifier {
  final textFieldConstant = TextFieldEditorConstant();

  textFieldWidget({required BuildContext context, required suffixIcon}) {
    return Provider.of<SpecialTextFields>(context, listen: false)
        .addPostTextField(
      context: context,
      controller: textFieldConstant.addPostController,
      suffixIcon: suffixIcon,
    );
  }

  emojiSuggestionWidget({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .suggestionBox(
      context: context,
      suggestionWidget: Container(
        child: EmojiPicker(
          textEditingController: textFieldConstant.addPostController,
          config: Config(
            emojiTextStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            indicatorColor: Provider.of<ThemeServices>(context, listen: false)
                .indicatorColor,
            iconColor:
                Provider.of<ThemeServices>(context, listen: false).textColor,
            bgColor: Provider.of<ThemeServices>(context, listen: false)
                .backgroundColor,
            backspaceColor:
                Provider.of<ThemeServices>(context, listen: false).textColor,
            columns: 7,
            emojiSizeMax: 32,
          ),
        ),
      ),
    );
  }

  profileSuggestionWidget({required BuildContext context}) {
    return Provider.of<BasicCommonWidgets>(context, listen: false)
        .suggestionBox(
      context: context,
      suggestionWidget:
          Consumer<SpecialTextFields>(builder: (context, specialTextFields, _) {
        return specialTextFields.getProfilesSnapshotData == null
            ? Center(
                child: Provider.of<BasicCommonWidgets>(context, listen: false)
                    .loadinganimation(context),
              )
            : Expanded(
                child: ListView(
                  children: specialTextFields.getProfilesSnapshotData!.docs
                      .map((DocumentSnapshot document) {
                    Map<String, dynamic> data =
                        document.data()! as Map<String, dynamic>;
                    return Provider.of<ProfileWidgets>(context, listen: false)
                        .recommendedProfile(
                      context: context,
                      url: data["profilePic"],
                      name: data["name"],
                      username: data["username"],
                      authenticated: data["authenticated"],
                      verified: data["verified"],
                      toProfile: () {
                        List<String> words =
                            textFieldConstant.addPostController.text.split(' ');
                        words.removeLast();
                        textFieldConstant.addPostController.text =
                            words.join(' ');
                        textFieldConstant.addPostController.text +=
                            " @${data["username"]} ";
                      },
                    ) as Widget;
                  }).toList(),
                ),
              );
      }),
    );
  }

  // hashTagSuggestionWidget({required BuildContext context}) {
  //   return Provider.of<BasicCommonWidgets>(context, listen: false)
  //       .suggestionBox(
  //     context: context,
  //     suggestionWidget:
  //         // Provider.of<TextFields>(context, listen: false)
  //         //             .getHashtagSnapshotData ==
  //         //         null
  //         //     ? Center(
  //         //         child: Provider.of<BasicCommonWidgets>(context, listen: false)
  //         //             .loadinganimation(context),
  //         //       )
  //         //     :
  //         Container(),
  //   );
  // }

  mediaDisplay({required BuildContext context}) {
    int showIndex = 1;
    return StatefulBuilder(builder: (ctx, setState) {
      return Consumer<AddPostServices>(builder: (context, addPostServices, _) {
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              kIsWeb
                  ? Container(
                      child: addPostServices.getMediaFileBytes.length > 1
                          ? CarouselSlider.builder(
                              itemCount:
                                  addPostServices.getMediaFileBytes.length,
                              itemBuilder: (context, index, realIndex) {
                                return Center(
                                  child: Stack(
                                    children: [
                                      ['.mp4', '.mov', '.avi', '.mkv'].contains(
                                              addPostServices
                                                  .mediaextensionList[index])
                                          ? VideoPlayerView(
                                              dataSourceType:
                                                  DataSource.uint8List,
                                              uint8List: addPostServices
                                                  .getMediaFileBytes[index],
                                              url: "",
                                            )
                                          : [
                                              '.jpg',
                                              '.jpeg',
                                              '.png'
                                            ].contains(addPostServices
                                                  .mediaextensionList[index])
                                              ? ImageViewer(
                                                  child: Image(
                                                      image: MemoryImage(
                                                          addPostServices
                                                                  .getMediaFileBytes[
                                                              index])),
                                                )
                                              : Container(),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Provider.of<ThemeServices>(
                                                    context,
                                                    listen: false)
                                                .indicatorColor,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "$showIndex/${addPostServices.getMediaFileBytes.length}",
                                              style: TextStyle(
                                                color:
                                                    Provider.of<ThemeServices>(
                                                            context,
                                                            listen: false)
                                                        .textColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              options: CarouselOptions(
                                  viewportFraction: 1.0,
                                  height: 400.0,
                                  onPageChanged: (index, reason) {
                                    setState(() {
                                      showIndex = ++index;
                                    });
                                  }),
                            )
                          : Center(
                              child: Container(
                                constraints:
                                    const BoxConstraints(maxHeight: 400.0),
                                child: [
                                  '.mp4',
                                  '.mov',
                                  '.avi',
                                  '.mkv'
                                ].contains(
                                        addPostServices.mediaextensionList[0])
                                    ? VideoPlayerView(
                                        dataSourceType: DataSource.uint8List,
                                        uint8List: addPostServices
                                            .getMediaFileBytes[0],
                                        url: "",
                                      )
                                    : ['.jpg', '.jpeg', '.png'].contains(
                                            addPostServices
                                                .mediaextensionList[0])
                                        ? ImageViewer(
                                            child: Image(
                                                image: MemoryImage(
                                                    addPostServices
                                                        .getMediaFileBytes[0])),
                                          )
                                        : Container(),
                              ),
                            ),
                    )
                  : Container(
                      child: addPostServices.getMediaFiles.length > 1
                          ? CarouselSlider.builder(
                              itemCount: addPostServices.getMediaFiles.length,
                              itemBuilder: (context, index, realIndex) {
                                return Center(
                                  child: Stack(
                                    children: [
                                      ['.mp4', '.mov', '.avi', '.mkv'].contains(
                                              addPostServices
                                                  .mediaextensionList[index])
                                          ? VideoPlayerView(
                                              dataSourceType: DataSource.file,
                                              filePath: addPostServices
                                                  .getMediaPath[index],
                                              url: '',
                                            )
                                          : [
                                              '.jpg',
                                              '.jpeg',
                                              '.png'
                                            ].contains(addPostServices
                                                  .mediaextensionList[index])
                                              ? ImageViewer(
                                                  child: Image(
                                                      image: FileImage(
                                                          addPostServices
                                                                  .getMediaFiles[
                                                              index])),
                                                )
                                              : Container(),
                                      Positioned(
                                        right: 0,
                                        top: 0,
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Provider.of<ThemeServices>(
                                                    context,
                                                    listen: false)
                                                .indicatorColor,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: Text(
                                              "$showIndex/${addPostServices.getMediaFiles.length}",
                                              style: TextStyle(
                                                color:
                                                    Provider.of<ThemeServices>(
                                                            context,
                                                            listen: false)
                                                        .textColor,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              options: CarouselOptions(
                                  viewportFraction: 1.0,
                                  height: 400.0,
                                  onPageChanged: (index, reason) {
                                    setState(() {
                                      showIndex = ++index;
                                    });
                                  }),
                            )
                          : Center(
                              child: Container(
                                constraints:
                                    const BoxConstraints(maxHeight: 400.0),
                                child: [
                                  '.mp4',
                                  '.mov',
                                  '.avi',
                                  '.mkv'
                                ].contains(
                                        addPostServices.mediaextensionList[0])
                                    ? VideoPlayerView(
                                        dataSourceType: DataSource.file,
                                        filePath:
                                            addPostServices.getMediaPath[0],
                                        url: '',
                                      )
                                    : ['.jpg', '.jpeg', '.png'].contains(
                                            addPostServices
                                                .mediaextensionList[0])
                                        ? ImageViewer(
                                            child: Image(
                                                image: FileImage(addPostServices
                                                    .getMediaFiles[0])),
                                          )
                                        : Container(),
                              ),
                            ),
                    ),
              const SizedBox(height: 10.0),
              addPostServices.getMediaUploading == false
                  ? Container(
                      child: Provider.of<Buttons>(context, listen: false)
                          .animationButton(
                        path: "animations/upload.json",
                        name: "Upload",
                        onTap: () {
                          if (kIsWeb) {
                            addPostServices.uploadMediaFilesToStorageWeb(
                                context: context);
                          } else {
                            addPostServices.uploadMediaFilesToStorage(
                                context: context);
                          }
                        },
                        context: context,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 100.0),
                      child: Provider.of<BasicCommonWidgets>(context,
                              listen: false)
                          .progressIndicator(
                        progress: addPostServices.getUploadProgress,
                        context: context,
                      ),
                    ),
              addPostServices.getMediaUploading == false
                  ? Container(
                      child: Provider.of<Buttons>(context, listen: false)
                          .animationButton(
                        path: "animations/cancel.json",
                        name: "Cancel",
                        onTap: () {
                          addPostServices.clear();
                        },
                        context: context,
                      ),
                    )
                  : Text(
                      kIsWeb
                          ? addPostServices.uploadedFiles !=
                                  addPostServices.mediaFileBytes.length
                              ? "Uploading: ${addPostServices.uploadedFiles} of ${addPostServices.mediaFileBytes.length}"
                              : "Uploaded!"
                          : addPostServices.uploadedFiles !=
                                  addPostServices.mediaFiles.length
                              ? "Uploading: ${addPostServices.uploadedFiles} of ${addPostServices.mediaFiles.length}"
                              : "Uploaded!",
                      style: TextStyle(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .textColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ],
          ),
        );
      });
    });
  }

  // imageDisplay({required BuildContext context}) {
  //   int activeIndex = 0;
  //   return StatefulBuilder(builder: (ctx, setState) {
  //     return Consumer<AddPostServices>(builder: (context, addPostServices, _) {
  //       return Padding(
  //         padding: const EdgeInsets.all(8.0),
  //         child: Column(
  //           children: [
  //             MouseRegion(
  //               cursor: SystemMouseCursors.click,
  //               child: kIsWeb
  //                   ? Container(
  //                       padding: const EdgeInsets.all(8.0),
  //                       decoration: BoxDecoration(
  //                         border: Border.all(
  //                             width: 2.0,
  //                             color: Provider.of<ThemeServices>(context,
  //                                     listen: false)
  //                                 .indicatorColor),
  //                         borderRadius: BorderRadius.circular(12.0),
  //                       ),
  //                       width: MediaQuery.of(context).size.width * 0.9,
  //                       child: addPostServices.getMediaFileBytes.length > 1
  //                           ? Column(
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 CarouselSlider.builder(
  //                                   itemCount: addPostServices
  //                                       .getMediaFileBytes.length,
  //                                   itemBuilder: (context, index, realIndex) {
  //                                     final image = addPostServices
  //                                         .getMediaFileBytes[index];
  //                                     return ImageViewer(
  //                                       child: Image(image: MemoryImage(image)),
  //                                     );
  //                                   },
  //                                   options: CarouselOptions(
  //                                       //   height: 400,
  //                                       onPageChanged: (index, reason) {
  //                                     setState(() {
  //                                       activeIndex = index;
  //                                     });
  //                                   }),
  //                                 ),
  //                                 const SizedBox(height: 5.0),
  //                                 AnimatedSmoothIndicator(
  //                                   effect: ExpandingDotsEffect(
  //                                     dotWidth: 5.0,
  //                                     activeDotColor:
  //                                         Provider.of<ThemeServices>(context,
  //                                                 listen: false)
  //                                             .indicatorColor,
  //                                   ),
  //                                   activeIndex: activeIndex,
  //                                   count: addPostServices
  //                                       .getMediaFileBytes.length,
  //                                 ),
  //                                 const SizedBox(height: 5.0),
  //                               ],
  //                             )
  // : ImageViewer(
  //     child: Image(
  //         //    height: 400.0,
  //         image: MemoryImage(
  //             addPostServices.getMediaFileBytes[0])),
  //   ),
  //                     )
  //                   : Container(
  //                       padding: const EdgeInsets.all(8.0),
  //                       decoration: BoxDecoration(
  //                         border: Border.all(
  //                             width: 2.0,
  //                             color: Provider.of<ThemeServices>(context,
  //                                     listen: false)
  //                                 .indicatorColor),
  //                         borderRadius: BorderRadius.circular(12.0),
  //                       ),
  //                       width: MediaQuery.of(context).size.width * 0.9,
  //                       child: addPostServices.getMediaFiles.length > 1
  //                           ? Column(
  //                               mainAxisAlignment: MainAxisAlignment.center,
  //                               children: [
  //                                 CarouselSlider.builder(
  //                                   itemCount:
  //                                       addPostServices.getMediaFiles.length,
  //                                   itemBuilder: (context, index, realIndex) {
  //                                     final image =
  //                                         addPostServices.getMediaFiles[index];
  //                                     return ImageViewer(
  //                                       child: Image(image: FileImage(image)),
  //                                     );
  //                                   },
  //                                   options: CarouselOptions(
  //                                       //   height: 400,
  //                                       onPageChanged: (index, reason) {
  //                                     setState(() {
  //                                       activeIndex = index;
  //                                     });
  //                                   }),
  //                                 ),
  //                                 const SizedBox(height: 5.0),
  //                                 AnimatedSmoothIndicator(
  //                                   effect: ExpandingDotsEffect(
  //                                     dotWidth: 5.0,
  //                                     activeDotColor:
  //                                         Provider.of<ThemeServices>(context,
  //                                                 listen: false)
  //                                             .indicatorColor,
  //                                   ),
  //                                   activeIndex: activeIndex,
  //                                   count: addPostServices.getMediaFiles.length,
  //                                 ),
  //                                 const SizedBox(height: 5.0),
  //                               ],
  //                             )
  //                           : ImageViewer(
  //                               child: Image(
  //                                   //    height: 400.0,
  //                                   image: FileImage(
  //                                       addPostServices.getMediaFiles[0])),
  //                             ),
  //                     ),
  //             ),
  //             const SizedBox(height: 10.0),
  //             addPostServices.getMediaUploading == false
  //                 ? Container(
  //                     child: Provider.of<Buttons>(context, listen: false)
  //                         .animationButton(
  //                       path: "animations/upload.json",
  //                       name: "Upload",
  //                       onTap: () {
  //                         if (kIsWeb) {
  //                           addPostServices.uploadMediaFilesToStorageWeb(
  //                               context: context);
  //                         } else {
  //                           addPostServices.uploadMediaFilesToStorage(
  //                               context: context);
  //                         }
  //                       },
  //                       context: context,
  //                     ),
  //                   )
  //                 : Padding(
  //                     padding: const EdgeInsets.symmetric(horizontal: 100.0),
  //                     child: Provider.of<BasicCommonWidgets>(context,
  //                             listen: false)
  //                         .progressIndicator(
  //                       progress: addPostServices.getUploadProgress,
  //                       context: context,
  //                     ),
  //                   ),
  //             addPostServices.getMediaUploading == false
  //                 ? Container(
  //                     child: Provider.of<Buttons>(context, listen: false)
  //                         .animationButton(
  //                       path: "animations/cancel.json",
  //                       name: "Cancel",
  //                       onTap: () {
  //                         addPostServices.clear();
  //                       },
  //                       context: context,
  //                     ),
  //                   )
  //                 : Text(
  //                     kIsWeb
  //                         ? addPostServices.uploadedFiles !=
  //                                 addPostServices.mediaFileBytes.length
  //                             ? "Uploading: ${addPostServices.uploadedFiles} of ${addPostServices.mediaFileBytes.length}"
  //                             : "Uploaded!"
  //                         : addPostServices.uploadedFiles !=
  //                                 addPostServices.mediaFiles.length
  //                             ? "Uploading: ${addPostServices.uploadedFiles} of ${addPostServices.mediaFiles.length}"
  //                             : "Uploaded!",
  //                     style: TextStyle(
  //                       color:
  //                           Provider.of<ThemeServices>(context, listen: false)
  //                               .textColor,
  //                       fontWeight: FontWeight.w700,
  //                     ),
  //                   ),
  //           ],
  //         ),
  //       );
  //     });
  //   });
  // }

  // videoDisplay({required BuildContext context}) {
  //   int showIndex = 1;
  //   return StatefulBuilder(builder: (ctx, setState) {
  //     return Consumer<AddPostServices>(builder: (context, addPostServices, _) {
  //       return Padding(
  //         padding: const EdgeInsets.all(8.0),
  //         child: Column(
  //           children: [
  //             kIsWeb
  //                 ? Container(
  //                     padding: const EdgeInsets.all(8.0),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(
  //                           width: 2.0,
  //                           color: Provider.of<ThemeServices>(context,
  //                                   listen: false)
  //                               .indicatorColor),
  //                       borderRadius: BorderRadius.circular(12.0),
  //                     ),
  //                     child: addPostServices.getMediaFileBytes.length > 1
  // ? CarouselSlider.builder(
  //     itemCount:
  //         addPostServices.getMediaFileBytes.length,
  //     itemBuilder: (context, index, realIndex) {
  //       return Center(
  //         child: Stack(
  //           children: [
  //             VideoPlayerView(
  //               dataSourceType: DataSource.uint8List,
  //               uint8List: addPostServices
  //                   .getMediaFileBytes[index],
  //               url: "",
  //             ),
  //             Positioned(
  //               right: 0,
  //               top: 0,
  //               child: Container(
  //                 decoration: BoxDecoration(
  //                   color: Provider.of<ThemeServices>(
  //                           context,
  //                           listen: false)
  //                       .indicatorColor,
  //                   borderRadius:
  //                       BorderRadius.circular(12.0),
  //                 ),
  //                 child: Padding(
  //                   padding: const EdgeInsets.all(8.0),
  //                   child: Text(
  //                     "$showIndex/${addPostServices.getMediaFileBytes.length}",
  //                     style: TextStyle(
  //                       color:
  //                           Provider.of<ThemeServices>(
  //                                   context,
  //                                   listen: false)
  //                               .textColor,
  //                     ),
  //                   ),
  //                 ),
  //               ),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //     options: CarouselOptions(
  //         viewportFraction: 1.0,
  //         height: 400.0,
  //         onPageChanged: (index, reason) {
  //           setState(() {
  //             showIndex = ++index;
  //           });
  //         }),
  //   )
  // : Center(
  //     child: Container(
  //       constraints:
  //           const BoxConstraints(maxHeight: 400.0),
  //       child: VideoPlayerView(
  //         dataSourceType: DataSource.uint8List,
  //         uint8List:
  //             addPostServices.getMediaFileBytes[0],
  //         url: "",
  //       ),
  //     ),
  //   ),
  // )
  //                 : Container(
  //                     constraints: const BoxConstraints(
  //                       maxHeight: 400.0,
  //                     ),
  //                     padding: const EdgeInsets.all(8.0),
  //                     decoration: BoxDecoration(
  //                       border: Border.all(
  //                           width: 2.0,
  //                           color: Provider.of<ThemeServices>(context,
  //                                   listen: false)
  //                               .indicatorColor),
  //                       borderRadius: BorderRadius.circular(12.0),
  //                     ),
  //                     child: addPostServices.getMediaFiles.length > 1
  //                         ? CarouselSlider.builder(
  //                             itemCount: addPostServices.getMediaFiles.length,
  //                             itemBuilder: (context, index, realIndex) {
  //                               return Center(
  //                                 child: Stack(
  //                                   children: [
  // VideoPlayerView(
  //   dataSourceType: DataSource.file,
  //   filePath:
  //       addPostServices.getMediaPath[index],
  //   url: '',
  // ),
  //                                     Positioned(
  //                                       right: 0,
  //                                       top: 0,
  //                                       child: Container(
  //                                         decoration: BoxDecoration(
  //                                           color: Provider.of<ThemeServices>(
  //                                                   context,
  //                                                   listen: false)
  //                                               .indicatorColor,
  //                                           borderRadius:
  //                                               BorderRadius.circular(12.0),
  //                                         ),
  //                                         child: Padding(
  //                                           padding: const EdgeInsets.all(8.0),
  //                                           child: Text(
  //                                             "$showIndex/${addPostServices.getMediaFiles.length}",
  //                                             style: TextStyle(
  //                                               color:
  //                                                   Provider.of<ThemeServices>(
  //                                                           context,
  //                                                           listen: false)
  //                                                       .textColor,
  //                                             ),
  //                                           ),
  //                                         ),
  //                                       ),
  //                                     ),
  //                                   ],
  //                                 ),
  //                               );
  //                             },
  //                             options: CarouselOptions(
  //                                 viewportFraction: 1.0,
  //                                 height: 400.0,
  //                                 onPageChanged: (index, reason) {
  //                                   setState(() {
  //                                     showIndex = ++index;
  //                                   });
  //                                 }),
  //                           )
  //                         : Center(
  //                             child: Container(
  //                               constraints:
  //                                   const BoxConstraints(maxHeight: 400.0),
  //                               child: VideoPlayerView(
  //                                 dataSourceType: DataSource.file,
  //                                 filePath: addPostServices.getMediaPath[0]
  //                                     .toString(),
  //                                 url: '',
  //                               ),
  //                             ),
  //                           ),
  //                   ),
  //             const SizedBox(height: 10.0),
  //             addPostServices.getMediaUploading == false
  //                 ? Container(
  //                     child: Provider.of<Buttons>(context, listen: false)
  //                         .animationButton(
  //                       path: "animations/upload.json",
  //                       name: "Upload",
  //                       onTap: () {
  //                         if (kIsWeb) {
  //                           addPostServices.uploadMediaFilesToStorageWeb(
  //                               context: context);
  //                         } else {
  //                           addPostServices.uploadMediaFilesToStorage(
  //                               context: context);
  //                         }
  //                       },
  //                       context: context,
  //                     ),
  //                   )
  //                 : Padding(
  //                     padding: const EdgeInsets.symmetric(horizontal: 100.0),
  //                     child: Provider.of<BasicCommonWidgets>(context,
  //                             listen: false)
  //                         .progressIndicator(
  //                       progress: addPostServices.getUploadProgress,
  //                       context: context,
  //                     ),
  //                   ),
  //             addPostServices.getMediaUploading == false
  //                 ? Container(
  //                     child: Provider.of<Buttons>(context, listen: false)
  //                         .animationButton(
  //                       path: "animations/cancel.json",
  //                       name: "Cancel",
  //                       onTap: () {
  //                         addPostServices.clear();
  //                       },
  //                       context: context,
  //                     ),
  //                   )
  //                 : Text(
  //                     kIsWeb
  //                         ? addPostServices.uploadedFiles !=
  //                                 addPostServices.mediaFileBytes.length
  //                             ? "Uploading: ${addPostServices.uploadedFiles} of ${addPostServices.mediaFileBytes.length}"
  //                             : "Uploaded!"
  //                         : addPostServices.uploadedFiles !=
  //                                 addPostServices.mediaFiles.length
  //                             ? "Uploading: ${addPostServices.uploadedFiles} of ${addPostServices.mediaFiles.length}"
  //                             : "Uploaded!",
  //                     style: TextStyle(
  //                       color:
  //                           Provider.of<ThemeServices>(context, listen: false)
  //                               .textColor,
  //                       fontWeight: FontWeight.w700,
  //                     ),
  //                   ),
  //           ],
  //         ),
  //       );
  //     });
  //   });
  // }

  bottomBody({required BuildContext context}) {
    return Column(
      children: [
        const SizedBox(height: 30.0),
        Container(
          child: Provider.of<Buttons>(context, listen: false).button2(
              context: context,
              onTap: () async {
                await Provider.of<AddPostServices>(context, listen: false)
                    .share(
                  text: textFieldConstant.addPostController.text,
                  context: context,
                );
                if (Provider.of<AddPostServices>(context, listen: false)
                        .getShareSucessfull ==
                    true) {
                  textFieldConstant.addPostController.clear();
                }
              },
              text: "Share"),
        ),
        const SizedBox(height: 100.0),
      ],
    );
  }
}
