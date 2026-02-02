import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/theme_services.dart';

class HashtagWidgets with ChangeNotifier {
  hashtagsWidget(
      {required BuildContext context,
      required hashtag,
      required toHashtagPage}) {
    return ListTile(
      onTap: toHashtagPage,
      leading: Icon(
        Icons.trending_up,
        color: Provider.of<ThemeServices>(context, listen: false).textColor,
      ),
      title: Text(
        hashtag,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.blue,
        ),
      ),
    );
  }
}
