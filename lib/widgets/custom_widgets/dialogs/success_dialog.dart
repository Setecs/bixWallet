import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';

class AppDialogImpl {
  static showSuccessDialog(BuildContext context, GestureTapCallback onTap,
      {String? message1, String? message2, String? title}) {
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline_sharp,
                      size: 30.h,
                      color: const Color(0xFF90C615),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message1 ?? "Login successful !",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message2 ?? "Switch to Wallet Dashboard",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    AppSmallFilledButton(
                      text: title ?? 'OK',
                      onTap: onTap,
                    ),
                  ],
                ),
              ),
            ));
  }

  static showFailureDialog(
    BuildContext context,
    GestureTapCallback onTap, {
    String? message1,
    String? message2,
  }) {
    bool isExitPortal = false;
    if (message1 == 'Problems at the Wallet Portal !' ||
        message1 == 'Problems at the Portal') {
      isExitPortal = true;
    }
    // check for timeout exception using message here;

    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.cancel,
                      size: 30.h,
                      color: Colors.red,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message1 ?? "Error Logging In",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    if (message2 != null)
                      Text(
                        message2 ?? "Please enter correct PIN",
                        textAlign: TextAlign.center,
                      ),
                    SizedBox(
                      height: 20.h,
                    ),
                    AppSmallFilledButton(
                      text: 'OK',
                      onTap: isExitPortal ? ()=>exit(0): onTap,
                    ),
                  ],
                ),
              ),
            ));
  }

  static void showLoadingDialog(BuildContext context,
      {GestureTapCallback? onTap, String? message}) {
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) {
          return WillPopScope(
            onWillPop: () {
              return Future.value(false);
            },
            child: Dialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              child: Padding(
                padding: EdgeInsets.all(15.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                        height: 40.h,
                        width: 40.h,
                        child: CircularProgressIndicator(
                          color: ColorPalette.primaryColor100,
                        )),
                    SizedBox(
                      height: 20.h,
                    ),
                    const Text('Please wait...')
                  ],
                ),
              ),
            ),
          );
        });
  }

  //====================================================
  static showInfoDialog(
    BuildContext context,
    GestureTapCallback onTap, {
    String? message1,
    String? message2,
  }) {
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info,
                      size: 30.h,
                      color: const Color.fromARGB(255, 28, 3, 245),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message1 ?? "Login successful !",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message2 ?? "Switch to Wallet Dashboard",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    AppSmallFilledButton(
                      text: 'OK',
                      onTap: onTap,
                    ),
                  ],
                ),
              ),
            ));
  }

  static showInfoDialogBankAccount(
    BuildContext context,
    GestureTapCallback onTap, {
    String? message1,
    String? message2,
    String? data,
  }) {
    final List<String> account = cardDetailParts(data);
    String? routingNumber = account[2];
    String? bankAccount = account[3];
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Bank Account",
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          color: Colors.black,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Routing No:" + routingNumber.toString()),
                          SizedBox(
                            height: 5.h,
                          ),
                          Text("Account No:" + bankAccount.toString()),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                          vertical: 10.h, horizontal: 10.h),
                      color: ColorPalette.primaryColor100.withOpacity(0.2),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.info,
                            size: 30.h,
                            color: const Color.fromARGB(255, 28, 3, 245),
                          ),
                          SizedBox(
                            height: 5.h,
                          ),
                          Text(
                            message1 ?? "Login successful !",
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 5.h,
                          ),
                          Text(
                            message2 ?? "Switch to Wallet Dashboard",
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            height: 20.h,
                          ),
                          AppSmallFilledButton(
                            text: 'OK',
                            onTap: onTap,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ));
  }

  static List<String> cardDetailParts(String? data) {
    final List<String> parts = (data ?? '').split(';');
    return List<String>.generate(
        5, (i) => i < parts.length ? parts[i].trim() : '');
  }

  static showInfoDialogBankCard(
    BuildContext context,
    GestureTapCallback onTap, {
    String? message1,
    String? message2,
    String? data,
  }) {
    final List<String> card = cardDetailParts(data);
    String? cardNumber = card[1];
    String? expDate =
        '${card[2]}/${card[3].length >= 4 ? card[3].substring(2, 4) : card[3]}';
    String? cvv = card[4];
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Container(
                  // color: Colors.pink,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        "Bank Card",
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            color: Colors.black,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.bold),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Card No:" + cardNumber.toString()),
                            SizedBox(
                              height: 5.h,
                            ),
                            Text("Exp Date:" + expDate.toString()),
                            SizedBox(
                              height: 5.h,
                            ),
                            Text("CVV:" + cvv.toString()),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 10.h,
                      ),
                      Container(
                        // margin: EdgeInsets.symmetric(
                        //   horizontal: 20.w
                        // ),
                        padding: EdgeInsets.symmetric(
                            vertical: 10.h, horizontal: 30.h),
                        color: ColorPalette.primaryColor100.withOpacity(0.2),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.info,
                              size: 30.h,
                              color: const Color.fromARGB(255, 28, 3, 245),
                            ),
                            SizedBox(
                              height: 5.h,
                            ),
                            Text(
                              message1 ?? "Login successful !",
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(
                              height: 5.h,
                            ),
                            Text(
                              message2 ?? "Switch to Wallet Dashboard",
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(
                              height: 20.h,
                            ),
                            AppSmallFilledButton(
                              text: 'OK',
                              onTap: onTap,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ));
  }

  //====================================================
  static showOptionDialog(
    BuildContext context,
    GestureTapCallback onTapOK,
    GestureTapCallback onTapCancel, {
    String? message1,
    String? message2,
  }) {
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.info,
                      size: 30.h,
                      color: const Color.fromARGB(255, 28, 3, 245),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message1 ?? "Login successful !",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message2 ?? "Switch to Wallet Dashboard",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          AppSmallFilledButton(
                            text: 'Yes',
                            onTap: onTapOK,
                          ),
                          AppSmallFilledButton(
                            text: 'No',
                            onTap: onTapCancel,
                          ),
                        ]),
                  ],
                ),
              ),
            ));
  }

  static showOptionDialogBankAccount(BuildContext context,
      GestureTapCallback onTapOK, GestureTapCallback onTapCancel,
      {String? message1, String? message2, String? data}) {
    final List<String> account = cardDetailParts(data);
    String? routingNumber = account[2];
    String? bankAccount = account[3];
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  "Bank Account",
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.black,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Routing No:" + routingNumber.toString()),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text("Account No:" + bankAccount.toString()),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.h),
                  color: ColorPalette.primaryColor100.withOpacity(0.2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info,
                        size: 30.h,
                        color: const Color.fromARGB(255, 28, 3, 245),
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text(
                        message1 ?? "Login successful !",
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text(
                        message2 ?? "Switch to Wallet Dashboard",
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 20.h,
                      ),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            AppSmallFilledButton(
                              text: 'Yes',
                              onTap: onTapOK,
                            ),
                            AppSmallFilledButton(
                              text: 'No',
                              onTap: onTapCancel,
                            ),
                          ]),
                    ],
                  ),
                ),
              ]),
            )));
  }

  static showOptionDialogBankCard(BuildContext context,
      GestureTapCallback onTapOK, GestureTapCallback onTapCancel,
      {String? message1, String? message2, String? data}) {
    final List<String> card = cardDetailParts(data);
    String? cardNumber = card[1];
    String? expDate =
        '${card[2]}/${card[3].length >= 4 ? card[3].substring(2, 4) : card[3]}';
    String? cvv = card[4];
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(
                  "Bank Card",
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: Colors.black,
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Card No:" + cardNumber.toString()),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text("Exp Date:" + expDate.toString()),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text("CVV:" + cvv.toString()),
                    ],
                  ),
                ),
                SizedBox(
                  height: 10.h,
                ),
                Container(
                  padding:
                      EdgeInsets.symmetric(vertical: 10.h, horizontal: 10.h),
                  color: ColorPalette.primaryColor100.withOpacity(0.2),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.info,
                        size: 30.h,
                        color: const Color.fromARGB(255, 28, 3, 245),
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text(
                        message1 ?? "Login successful !",
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      Text(
                        message2 ?? "Switch to Wallet Dashboard",
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(
                        height: 20.h,
                      ),
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            AppSmallFilledButton(
                              text: 'Yes',
                              onTap: onTapOK,
                            ),
                            AppSmallFilledButton(
                              text: 'No',
                              onTap: onTapCancel,
                            ),
                          ]),
                    ],
                  ),
                ),
              ]),
            )));
  }

  static showWebLoginDialog(
    BuildContext context,
    GestureTapCallback onTapOK,
    GestureTapCallback onTapCancel, {
    String? message1,
    String? message2,
  }) {
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //  Icon(
                    //   Icons.info,
                    //   size: 30.h,
                    //   color:  const Color.fromARGB(255, 28, 3, 245),
                    // ),
                    // SizedBox(
                    //   height: 5.h,
                    // ),
                    Text(
                      message1 ?? "Login successful !",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message2 ?? "Switch to Wallet Dashboard",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          AppSmallFilledButton(
                            text: 'OK',
                            onTap: onTapOK,
                          ),
                          AppSmallFilledButton(
                            text: 'Cancel',
                            onTap: onTapCancel,
                          ),
                        ]),
                  ],
                ),
              ),
            ));
  }

  static showRegisterLoginDialog(
    BuildContext context,
    GestureTapCallback onTapOK,
    GestureTapCallback onTapCancel, {
    String? message1,
    String? message2,
  }) {
    showDialog(
        context: context,
        builder: (_) => Dialog(
              insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5.0.r))),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 30.h, horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    //  Icon(
                    //   Icons.info,
                    //   size: 30.h,
                    //   color:  const Color.fromARGB(255, 28, 3, 245),
                    // ),
                    // SizedBox(
                    //   height: 5.h,
                    // ),
                    Text(
                      message1 ?? "Login successful !",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      message2 ?? "Switch to Wallet Dashboard",
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(
                      height: 20.h,
                    ),
                    Row(
                        // mainAxisAlignment : MainAxisAlignment.spaceEvenly,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppSmallFilledButton(
                            // width: 80.w,
                            text: 'Edit',
                            padding: 15.w,
                            onTap: onTapOK,
                          ),
                          SizedBox(
                            width: 15.w,
                          ),
                          AppSmallFilledButton(
                            // width: 100.w,
                            padding: 10.w,
                            text: 'Register',
                            onTap: onTapCancel,
                          ),
                        ]),
                  ],
                ),
              ),
            ));
  }
}
