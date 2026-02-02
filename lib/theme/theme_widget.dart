import 'package:flutter/material.dart';

class ThemeWidget with ChangeNotifier {
  themeColorsWidget({
    required BuildContext context,
    required firstColor,
    required secondColor,
    // required name,
    required onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8.0),
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(
                    color: Colors.grey,
                    width: 5.0,
                  ),
                  gradient: LinearGradient(
                    colors: [
                      firstColor,
                      secondColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                height: 100,
                width: 100,
              ),
            ),
          ),
          // SizedBox(height: 10),
          // Text(
          //   name,
          //   overflow: TextOverflow.ellipsis,
          //   style: TextStyle(
          //     fontWeight: FontWeight.w700,
          //     color:
          //         Provider.of<ThemeServices>(context, listen: false).textColor,
          //     fontSize: 15.0,
          //   ),
          // ),
        ],
      ),
    );
  }
}
