import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/theme/theme_services.dart';
import 'package:video_player/video_player.dart';

enum DataSource {
  network,
  file,
  uint8List,
}

class VideoPlayerView extends StatefulWidget {
  final DataSource dataSourceType;
  final String url;
  final Uint8List? uint8List;
  final String? filePath;

  const VideoPlayerView({
    Key? key,
    required this.dataSourceType,
    required this.url,
    this.uint8List,
    this.filePath,
  }) : super(key: key);

  @override
  _VideoPlayerViewState createState() => _VideoPlayerViewState();
}

class _VideoPlayerViewState extends State<VideoPlayerView> {
  late VideoPlayerController _controller;
  bool _playing = false;

  @override
  void initState() {
    super.initState();
    switch (widget.dataSourceType) {
      case DataSource.network:
        _controller = VideoPlayerController.network(widget.url);
        break;
      case DataSource.file:
        _controller = VideoPlayerController.file(File(widget.filePath!));
        break;
      case DataSource.uint8List:
        final dataUrl =
            "data:video/mp4;base64,${const Base64Encoder().convert(widget.uint8List!)}";
        _controller = VideoPlayerController.network(dataUrl);
        break;
    }

    _controller.initialize().then((_) {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AspectRatio(
           aspectRatio: 16 / 9,
          //aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              colors: VideoProgressColors(
                playedColor: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
                bufferedColor: Colors.transparent,
                // backgroundColor: Provider.of<ThemeServices>(context, listen: false).backgroundColor,
                backgroundColor: Colors.grey,
              ),
              padding: const EdgeInsets.all(10.0),
            ),
          ),
        ),
        Positioned(
          left: 0,
          bottom: 10,
          child: IconButton(
            icon: Icon(_playing ? Icons.pause : Icons.play_arrow),
            onPressed: () {
              setState(() {
                _playing = !_playing;
                if (_playing) {
                  _controller.play();
                } else {
                  _controller.pause();
                }
              });
            },
          ),
        ),
      ],
    );
  }
}


















// import 'dart:convert';
// import 'dart:io';
// import 'package:chewie/chewie.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:provider/provider.dart';
// import 'package:texrid/widgets/basic_common_widgets.dart';
// import 'package:video_player/video_player.dart';

// enum DataSource {
//   network,
//   file,
//   uint8List,
// }

// class VideoPlayerView extends StatefulWidget {
//   final DataSource dataSourceType;
//   final String url;
//   final Uint8List? uint8List;
//   const VideoPlayerView({
//     Key? key,
//     required this.dataSourceType,
//     required this.url,
//     this.uint8List,
//   }) : super(key: key);

//   @override
//   _VideoPlayerViewState createState() => _VideoPlayerViewState();
// }

// class _VideoPlayerViewState extends State<VideoPlayerView> {
//   late VideoPlayerController _videoPlayerController;
//   late ChewieController _chewieController;

//   @override
//   void initState() {
//     switch (widget.dataSourceType) {
//       case DataSource.network:
//         _videoPlayerController = VideoPlayerController.network(widget.url);
//         break;
//       case DataSource.file:
//         _videoPlayerController = VideoPlayerController.file(File(widget.url));
//         break;
//       case DataSource.uint8List:
//         final dataUrl =
//             "data:video/mp4;base64,${const Base64Encoder().convert(widget.uint8List!)}";

//         _videoPlayerController = VideoPlayerController.network(dataUrl);
//         break;
//     }

//     _chewieController = ChewieController(
//         autoInitialize: true,
//         videoPlayerController: _videoPlayerController,
//         materialProgressColors: ChewieProgressColors(
//           bufferedColor: Colors.grey,
//           playedColor: Colors.blue,
//         ),
//         aspectRatio: 16 / 9,
//         errorBuilder: (context, errorMessage) {
//           return Provider.of<BasicCommonWidgets>(context, listen: false)
//               .errorScreen(
//             context: context,
//             error: "Something went wrong",
//           );
//         });

//     super.initState();
//   }

//   @override
//   void dispose() {
//     _chewieController.dispose();
//     _videoPlayerController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AspectRatio(
//       aspectRatio: 16 / 9,
//       child: Chewie(
//         controller: _chewieController,
//       ),
//     );
//   }
// }
