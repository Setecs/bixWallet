import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/themes/app_text_style.dart';
import 'package:wallet/utils/themes/app_theme.dart';

class AppFilledButton extends StatelessWidget {
  final String text;
  final GestureTapCallback? onTap;
  final Widget? icon;
  final double? width, height;
  final Color? color;
  const AppFilledButton(
      {Key? key,
      required this.text,
      this.onTap,
      this.icon,
      this.width,
      this.color,
      this.height})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            height: height ?? 44.h,
            width: width ?? MediaQuery.of(context).size.width - 40.w,
            padding:
                width == null ? EdgeInsets.symmetric(horizontal: 32.w) : null,
            decoration: BoxDecoration(
              color: color ??
                  (onTap == null
                      ? ColorPalette.primaryColor100.withOpacity(1)
                      : ColorPalette.primaryColor100),
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: Center(
                child: Text(text,
                    style: AppTextStyle.buttonTextStyle(color: Colors.white))),
          ),
        ),
      ],
    );
  }
}

class AppSmallFilledButton extends StatelessWidget {
  final String text;
  final GestureTapCallback? onTap;
  final Widget? icon;
  final double? width, height;
  final Color? color;
  final double? padding;
  const AppSmallFilledButton(
      {Key? key,
      required this.text,
      this.onTap,
      this.icon,
      this.width,
      this.color,
      this.padding,
      this.height})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            width: width,
            padding: EdgeInsets.symmetric(horizontal: padding??30.w, vertical: 5.h),
            decoration: BoxDecoration(
              color: color ??
                  (onTap == null
                      ? ColorPalette.primaryColor100.withOpacity(1)
                      : ColorPalette.primaryColor100),
              borderRadius: BorderRadius.circular(5.r),
            ),
            child: Center(
                child: Text(text,
                    style: AppTextStyle.smallButtonTextStyle(
                        color: Colors.white))),
          ),
        ),
      ],
    );
  }
}
