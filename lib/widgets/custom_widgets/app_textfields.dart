import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/themes/app_theme.dart';

class AppTextField extends StatelessWidget {
  final String? title;
  final String? subtitle, hint;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextAlign? textAlign;
  final TextInputAction? textInputAction;
  final FormFieldSetter<String>? onSaved;
  final FormFieldValidator<String>? validator;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? prefix, suffix;
  final bool? isObscure;
  final String? counterText;
  final bool? readOnly,showCursor;
  final GestureTapCallback? onTap;
  final int? maxLines;
  final TextStyle? hintTextStylee, textStylee;
  final ValueChanged<String>? onChanged;
  final Iterable<String>? autofillHints;
  final VoidCallback? onEditingComplete;
  final FocusNode? focusNode;
  
  final bool isDark,isSmall;

  const AppTextField(
      {Key? key,
      this.title,
      this.isDark = false,
      this.isSmall = false,
      this.showCursor= false,
      this.textInputAction,
      this.autofillHints,
      this.subtitle,
      this.hint,
      this.maxLines,
      this.controller,
      this.inputFormatters,
      this.keyboardType,
      this.suffix,
      this.onTap,
      this.readOnly = false,
      this.counterText,
      this.isObscure = false,
      this.hintTextStylee,
      this.textStylee,
      this.onSaved,
      this.onChanged,
      this.prefix,
      this.onEditingComplete,
      this.validator,
      this.focusNode,
      this.textAlign})
      : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          // height: maxLines == null ? 50.h : null,
          child: TextFormField(
          focusNode: focusNode,
            controller: controller,
            validator: validator,
            maxLines: maxLines ?? 1,
            onTap: onTap,
            showCursor: showCursor==true? showCursor: readOnly==true?false: true,
            readOnly: readOnly!,
            onChanged: onChanged,
            autofillHints: autofillHints,
            onEditingComplete: onEditingComplete,
            inputFormatters: inputFormatters,
            style: textStylee ?? textStyle(context, isDark),
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            obscureText: isObscure!,
            textAlign: textAlign ?? TextAlign.start,
            
            decoration: InputDecoration(
                filled: true,
                
                fillColor: Colors.white, 
                errorMaxLines: 1,
                isDense: isSmall,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: isSmall ?7.h:10.h),
                //fillColor: ColorPalette.textfieldBackgroundColor100,
                prefixIconConstraints: prefix == null
                    ? const BoxConstraints(maxWidth: 16, minWidth: 16)
                    : null,
                prefixIcon: prefix == null
                    ? const SizedBox()
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 16, right: 12),
                            child: SizedBox(
                                height: 21.w, width: 21.w, child: prefix),
                          ),
                        ],
                      ),
                suffixIcon: suffix,

               
                hintStyle: hintTextStylee ?? hintTextStyle(context, isDark),
                hintText: hint,
                // labelText: hint,
                // labelStyle: Theme.of(context).textTheme.bodyText2!.copyWith(
                //       fontSize: 14.sp,
                //       color: isDark ? Colors.grey : Colors.white,
                //     ),
                border: appBorder(),
                disabledBorder: appBorder(),
                enabledBorder: appBorder(),
                errorBorder:
                    appBorder(borderColor: Colors.red),
                focusedBorder: appBorder(),
                focusedErrorBorder:
                    appBorder(borderColor: Colors.red),
                errorStyle: failureTextStyle(context, isDark)),
          ),
        ),
      ],
    );
  }
}

TextStyle hintTextStyle(BuildContext context, bool isDark) =>
    Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 14.sp,
          color: Colors.black,
        );
TextStyle textStyle(BuildContext context, bool isDark) =>
    Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 14.sp,
          color: Colors.black,
        );
TextStyle failureTextStyle(BuildContext context, bool isDark) =>
    Theme.of(context).textTheme.bodyMedium!.copyWith(
          fontSize: 13.sp,
          color: Colors.red,
        );

InputBorder appBorder({Color? borderColor}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(5.0.r),
      borderSide: BorderSide(
          color: borderColor ?? ColorPalette.primaryColor100, width: 1.r),
    );
