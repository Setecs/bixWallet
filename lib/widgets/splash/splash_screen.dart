import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/image_storage.dart';
import 'package:wallet/utils/themes/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.primaryColor100,
      body: SizedBox(
        width: MediaQuery.sizeOf(context).width,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [

            // Container(
            //       decoration: BoxDecoration(
            //         image: DecorationImage(
            //           image: AssetImage(
            //               SharedResourcesManager.sharedResources_.background()),
            //           fit: BoxFit.cover,
            //         ),
            //       ),
            //     ),
             
            //     if(1==2)
            Container(
              
                decoration: const BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                  ImageStorage.splash),
              fit: BoxFit.cover,
            ),
          
              ),
            ),
            // Positioned(

            //   child: Image.asset(
            //     ImageStorage.splashText,
            //     height: 110.h,
            //     // height: 300.h,
            //     // width: 200.w,
            //   ),
            // ),
            Padding(
              padding: EdgeInsets.only(
                bottom: 40.h
              ),
              child: Text('BIX System Corporation',
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                color: Colors.white
              ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
