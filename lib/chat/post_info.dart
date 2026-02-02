// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:lottie/lottie.dart';
// import 'package:provider/provider.dart';
// import 'package:texrid/chat/post_chat_services.dart';
// import 'package:texrid/posts/query_post_data.dart';
// import 'package:texrid/services/responsive_layout.dart';
// import 'package:texrid/theme/theme_services.dart';
// import 'package:texrid/widgets/skeleton_loading.dart';

// import '../authentication/auth_services.dart';
// import '../widgets/basic_common_widgets.dart';
// import '../widgets/buttons.dart';

// class PostInfo extends StatefulWidget {
//   final String postId;
//   const PostInfo({Key? key, required this.postId}) : super(key: key);

//   @override
//   _PostInfoState createState() => _PostInfoState();
// }

// class _PostInfoState extends State<PostInfo> {
//   @override
//   Widget build(BuildContext context) {
//     return Provider.of<PostChatServices>(context, listen: false).getJoined ==
//             true
//         ? ResponsiveLayout(mobileBody: mobileBody(), desktopBody: desktopBody())
//         : Scaffold(
//             backgroundColor: Provider.of<ThemeServices>(context, listen: false)
//                 .backgroundColor,
//             appBar: AppBar(
//               iconTheme: IconThemeData(
//                 color: Provider.of<ThemeServices>(context, listen: false)
//                     .textColor,
//               ),
//               automaticallyImplyLeading: kIsWeb ? false : true,
//               backgroundColor:
//                   Provider.of<ThemeServices>(context, listen: false)
//                       .appBarColor,
//               centerTitle: true,
//               title: Text(
//                 'Post info',
//                 style: TextStyle(
//                   fontSize: 25.0,
//                   fontWeight: FontWeight.w700,
//                   color: Provider.of<ThemeServices>(context, listen: false)
//                       .textColor,
//                 ),
//               ),
//             ),
//             body: Center(
//               child: SingleChildScrollView(
//                 child: Provider.of<BasicCommonWidgets>(context, listen: false)
//                     .errorScreen(
//                         context: context, error: "Can't access this page."),
//               ),
//             ),
//           );
//   }

