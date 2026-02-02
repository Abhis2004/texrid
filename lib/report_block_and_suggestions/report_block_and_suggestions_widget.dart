import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/report_block_and_suggestions/report_block_block_and_suggestions_services.dart';
import 'package:texrid/text_field/text_field_editor_constants.dart';
import 'package:texrid/text_field/text_fields.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:texrid/widgets/buttons.dart';

class ReportBlockAndSuggestionWidget with ChangeNotifier {
  final textFieldController = TextFieldEditorConstant();
  reportWidget(
      {required BuildContext context, required onTap, required controller}) {
    return Container(
      child: Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
        context: context,
        children: [
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/report.json',
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child: Provider.of<TextFields>(context, listen: false)
                .multiLineTextField(
              context: context,
              controller: controller,
              label: "Describe why you are reporting",
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child:
                Provider.of<Buttons>(context, listen: false).button2WithColor(
              context: context,
              onTap: onTap,
              text: "Report",
              color: Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  profileReport({
    required BuildContext context,
    required uid,
  }) {
    return reportWidget(
        context: context,
        controller: textFieldController.reportProfileController,
        onTap: () {
          reportProfileCall(
            context: context,
            uid: uid,
          );
        });
  }

  void reportProfileCall({required BuildContext context, required uid}) {
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .reportProfile(
      context: context,
      uid: uid,
      reason: textFieldController.reportProfileController.text,
    );

    Navigator.pop(context);
    Navigator.pop(context);

    Provider.of<BasicCommonWidgets>(context, listen: false).successAlert(
        context: context,
        text: "Your report is in review. Action will be taken soon.");
    textFieldController.reportProfileController.clear();
  }

  postReport({
    required BuildContext context,
    required reportedPostId,
    required uid,
  }) {
    return reportWidget(
        context: context,
        controller: textFieldController.reportPostController,
        onTap: () {
          reportPostCall(
            context: context,
            reportedPostId: reportedPostId,
            uid: uid,
          );
        });
  }

  void reportPostCall(
      {required BuildContext context, required reportedPostId, required uid}) {
    Provider.of<ReportBlockAndSuggestionsServices>(context, listen: false)
        .reportPost(
      context: context,
      reportedPostId: reportedPostId,
      uid: uid,
      reason: textFieldController.reportPostController.text,
    );

    Navigator.pop(context);
    Navigator.pop(context);

    Provider.of<BasicCommonWidgets>(context, listen: false).successAlert(
        context: context,
        text: "Your report is in review. Action will be taken soon.");
    textFieldController.reportPostController.clear();
  }

  suggestionWidget({required BuildContext context}) {
    return Container(
      child: Provider.of<BasicCommonWidgets>(context, listen: false).alertBox(
        context: context,
        children: [
          SizedBox(
            height: 150.0,
            width: 200.0,
            child: Lottie.asset(
              'animations/suggestion.json',
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child: Provider.of<TextFields>(context, listen: false)
                .multiLineTextField(
              context: context,
              controller: textFieldController.suggestionController,
              label: "Write your suggestion",
            ),
          ),
          const SizedBox(
            height: 10.0,
          ),
          Container(
            child: Provider.of<Buttons>(context, listen: false).button2(
              context: context,
              onTap: () {
                Provider.of<ReportBlockAndSuggestionsServices>(context,
                        listen: false)
                    .submitSuggestion(
                  context: context,
                  suggestion: textFieldController.suggestionController.text,
                );

                Navigator.pop(context);
                Navigator.pop(context);

                Provider.of<BasicCommonWidgets>(context, listen: false)
                    .successAlert(
                        context: context,
                        text:
                            "Submitted successfully! Thank you for your suggestion.");
                textFieldController.suggestionController.clear();
              },
              text: "Submit",
            ),
          ),
        ],
      ),
    );
  }
}
