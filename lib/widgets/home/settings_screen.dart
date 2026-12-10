import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Column(
        children: [
          // ElevatedButton(
          //                 onPressed: () {
          //                   Route route = MaterialPageRoute(
          //                       builder: (_) => NFCSCREEN());
          //                   Navigator.push(context, route);
          //                 },
          //                 child: Text("NFC SCanner")),
          SizedBox(
            height: 30.h,
          ),
          _buildListTile('Notifications', Icons.notifications, () async {}),
          Divider(
            indent: 15.w + 35.h,
          ),
          _buildListTile('Privacy Policy', Icons.privacy_tip, () async {}),
          Divider(
            indent: 15.w + 35.h,
          ),
          _buildListTile('Terms and conditions', Icons.list, () async {}),
          Divider(
            indent: 15.w + 35.h,
          ),
          _buildListTile('Support', Icons.support, () async {}),
          Divider(
            indent: 15.w + 35.h,
          ),
          _buildListTile('Logout', Icons.logout, () async {
            try {
              HttpClientImpl.handleRequest(
                apiEndpoint: ApiEndpointProvider().auth.logout,
                body: {
                  "senderEmail":
                      (await AuthDataSourceImpl.readFromFile()).split(',')[0],
                  "sender": 'mobile'
                },
              );

              // await AuthDataSourceImpl.deleteFile();
              
              
            } catch (e) {

            }
            UserStorage.clearUser();
            exit(0);
          }),
        ],
      ),
    );
  }

  _buildListTile(String title, IconData iconData, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 40.h,
        child: Row(
          children: [
            Container(
              height: 35.h,
              width: 35.h,
              decoration: BoxDecoration(
                  color: ColorPalette.primaryColor100,
                  borderRadius: BorderRadius.circular(5.r)),
              child: Icon(
                iconData,
                color: Colors.white,
              ),
            ),
            SizedBox(
              width: 15.w,
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}