//   mobileBody() {
//     return Scaffold(
//       backgroundColor:
//           Provider.of<ThemeServices>(context, listen: false).backgroundColor,
//       appBar: AppBar(
//         iconTheme: IconThemeData(
//           color: Provider.of<ThemeServices>(context, listen: false).textColor,
//         ),
//         automaticallyImplyLeading: kIsWeb ? false : true,
//         backgroundColor:
//             Provider.of<ThemeServices>(context, listen: false).appBarColor,
//         title: Text(
//           'Post info',
//           style: TextStyle(
//             fontSize: 25.0,
//             fontWeight: FontWeight.w700,
//             color: Provider.of<ThemeServices>(context, listen: false).textColor,
//           ),
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Column(
//           children: [
//             postOptions(),
//             joinedUsers(),
//           ],
//         ),
//       ),
//     );
//   }

//   desktopBody() {
//     return Scaffold(
//       backgroundColor:
//           Provider.of<ThemeServices>(context, listen: false).backgroundColor,
//       appBar: AppBar(
//         iconTheme: IconThemeData(
//           color: Provider.of<ThemeServices>(context, listen: false).textColor,
//         ),
//         automaticallyImplyLeading: kIsWeb ? false : true,
//         backgroundColor:
//             Provider.of<ThemeServices>(context, listen: false).appBarColor,
//         centerTitle: true,
//         title: Text(
//           'Post info',
//           style: TextStyle(
//             fontSize: 25.0,
//             fontWeight: FontWeight.w700,
//             color: Provider.of<ThemeServices>(context, listen: false).textColor,
//           ),
//         ),
//       ),
//       body: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         mainAxisAlignment: MainAxisAlignment.spaceAround,
//         children: [
//           Expanded(
//             flex: 1,
//             child: postOptions(),
//           ),
//           Container(
//             height: MediaQuery.of(context).size.height,
//             width: 1.0,
//             color: Provider.of<ThemeServices>(context, listen: false)
//                 .indicatorColor,
//           ),
//           Expanded(
//             flex: 1,
//             child: joinedUsers(),
//           ),
//         ],
//       ),
//     );
//   }

//   postOptions() {
//     return Padding(
//       padding: const EdgeInsets.all(8.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Consumer<PostChatServices>(builder: (context, postChatServices, _) {
//             return postChatServices.getJoined == true
//                 ? Container(
//                     child: Provider.of<Buttons>(context, listen: false)
//                         .animationButton(
//                       path: "animations/log_out.json",
//                       name: "Leave post chat",
//                       onTap: () {
//                         setState(() {
//                           postChatServices.joined = false;
//                           Provider.of<QueryPostDataClass>(context,
//                                   listen: false)
//                               .leavePostChat(
//                             postId: widget.postId,
//                             context: context,
//                             ownerId: postChatServices.getOwnerId!,
//                           );
//                         });
//                       },
//                       context: context,
//                     ),
//                   )
//                 : Container();
//           }),
//           StreamBuilder<DocumentSnapshot>(
//             stream: FirebaseFirestore.instance
//                 .collection("all_posts")
//                 .doc(widget.postId)
//                 .collection("joined")
//                 .doc(Provider.of<AuthServices>(context, listen: false)
//                     .getFinalUid)
//                 .snapshots(),
//             builder: ((context, snapshot) {
//               if (snapshot.hasError ||
//                   snapshot.connectionState == ConnectionState.waiting) {
//                 return ListTile(
//                   leading: Lottie.asset("animations/mute.json"),
//                   title: Text(
//                     "Mute",
//                     style: TextStyle(
//                       color: Provider.of<ThemeServices>(context, listen: false)
//                           .textColor,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                   trailing: Text(
//                     "Loading...",
//                     style: TextStyle(
//                       color: Provider.of<ThemeServices>(context, listen: false)
//                           .textColor,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 );
//               }

//               Map<String, dynamic> data =
//                   snapshot.data!.data() as Map<String, dynamic>;

//               return ListTile(
//                 leading: Lottie.asset("animations/mute.json"),
//                 title: Text(
//                   "Mute",
//                   style: TextStyle(
//                     color: Provider.of<ThemeServices>(context, listen: false)
//                         .textColor,
//                   ),
//                 ),
//                 trailing: Switch(
//                     activeColor:
//                         Provider.of<ThemeServices>(context, listen: false)
//                             .indicatorColor,
//                     activeTrackColor:
//                         Provider.of<ThemeServices>(context, listen: false)
//                             .indicatorColor,
//                     inactiveThumbColor:
//                         Provider.of<ThemeServices>(context, listen: false)
//                             .indicatorColor,
//                     inactiveTrackColor:
//                         Provider.of<ThemeServices>(context, listen: false)
//                             .textColor,
//                     value: data["muted"] == false ? false : true,
//                     onChanged: (bool value) async {
//                       FirebaseFirestore.instance
//                           .collection("all_posts")
//                           .doc(widget.postId)
//                           .collection("joined")
//                           .doc(Provider.of<AuthServices>(context, listen: false)
//                               .getFinalUid)
//                           .update({
//                         "muted": !data["muted"],
//                       });
//                     }),
//               );
//             }),
//           ),
//         ],
//       ),
//     );
//   }

//   joinedUsers() {
//     return FutureBuilder(
//       future: FirebaseFirestore.instance
//           .collection("all_posts")
//           .doc(widget.postId)
//           .collection("joined")
//           .get(),
//       builder: ((context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return ListView.builder(
//             itemCount: 20,
//             itemBuilder: ((context, index) {
//               return Provider.of<SkeletonLoading>(context, listen: false)
//                   .profileDetLoading(context: context);
//             }),
//           );
//         }
//         if (snapshot.hasError) {
//           Container(
//             child: Provider.of<BasicCommonWidgets>(context, listen: false)
//                 .errorScreen(context: context, error: "Something went wrong."),
//           );
//         }

//         if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
//           return Provider.of<BasicCommonWidgets>(context, listen: false)
//               .nothingHere(
//             message: "No post to show.",
//             context: context,
//           );
//         }

//         return Text("qwerty");
//       }),
//     );
//   }
// }
