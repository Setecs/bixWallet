// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
//import 'package:wallet/widgets/coins/confirmtransaction.dart';
import 'package:wallet/widgets/dboard/qrcode_payment.dart';

enum ButtonActionType { next, cancel }

class RequestQRPaymentScreen extends StatefulWidget {
  final double balance;

  const RequestQRPaymentScreen({super.key, required this.balance});

  @override
  State<RequestQRPaymentScreen> createState() => _RequestQRPaymentState();
}

class _RequestQRPaymentState extends State<RequestQRPaymentScreen> {
  final TextEditingController _amountController = TextEditingController();
  bool showCustomKeyboard = false;
  final _formKey = GlobalKey<FormState>();
  String? userEmail;

  @override
  void initState() {
    super.initState();

    _getEmail();
  }

  _getEmail() async {
    userEmail =
        (await AuthDataSourceImpl.readFromFile()).toString().split(",")[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
              child: Column(
            children: [
              AppBar(
                leading: const SizedBox(),
                flexibleSpace: Image.asset(
                  SharedResourcesManager.sharedResources_.header(),
                  fit: BoxFit.fill,
                  width: MediaQuery.sizeOf(context).width,
                ),
              ),
              SizedBox(
                height: 30.h,
              ),
              Text(
                "Request Payment",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SizedBox(
                      width: MediaQuery.sizeOf(context).width,
                      child: addForm()),
                ),
              )
            ],
          )),
          if (showCustomKeyboard)
            Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  children: [
                    const Spacer(),
                    SafeArea(
                        child: Container(
                      color: Colors.grey.shade300,
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      width: MediaQuery.sizeOf(context).width,
                      child: NumericKeypad(
                        isSmall: true,
                        isDecimal: showCustomKeyboard,
                        onNumberpress: (dynamic value) {
                          _amountController.text = NumKeypadHelper.parseDecimal(_amountController.text,value);
                          // _amountController.text =
                          //     '${_amountController.text}$value';
                          setState(() {});
                        },
                        onBackPress: () {
                          if (_amountController.text.isNotEmpty) {
                            _amountController.text = _amountController.text
                                .substring(
                                    0, _amountController.text.length - 1);
                          }
                          setState(() {});
                        },
                        onClosePress: () {
                          setState(() {
                            showCustomKeyboard = false;
                          });
                        },
                      ),
                    )),
                  ],
                )),
        ],
      ),
    );
  }

  addForm() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 15.h,
        ),
        AppTextField(
          hint: 'Amount to pay (BIX)',
          maxLines: 1,
          readOnly: true,
                    
          showCursor: showCustomKeyboard,
          onTap: () {
            setState(() {
              showCustomKeyboard = !showCustomKeyboard;
            });
          },
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
        ),
        SizedBox(
          height: 20.h,
        ),
        /*Text(
                   "For local payment, display QR Code",
                   
                      style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(fontSize: 18,fontWeight: FontWeight.bold),
                    ),
                     SizedBox(
                  height: 15.h,
                ),*/
        Center(
            child: _buildButtton(
                "Display QR Code", displayQRCode, Colors.black, Colors.white)),
        /* SizedBox(
                  height: 7.h,
                ),
                Text(
                   "For remote payment, enter",
                   
                      style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(fontSize: 18,fontWeight: FontWeight.bold),
                    ),
                    Text(
                   "Receiver's E-mail and (Optional Invoice)",
                   
                      style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(fontSize: 18,fontWeight: FontWeight.bold),
                    ),
                     SizedBox(
                  height: 7.h,
                ),
                AppTextField(
                  hint: 'Receiver’s E-mail',
                  maxLines : 1,
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (_) => Validators.emailValidator(_!),                  
                ),
                 SizedBox(
                  height: 5.h,
                ),
                AppTextField(
                  hint: 'Invoice Reference (Optional)',
                  maxLines : 1,
                  controller: _invoiceRefController,
                  keyboardType: TextInputType.text,
                  
                ),
                 SizedBox(
                  height: 10.h,
                ),
                */
        SizedBox(
          height: 20.h,
        ),
        _addActions(),
      ]),
    );
  }

  _addActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        //_buildButtton('Request Payment', () => _launchButtonActions(ButtonActionType.next),Colors.white,ColorPalette.primaryColor100),
        _buildButtton(
            'Cancel',
            () => _launchButtonActions(ButtonActionType.cancel),
            Colors.white,
            ColorPalette.primaryColor100)
      ],
    );
  }

  _buildButtton(String title, GestureTapCallback onTap, Color textColor,
      Color backgroundColor) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 60.w) / 2,
        decoration: BoxDecoration(
          color: backgroundColor, //ColorPalette.primaryColor100 ,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: textColor), //ColorPalette.primaryColor100),
        ),
        child: Center(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: textColor, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  displayQRCode() async {
    if (_formKey.currentState!.validate()) {
      userEmail ??=
          (await AuthDataSourceImpl.readFromFile()).toString().split(",")[0];

      Map<String, String> body = {
        'receiverEmail': userEmail ?? "",
        'sendAmount': _amountController.text,
      };
      Route route = MaterialPageRoute(
          builder: (_) => QRCodePaymentScreen(
                body: body,
                balance: 1, //double.tryParse(_walletDetail[0].toString())??0,
              ));
      Navigator.push(context, route);
    }
  }

  _launchButtonActions(ButtonActionType action) {
    if (ButtonActionType.cancel == action) {
      Navigator.pop(context);
    } else {
      //_launchReviewScreen();
    }
  }

  _clearTheVallues() {
    setState(() {
      showCustomKeyboard = false;
    });
  }
}
