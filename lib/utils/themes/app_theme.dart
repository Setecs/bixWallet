import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFont {}

class ColorPalette {
  // 1. Create a private constructor
  const ColorPalette._private();
  // 2. static reference to your private constructor/shared reference
  static const ColorPalette _shared = ColorPalette._private();
  // 3. factory constructor reference to shared instance
  factory ColorPalette() => _shared;

  static Color primaryColor100 = const Color(0xFF1F49E0);
  static Color secondaryColor100 = const Color(0xFF83CBEB);
  static Color green =  Colors.green;
  

  
}

abstract class AppBorders {
  const AppBorders._();
  static const Color primaryColor = Color(0xFFDDE5E9);
  static const Color secondaryColor = Color(0xFF4B4B4B);
}

class AppGradients {
  const AppGradients._();
}

class AppThemeData {
  static ThemeData appData(BuildContext context) => ThemeData(
      scaffoldBackgroundColor: Colors.white,
      iconTheme: const IconThemeData(
        // color: ColorPalette.iconsPrimaryColor,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: ColorPalette.primaryColor100,
      ),
      dividerColor: const Color(0xFFEBECF6),
      checkboxTheme: CheckboxThemeData(
        visualDensity: VisualDensity.compact,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4.r)),
        // checkColor: WidgetStateProperty.all(Colors.white),
        // fillColor: WidgetStateProperty.all((ColorPalette.primaryColor100)),
      ),
      appBarTheme: AppBarTheme(
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          color: ColorPalette.primaryColor100,
          iconTheme: const IconThemeData(
            color: Colors.white
          ),
          titleTextStyle: TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 18.sp,
              // color: ColorPalette.primaryTextColor100
              ),
          centerTitle: true),
      textTheme: GoogleFonts.robotoTextTheme(
        TextTheme(
          titleLarge: Theme.of(context).textTheme.titleLarge!.copyWith(
                color: Colors.black,
                fontSize: 18.sp,
                fontWeight: FontWeight.w500,
              ),
          headlineSmall: Theme.of(context).textTheme.headlineSmall!.copyWith(
                color: Colors.black,
                fontSize: 21.sp,
                fontWeight: FontWeight.w400,
              ),
          headlineMedium: Theme.of(context).textTheme.headlineMedium!.copyWith(
                color: Colors.black,
                fontSize: 21.sp,
                fontWeight: FontWeight.w600,
              ),
          displaySmall: Theme.of(context).textTheme.displaySmall!.copyWith(
                color: Colors.black,
                fontSize: 24.sp,
                fontWeight: FontWeight.w600,
              ),
          displayMedium: Theme.of(context).textTheme.displayMedium!.copyWith(
                color: Colors.black,
                fontSize: 28.sp,
                fontWeight: FontWeight.w600,
              ),
          displayLarge: Theme.of(context).textTheme.headlineMedium!.copyWith(
                color: Colors.black,
                fontSize: 34.sp,
                fontWeight: FontWeight.w600,
              ),
          bodyMedium: Theme.of(context).textTheme.bodyMedium!.copyWith(
                
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
              ),
          bodyLarge: Theme.of(context).textTheme.bodyLarge!.copyWith(
                
                fontSize: 14.sp,
                
              ),
        ),
      ));
}
