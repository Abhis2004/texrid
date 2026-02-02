import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:detectable_text_field/detector/sample_regular_expressions.dart';
import 'package:detectable_text_field/widgets/detectable_text_field.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../theme/theme_services.dart';

class SpecialTextFields with ChangeNotifier {
  bool showMentionSuggestions = false;
  bool get getShowMentionSuggestions => showMentionSuggestions;

  // bool isItHashtag = false;
  // bool get getIsItHashtag => isItHashtag;

  //final List<DocumentSnapshot> results = [];

  QuerySnapshot? profilesSnapshotData;
  QuerySnapshot? get getProfilesSnapshotData => profilesSnapshotData;

  addPostTextField({
    required BuildContext context,
    required controller,
    required suffixIcon,
  }) {
    return Container(
      constraints: const BoxConstraints(
        maxHeight: 200.0,
      ),
      padding: const EdgeInsets.all(8.0),
      child: Form(
        child: DetectableTextField(
          onDetectionTyped: (text) {
            if (text.contains("@")) {
        
             // String uName = text.replaceAll('@', '');
            //  // isItHashtag = false;
              // FirebaseFirestore.instance
              //     .collection('users')
              //     .where('username',
              //         isGreaterThanOrEqualTo:
              //             uName.toString().toLowerCase().trim())
              //     .limit(10)
              //     .get()
              //     .then((value) {
              //   profilesSnapshotData = value;
              //    showMentionSuggestions = true;
              //   notifyListeners();
              // });
            }
            if (text.contains("#")) {
              showMentionSuggestions = false;
              // print("#: $text");
              //isItHashtag = true;
            }
          },
          onDetectionFinished: () {
            // print('finished');
            showMentionSuggestions = false;
            notifyListeners();
          },
          textCapitalization: TextCapitalization.sentences,
          detectionRegExp: RegExp(
            "(?!\\n)(?:^|\\s)([#@]([$detectionContentLetters]+))|$urlRegexContent",
            multiLine: true,
          ),
          basicStyle: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          controller: controller,
          keyboardType: TextInputType.multiline,
          maxLines: null,
          decoration: InputDecoration(
            labelText: "Write your thoughts...",
            labelStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            suffixIcon: suffixIcon,
            floatingLabelBehavior: FloatingLabelBehavior.auto,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor),
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'^\s')),
          ],
        ),
      ),
    );
  }

  chatTextField({
    required BuildContext context,
    required TextEditingController controller,
    required hintText,
    required onKey,
  }) {
    return DetectableTextField(
      onDetectionTyped: (text) {
        if (text.contains("@")) {
          
        //  notifyListeners();

          // String uName = text.replaceAll('@', '');

          // FirebaseFirestore.instance
          //     .collection('users')
          //     .where('username',
          //         isGreaterThanOrEqualTo: uName.toString().toLowerCase().trim())
          //     .limit(10)
          //     .get()
          //     .then((value) {
          //   profilesSnapshotData = value;
          //   showMentionSuggestions = true;
          //   notifyListeners();
          // });
        }
        if (text.contains("#")) {
          showMentionSuggestions = false;
        }
      },
      onDetectionFinished: () {
        showMentionSuggestions = false;
        notifyListeners();
      },
      autofocus: false,
      basicStyle: TextStyle(
        color: Provider.of<ThemeServices>(context, listen: false).textColor,
      ),
      focusNode: kIsWeb
          ? FocusNode(
              onKey: onKey,
              // onKey: (FocusNode node, RawKeyEvent evt) {
              //   if (!evt.isShiftPressed && evt.logicalKey.keyLabel == 'Enter') {
              //     if (evt is RawKeyDownEvent) {
              //       postChatServices.send(context: context, id: widget.id);
              //     }
              //     return KeyEventResult.handled;
              //   } else {
              //     return KeyEventResult.ignored;
              //   }
              // },
            )
          : null,
      cursorColor:
          Provider.of<ThemeServices>(context, listen: false).indicatorColor,
      inputFormatters: [
        FilteringTextInputFormatter.deny(RegExp(r'^\s')),
      ],
      detectionRegExp: RegExp(
        "(?!\\n)(?:^|\\s)([#@]([$detectionContentLetters]+))|$urlRegexContent",
        multiLine: true,
      ),
      decoratedStyle: TextStyle(
        color:
            Provider.of<ThemeServices>(context, listen: false).indicatorColor,
      ),
      controller: controller,
      keyboardType: TextInputType.multiline,
      maxLines: null,
      decoration: InputDecoration.collapsed(
          hintText: hintText,
          hintStyle: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          )),
      textCapitalization: TextCapitalization.sentences,
    );
  }
}
