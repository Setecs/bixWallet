import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:wallet/utils/themes/app_theme.dart';

class AppTextStyle {
  f() {
    
  }
  static TextStyle buttonTextStyle({Color? color}) => GoogleFonts.poppins(
      
      fontWeight: FontWeight.w600,
      fontSize: 18.sp,
      color: color ?? ColorPalette.primaryColor100);
      static TextStyle smallButtonTextStyle({Color? color}) => GoogleFonts.poppins(
      
      fontWeight: FontWeight.w500,
      fontSize: 16.sp,
      color: color ?? ColorPalette.primaryColor100);

  
  static TextStyle appBarTheme1() => TextStyle(
        fontWeight: FontWeight.w400,
        fontSize: 16.sp,
      
      );
  static TextStyle appBarThemeBold() => TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 18.sp,
        
      );
}
