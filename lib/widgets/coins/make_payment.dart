// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/custom_widgets/receipent_button.dart';
import 'package:wallet/widgets/home/home_widget.dart';

enum ButtonActionType { next, cancel }

class MakePaymentScreen extends StatefulWidget {
  final double balance;
  final Map<String, String> body_;
  const MakePaymentScreen(
      {super.key, required this.body_, required this.balance});

  @override
  State<MakePaymentScreen> createState() => _MakePaymentState();
}

class _MakePaymentState extends State<MakePaymentScreen> {
  bool showCustomKeyboardMobile = false, showCustomKeyboardConfirmPin = false;
  TextEditingController _emailController = TextEditingController();
  final TextEditingController _invoiceRefController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? userEmail;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.body_['receiverEmail'] ?? "";
    _invoiceRefController.text = widget.body_['invoiceRef'] ?? "";
    _amountController.text = widget.body_['sendAmount'] ?? "";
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
                //backgroundColor: Colors.transparent,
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
                "BIX ${SharedResourcesManager.sharedResources_.coinType()}s - Make Payment",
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
          if (showCustomKeyboardMobile || showCustomKeyboardConfirmPin)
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
                        isDecimal: showCustomKeyboardMobile,
                        // showCustomKeyboardMobile==true?true:
                        onNumberpress: (dynamic value) {
                          if (showCustomKeyboardConfirmPin) {
                            if (_passWordController.text.length <= 7) {
                              _passWordController.text =
                                  '${_passWordController.text}$value';
                            }
                          } else {
                            _amountController.text =
                                NumKeypadHelper.parseDecimal(
                                    _amountController.text, value);
                            // _amountController.text =
                            //     '${_amountController.text}$value';
                          }

                          setState(() {});
                        },
                        onBackPress: () {
                          if (showCustomKeyboardConfirmPin) {
                            if (_passWordController.text.isNotEmpty) {
                              _passWordController.text =
                                  _passWordController.text.substring(
                                      0, _passWordController.text.length - 1);
                              // TextEditingController(
                              //     text: );
                            }
                          } else {
                            if (_amountController.text.isNotEmpty) {
                              _amountController.text = _amountController.text
                                  .substring(
                                      0, _amountController.text.length - 1);
                              // _amountController = TextEditingController(
                              //     text: _amountController.text.substring(
                              //         0, _amountController.text.length - 1));
                            }
                          }

                          setState(() {});
                        },
                        onClosePress: () {
                          setState(() {
                            showCustomKeyboardMobile = false;
                            showCustomKeyboardConfirmPin = false;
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
            hint: 'Receiver’s E-mail',
            maxLines: 1,
            onTap: () => _clearTheValues(),
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (_) => Validators.emailValidator(_!),
            suffix: ReceipeintButton(onTap: (_) {
              if (_ != null) {
                _emailController = TextEditingController(text: _);
                setState(() {});
              }
            })),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Invoice Reference (Optional)',
          onTap: () => _clearTheValues(),
          maxLines: 1,
          controller: _invoiceRefController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Amount to pay (BIX)',
          maxLines: 1,
          controller: _amountController,
          readOnly: true,
          showCursor: showCustomKeyboardMobile,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
          onTap: () {
            setState(() {
              showCustomKeyboardConfirmPin = false;
              showCustomKeyboardMobile = !showCustomKeyboardMobile;
              if (showCustomKeyboardConfirmPin) {
                // _focusNodeConfirmPin.requestFocus();
              }
            });
          }, //
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'PIN (8 digits)',
          controller: _passWordController,
          isObscure: true,
          readOnly: true,
          showCursor: showCustomKeyboardConfirmPin,
          keyboardType: TextInputType.number,
          // backgroundColor:Color.fromARGB(149, 8, 243, 67),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],

          validator: (_) => Validators.passwordValidator(_!),
          onTap: () {
            setState(() {
              showCustomKeyboardMobile = false;
              showCustomKeyboardConfirmPin = !showCustomKeyboardConfirmPin;
              if (showCustomKeyboardConfirmPin) {
                // _focusNodeConfirmPin.requestFocus();
              }
            });
          }, //
        ),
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
        _buildButtton(
          'Make Payment',
          () => _launchButtonActions(ButtonActionType.next),
        ),
        _buildButtton(
          'Cancel',
          () => _launchButtonActions(ButtonActionType.cancel),
        )
      ],
    );
  }

  _buildButtton(String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 100) / 2,
        decoration: BoxDecoration(
          color: ColorPalette.primaryColor100,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: ColorPalette.primaryColor100),
        ),
        child: Center(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  _createJSON(String sender) {
    Map<String, String> body = {
      'senderEmail': sender,
      'receiverEmail': _emailController.text,
      'sendAmount': double.parse(_amountController.text).toStringAsFixed(2),
      'txCost': '-',
      'sAFee': '-',
      'sOFee': '-',
      'recAmount': '-', // TODO: How to manage this ?
      'sender': 'mobile'
    };

    if ((_invoiceRefController.text ?? "") != "") {
      body['invoiceRef'] = _invoiceRefController.text;
    }
    return body;
  }

  _launchButtonActions(ButtonActionType action) {
    if (ButtonActionType.cancel == action) {
      Navigator.pop(context);
    } else {
      _processTransaction();
    }
  }

  void showMessageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 24),
          title: const Text('Error'),
          content: const Text('Insufficient balance !'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  _processTransaction() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      if (double.parse(_amountController.text.toString()) > widget.balance) {
        AppDialogImpl.showFailureDialog(
          context,
          () {
            Navigator.pop(context);
          },
          message1: 'Insufficient balance !',
          message2: 'Your current balance is ${widget.balance.toString()} . ',
        );
        return;
      }
      AppDialogImpl.showLoadingDialog(context);
      try {
        String fileData = await AuthDataSourceImpl.readFromFile();
        String storedEmail = fileData.split(',')[0];

        String encryptedPaassword = fileData.split(',')[1];
        String email =
            AppEncryter.decrypt(encryptedPaassword, _passWordController.text);
        if (email != storedEmail) {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          }, message1: 'Error', message2: 'Please enter correct PIN');

          return;
        }

        Map<String, String> updatedBody = _createJSON(storedEmail);

        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().wallet.bixCoinsMakePayment,
            body: updatedBody,
            responseConverter: (_) => _);
        Navigator.pop(context);
        if (data['status'] == "Info" || data['status'] == "Error") {
          if (data['status'] == "Info") {
            AppDialogImpl.showInfoDialog(
              context,
              () {
                Navigator.pop(context);
              },
              message1: data['messageLine1'],
              message2: data['messageLine2'],
            );
          } else {
            AppDialogImpl.showFailureDialog(
              context,
              () {
                Navigator.pop(context);
              },
              message1: data['messageLine1'],
              message2: data['messageLine2'],
            );
          }
        } else {
          AppDialogImpl.showSuccessDialog(
            context,
            () {
              _launchHomeWidget();
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
        }
      } on AppError catch (e) {
        Navigator.pop(context);
        AppDialogImpl.showFailureDialog(context, () {
          Navigator.pop(context);
        }, message1: e.message1, message2: e.message2);
      }
    }
  }

  _launchHomeWidget() {
    Route route = MaterialPageRoute(
        builder: (_) => const HomeWidget(
              currentPageIndex: 1,
            ));
    Navigator.pushAndRemoveUntil(
      context,
      route,
      (route) => false,
    );
  }

  _clearTheValues() {
    showCustomKeyboardConfirmPin = false;
    showCustomKeyboardMobile = false;
    setState(() {});
  }
}
