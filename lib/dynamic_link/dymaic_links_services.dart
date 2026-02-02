import 'package:firebase_dynamic_links/firebase_dynamic_links.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:texrid/widgets/basic_common_widgets.dart';
import 'package:share_plus/share_plus.dart';
import 'package:texrid/widgets/buttons.dart';

class DynamicLinkServices with ChangeNotifier {
  // void initDynamicLink(context) async {
  //   final instanceLink = await FirebaseDynamicLinks.instance.getInitialLink();
  //   if (instanceLink != null) {
  //     final Uri refLink = instanceLink.link;
  //     handleMyLink(context, refLink);
  //   }
  // }
  // void handleMyLink(context, Uri url) async {
  //   List<String> separatedLink = [];
  //   separatedLink.addAll(url.path.split('/'));
  //   print("separatedLink: ${separatedLink[1]}");
  //   if (separatedLink[1] == 'post-detail') {
  // final result = await FirebaseFirestore.instance
  //     .collection('all_posts')
  //     .where('postId', isEqualTo: separatedLink[3].toString().trim())
  //     .limit(1)
  //     .get();
  // if (result.docs.isNotEmpty) {
  //   context.pushNamed(RouteConstants.postDetail,
  //       params: {'id': separatedLink[3].toString().trim()});
  // } else {
  //   context.pushNamed("page not found");
  // }
  //   }
  //   // else if (separatedLink[1] == 'profile') {
  //   //   context.pushNamed(RouteConstants.profilePage,
  //   //       params: {'id': separatedLink[3].toString().trim()});
  //   // }
  //   // else if (separatedLink[1] == 'group-chat') {
  //   //   context.pushNamed(RouteConstants.groupChatPage,
  //   //       params: {'id': separatedLink[3].toString().trim()});
  //   // }
  // }

  buildProfileDynamicLink({
    required BuildContext context,
    required name,
    required username,
  }) async {
    if (!kIsWeb) {
      String url = "https://texrid.page.link";
      final DynamicLinkParameters parameters = DynamicLinkParameters(
        uriPrefix: url,
        link: Uri.parse('https://texrid.web.app/profile/$username'),
        androidParameters: AndroidParameters(
          packageName: "com.texrid.texrid",
          minimumVersion: 0,
          fallbackUrl: Uri.parse("https://texrid.web.app/profile/$username"),
        ),
        iosParameters: IOSParameters(
          bundleId: "Bundle-ID",
          minimumVersion: '0',
          fallbackUrl: Uri.parse("https://texrid.web.app/profile/$username"),
        ),
        socialMetaTagParameters:
            SocialMetaTagParameters(description: username, title: name),
      );

      final unguessableDynamicLink =
          await FirebaseDynamicLinks.instance.buildShortLink(
        parameters,
        shortLinkType: ShortDynamicLinkType.unguessable,
      );
      String? desc = unguessableDynamicLink.shortUrl.toString();
      print(desc);
      await Share.share(
        desc,
        subject: name,
      );
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .alertBox(context: context, children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/share.json',
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          "https://texrid.web.app/profile/$username",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          child: Provider.of<Buttons>(context, listen: false).button2(
            context: context,
            onTap: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: "https://texrid.web.app/profile/$username",
                ),
              );
              Navigator.pop(context);
            },
            text: "Copy link",
          ),
        ),
      ]);
    }
  }

  buildPostDynamicLink({
    required BuildContext context,
    required String title,
    required String docId,
    required mediaUrl,
  }) async {
    mediaUrl ??=
        "https://firebasestorage.googleapis.com/v0/b/texrid.appspot.com/o/texridMedia%2Fposter_image.png?alt=media&token=a841e22e-c695-4e33-bd82-5a5812736f56";
    if (!kIsWeb) {
      String url = "https://texrid.page.link";
      final DynamicLinkParameters parameters = DynamicLinkParameters(
        uriPrefix: url,
        link: Uri.parse('https://texrid.web.app/post-detail/id/$docId'),
        androidParameters: AndroidParameters(
          packageName: "com.texrid.texrid",
          minimumVersion: 0,
          fallbackUrl:
              Uri.parse("https://texrid.web.app/post-detail/id/$docId"),
        ),
        iosParameters: IOSParameters(
          bundleId: "Bundle-ID",
          minimumVersion: '0',
          fallbackUrl:
              Uri.parse("https://texrid.web.app/post-detail/id/$docId"),
        ),
        socialMetaTagParameters: SocialMetaTagParameters(
            description: '', imageUrl: Uri.parse(mediaUrl), title: title),
      );

      final unguessableDynamicLink =
          await FirebaseDynamicLinks.instance.buildShortLink(
        parameters,
        shortLinkType: ShortDynamicLinkType.unguessable,
      );
      String? desc = unguessableDynamicLink.shortUrl.toString();
      print(desc);
      await Share.share(
        desc,
        subject: title,
      );
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .alertBox(context: context, children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/share.json',
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          "https://texrid.web.app/post-detail/id/$docId",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          child: Provider.of<Buttons>(context, listen: false).button2(
            context: context,
            onTap: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: "https://texrid.web.app/post-detail/id/$docId",
                ),
              );
              Navigator.pop(context);
            },
            text: "Copy link",
          ),
        ),
      ]);
    }
  }

  buildGroupDynamicLink(
      {required BuildContext context,
      required String id,
      required groupName,
      required groupCode,
      required displayPicture}) async {
    if (!kIsWeb) {
      String url = "https://texrid.page.link";
      final DynamicLinkParameters parameters = DynamicLinkParameters(
        uriPrefix: url,
        link: Uri.parse('https://texrid.web.app/group/chat/id/$id'),
        androidParameters: AndroidParameters(
          packageName: "com.texrid.texrid",
          minimumVersion: 0,
          fallbackUrl: Uri.parse("https://texrid.web.app/group/chat/id/$id"),
        ),
        iosParameters: IOSParameters(
          bundleId: "Bundle-ID",
          minimumVersion: '0',
          fallbackUrl: Uri.parse("https://texrid.web.app/group/chat/id/$id"),
        ),
        socialMetaTagParameters: SocialMetaTagParameters(
            description: '',
            imageUrl: Uri.parse(displayPicture),
            title: groupName),
      );

      final unguessableDynamicLink =
          await FirebaseDynamicLinks.instance.buildShortLink(
        parameters,
        shortLinkType: ShortDynamicLinkType.unguessable,
      );
      String? desc = unguessableDynamicLink.shortUrl.toString();
      print(desc);
      await Share.share(
        '''
$groupName invite link
$desc
# Code: $groupCode
''',
        subject: "$groupName invite link # Code: $groupCode",
      );
    } else {
      Provider.of<BasicCommonWidgets>(context, listen: false)
          .alertBox(context: context, children: [
        SizedBox(
          height: 150.0,
          width: 200.0,
          child: Lottie.asset(
            'animations/share.json',
          ),
        ),
        const SizedBox(height: 10.0),
        Text(
          "https://texrid.web.app/group/chat/id/$id",
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.blue,
          ),
        ),
        const SizedBox(height: 10.0),
        Container(
          child: Provider.of<Buttons>(context, listen: false).button2(
            context: context,
            onTap: () async {
              await Clipboard.setData(
                ClipboardData(
                  text: '''
$groupName invite link
https://texrid.web.app/group/chat/id/$id
# Code: $groupCode
''',
                ),
              );
              Navigator.pop(context);
            },
            text: "Copy link",
          ),
        ),
      ]);
    }
  }
}
