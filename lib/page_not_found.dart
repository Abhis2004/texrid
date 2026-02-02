import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../theme/theme_services.dart';

class PageNotFound extends StatefulWidget {
  const PageNotFound({Key? key}) : super(key: key);

  @override
  _PageNotFoundState createState() => _PageNotFoundState();
}

class _PageNotFoundState extends State<PageNotFound> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Provider.of<ThemeServices>(context, listen: false).backgroundColor,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Lottie.asset(
                'animations/page_not_found.json',
              ),
              // const SizedBox(
              //   height: 20.0,
              // ),
              Text(
                "Page not found!",
                style: TextStyle(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor,
                  fontSize: 35.0,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// Container(
//             height: 200.0,
//             width: 300.0,
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12.0),
//               //color: Colors.grey,[900],
//             ),
//             child: Lottie.asset(
//               'animations/page_not_found1.json',
//             ),
//           ),