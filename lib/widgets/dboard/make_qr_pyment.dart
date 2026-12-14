// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';

import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/custom_widgets/receipent_button.dart';
import 'package:wallet/widgets/home/home_widget.dart';

enum ButtonActionType { next, cancel }

class QRMakePaymentScreen extends StatefulWidget {
  final double balance;
  final Map<String, String> body_;
  final bool readOnly;
  final String sourceTxID;
  final bool isFromQR;
  const QRMakePaymentScreen(
      {super.key,
      this.isFromQR = false,
      required this.body_,
      this.sourceTxID = '-',
      required this.balance,
      required this.readOnly});

  @override
  State<QRMakePaymentScreen> createState() => QRMakePaymentState();
}

class QRMakePaymentState extends State<QRMakePaymentScreen> {
  bool showCustomKeyboardMobile = false, showCustomKeyboardConfirmPin = false;
  TextEditingController _emailController = TextEditingController();
  TextEditingController _invoiceRefController = TextEditingController();
  TextEditingController _amountController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? userEmail;

  @override
  void initState() {
    super.initState();
    AppLogger.logMessage('${widget.body_}');
    _emailController = TextEditingController(text: widget.body_['email'] ?? "");
    _invoiceRefController =
        TextEditingController(text: widget.body_['invoiceRef'] ?? "");
    if (widget.isFromQR) {
      _amountController = TextEditingController(
          text: widget.body_['amount'] != null
              ? (double.tryParse(widget.body_['amount']!)
                      ?.toStringAsFixed(2) ??
                  widget.body_['amount'])
              : null);
    } else {
      _amountController = TextEditingController(
          text: widget.body_['amount'] != null
              ? (double.tryParse(widget.body_['amount']!)
                      ?.toStringAsFixed(2) ??
                  widget.body_['amount'])
              : null);
    }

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
                //backgroundColor: Colors.transparent,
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
                widget.isFromQR
                    ? "Make Payment"
                    : "BIX ${SharedResourcesManager.sharedResources_.coinType()}s - Make Payment",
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
                        // showCustomKeyboardMobile==true?true:
                        onNumberpress: (dynamic value) {
                          if (showCustomKeyboardConfirmPin) {
                            if (_passWordController.text.length <= 7) {
                              _passWordController.text =
                                  '${_passWordController.text}$value';
                            }
                          } else {
                            _amountController.text =
                                '${_amountController.text}$value';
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
            controller: _emailController,
            onTap: () => _clearTheValues(),
            keyboardType: TextInputType.emailAddress,
            validator: (_) => Validators.emailValidator(_!),
            readOnly: widget.readOnly,
            suffix: widget.readOnly
                ? null
                : ReceipeintButton(onTap: (_) {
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
          maxLines: 1,
          onTap: () => _clearTheValues(),
          controller: _invoiceRefController,
          keyboardType: TextInputType.text,
          // readOnly: widget.readOnly,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Amount to pay (BIX)',
          maxLines: 1,
          onTap: () => _clearTheValues(),
          controller: _amountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
          readOnly: widget.readOnly,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'PIN (8 digits)',
          controller: _passWordController,
          isObscure: true,
          readOnly: true,
          keyboardType: TextInputType.number,
          // backgroundColor:Color.fromARGB(149, 8, 243, 67),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],

          validator: (_) => Validators.emptyAmountValidator(_!),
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
        const Spacer(),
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
        width: (MediaQuery.sizeOf(context).width - 60.w) / 2,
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
    final String amount = double.parse(_amountController.text).toStringAsFixed(2);
    Map<String, String> body = {
      'senderEmail': sender,
      'receiverEmail': _emailController.text.trim(),
      'invoiceRef': _invoiceRefController.text.trim(),
      'txID': widget.sourceTxID.isEmpty ? '-' : widget.sourceTxID,
      'sendAmount': amount,
      'txCost': '0.00',
      'sAFee': '0.00',
      'sOFee': '0.00',
      'recAmount': amount,
      'sender': 'mobile'
    };
    return body;
  }

  _launchButtonActions(ButtonActionType action) {
    if (ButtonActionType.cancel == action) {
      Navigator.pop(context);
    } else {
      _processTransaction();
    }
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
        Map<String, String> updatedBody = _createJSON(email);
        if (email == storedEmail) {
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
        } else {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          }, message1: 'Error', message2: 'Please enter correct PIN');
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
