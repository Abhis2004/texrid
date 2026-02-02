import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/search/searchServices.dart';
import 'package:texrid/text_field/text_fields.dart';
import 'package:texrid/theme/theme_services.dart';

import '../text_field/text_field_editor_constants.dart';

class SearchWidgets with ChangeNotifier {
  final textFieldController = TextFieldEditorConstant();
  searchBar({required BuildContext context}) {
    return Consumer2<SearchServices, TextFields>(
        builder: (context, searchServices, textFields, _) {
      return Container(
        child: textFields.searchInputField(
            controller: textFieldController.searchController,
            context: context,
            suffix: IconButton(
              onPressed: () {
                if (searchServices.getSnapshotData == null) {
                  searchServices.queryData(
                    username: textFieldController.searchController.text,
                  );
                } else {
                  searchServices.clear(
                      field: textFieldController.searchController);
                }
              },
              icon: Icon(
                searchServices.getSnapshotData == null
                    ? Icons.search
                    : Icons.cancel,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            onFieldSubmitted: (value) {
              searchServices.queryData(
                username: textFieldController.searchController.text,
              );
            },
            onChanged: (value) {
              if (textFieldController.searchController.text.isNotEmpty &&
                  textFieldController.searchController.text != "") {
                searchServices.queryData(
                  username: textFieldController.searchController.text,
                );
              } else if (textFieldController.searchController.text.isEmpty ||
                  textFieldController.searchController.text == "") {
                searchServices.clear(
                    field: textFieldController.searchController);
              }
            }),
      );
    });
  }
}
