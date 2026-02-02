import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:texrid/account/account_widget.dart';

import '../theme/theme_services.dart';

class SkeletonLoading with ChangeNotifier {
  postLoading() {
    return ListView.builder(
        itemCount: 20,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 10.0,
                ),
                profileDetLoading(context: context),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(
                      height: 10.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    const SizedBox(
                      height: 5.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    const SizedBox(
                      height: 5.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    const SizedBox(
                      height: 5.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    const SizedBox(
                      height: 5.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    const SizedBox(
                      height: 5.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.7,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                    const SizedBox(
                      height: 5.0,
                    ),
                    Container(
                      width: MediaQuery.of(context).size.width * 0.8,
                      height: 10.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10.0,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      height: 30.0,
                      width: 120.0,
                      decoration: BoxDecoration(
                        color:
                            Provider.of<ThemeServices>(context, listen: false)
                                .indicatorColor,
                        borderRadius: BorderRadius.circular(12.0),
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 20.0,
                  child: Divider(
                    thickness: 2,
                  ),
                ),
              ],
            ),
          );
        });
  }

  hashtagsLoading({required BuildContext context}) {
    return ListView.builder(
        itemCount: 10,
        itemBuilder: (context, index) {
          return ListTile(
            leading: Icon(
              Icons.trending_up,
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            title: Container(
              height: 20.0,
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: BorderRadius.circular(12.0),
              ),
            ),
          );
        });
  }

  profileDetLoading({required BuildContext context}) {
    return ListTile(
      leading: CircleAvatar(
        radius: 20.0,
        backgroundColor:
            Provider.of<ThemeServices>(context, listen: false).backgroundColor,
        child: Icon(
          Icons.person,
          size: 30.0,
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
        ),
      ),
      title: Text(
        "Loading...",
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
          fontSize: 15.0,
        ),
      ),
      subtitle: Text(
        "Loading...",
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
          fontSize: 15.0,
        ),
      ),
      // title: Container(
      //   width: 30.0,
      //   height: 15.0,
      //   decoration: BoxDecoration(
      //     color: Colors.grey,
      //     borderRadius: BorderRadius.circular(12.0),
      //   ),
      // ),
      // subtitle: Container(
      //   width: 30.0,
      //   height: 15.0,
      //   decoration: BoxDecoration(
      //     color: Colors.grey,
      //     borderRadius: BorderRadius.circular(12.0),
      //   ),
      // ),
    );
  }

  devicesLoading({required BuildContext context}) {
    return ListTile(
      title: Container(
        width: 20,
        height: 20.0,
        decoration: BoxDecoration(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
      subtitle: Container(
        width: 10,
        height: 15.0,
        decoration: BoxDecoration(
          color:
              Provider.of<ThemeServices>(context, listen: false).indicatorColor,
          borderRadius: BorderRadius.circular(12.0),
        ),
      ),
    );
  }

  reportedPostLoading({required BuildContext context}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(
            height: 10.0,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(
                height: 10.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              const SizedBox(
                height: 5.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              const SizedBox(
                height: 5.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.7,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              const SizedBox(
                height: 5.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              const SizedBox(
                height: 5.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              const SizedBox(
                height: 5.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.7,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
              const SizedBox(
                height: 5.0,
              ),
              Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: 10.0,
                decoration: BoxDecoration(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor,
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 20.0,
            child: Divider(
              thickness: 2,
            ),
          ),
        ],
      ),
    );
  }

  accountPageLoading({required BuildContext context}) {
    return SingleChildScrollView(
      child: Center(
        child: Column(
          children: [
            const SizedBox(height: 20.0),
            CircleAvatar(
              backgroundColor:
                  Provider.of<ThemeServices>(context, listen: false)
                      .backgroundColor,
              radius: 60.0,
              child: Icon(
                Icons.person,
                size: 50.0,
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor,
              ),
            ),
            const SizedBox(height: 20.0),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context, leading: "Name:", title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context, leading: "Username:", title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context, leading: "Email:", title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context, leading: "Password:", title: "**********"),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context, leading: "D-O-B:", title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context,
                leading: "Email verification:",
                title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context,
                leading: "Profile authentication:",
                title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context,
                leading: "Profile verification:",
                title: "Loading..."),
            Provider.of<AccountWidget>(context, listen: false).accountInfo(
                context: context,
                leading: "Member since:",
                title: "Loading..."),
            Divider(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            const SizedBox(height: 20.0),
          ],
        ),
      ),
    );
  }

}
