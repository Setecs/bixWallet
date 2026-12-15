// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/credentials/address_model.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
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

enum TransactionType { card, bank, both }

class StoredDataMakePaymentScreen extends StatefulWidget {
  final bool isFromQR;
  final double balance;
  final Map<String, String> body_;
  final String sourceTxID;
  final String bankaccountname;
  final TransactionType transactionType;
  const StoredDataMakePaymentScreen(
      {super.key,
      required this.body_,
      this.isFromQR = false,
      required this.balance,
      required this.bankaccountname,
      this.sourceTxID = '-',
      required this.transactionType});

  @override
  State<StoredDataMakePaymentScreen> createState() =>
      _StoredDataMakePaymentState();
}

class _StoredDataMakePaymentState extends State<StoredDataMakePaymentScreen> {
  bool isDecimal = false;
  bool showCustomKeyboardMobile = false, showCustomKeyboardConfirmPin = false;
  final TextEditingController _bankAccountNameController =
      TextEditingController();
  TextEditingController _emailController = TextEditingController();
  final TextEditingController _invoiceRefController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? userEmail;
  bool isReadOnly = false;

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.body_['receiverEmail'] ?? "";
    _invoiceRefController.text = widget.body_['invoiceRef'] ?? "";
    if (widget.isFromQR) {
      _amountController.text = widget.body_['sendAmount'] != null
          ? double.parse(widget.body_['sendAmount']!).toStringAsFixed(2)
          : "";
      // '${widget.body_['sendAmount']}.00' ?? "";
    } else {
      _amountController.text = widget.body_['sendAmount'] != null
          ? double.parse(widget.body_['sendAmount']!).toStringAsFixed(2)
          : "";
    }
    // _amountController.text = widget.body_['sendAmount'] ?? "";
    _bankAccountNameController.text =
        widget.transactionType == TransactionType.both
            ? ' '
            : widget.bankaccountname;

    _getEmail();
    String? email = widget.body_['receiverEmail'];
    if (email != null && email != '') {
      isReadOnly = true;
    }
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
                widget.isFromQR
                    ? 'Make Payment'
                    : widget.transactionType == TransactionType.both
                        ? 'Bank Cards / Account - Make Payment'
                        : widget.transactionType == TransactionType.bank
                            ? 'Bank Account - Make Payment'
                            : 'Stored Card Payment',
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
                        // showCustomKeyboardMobile == true ? true : false,
                        // showCustomKeyboardMobile==true?true:
                        onNumberpress: (dynamic value) {
                          if (showCustomKeyboardConfirmPin) {
                            // _passWordController = TextEditingController(
                            //     text:
                            //         '${_passWordController.text}$value');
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
        addTitle(),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
            hint: 'Receiver’s E-mail',
            onTap: () => _clearTheValues(),
            maxLines: 1,
            readOnly: isReadOnly,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (_) => Validators.emailValidator(_!),
            suffix: isReadOnly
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
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Amount to pay (BIX)',
          maxLines: 1,
          readOnly: true,
          showCursor: true,
          controller: _amountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
          onTap: isReadOnly
              ? null
              : () {
                  showCustomKeyboardConfirmPin = false;
                  showCustomKeyboardMobile = !showCustomKeyboardMobile;
                  setState(() {});
                }, //handleFocuse(),
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'PIN (8 digits)',
          showCursor: true,
          controller: _passWordController,
          isObscure: true,
          readOnly: true,
          keyboardType: TextInputType.number,
          // backgroundColor:Color.fromARGB(149, 8, 243, 67),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],

          validator: (_) => Validators.passwordValidator(_!),
          onTap: () {
            showCustomKeyboardMobile = false;
            showCustomKeyboardConfirmPin = !showCustomKeyboardConfirmPin;
            if (showCustomKeyboardConfirmPin) {
              // _focusNodeConfirmPin.requestFocus();
            }
            setState(() {});
          }, //handleFocuse(),
        ),
        SizedBox(
          height: 20.h,
        ),
        _addActions(),
      ]),
    );
  }

  addTitle() {
    if (widget.transactionType == TransactionType.both) {
      return SizedBox(
        height: 1.h,
      );
    } else {
      return AppTextField(
        hint: widget.transactionType == TransactionType.bank
            ? 'Bank Account Name'
            : 'Bank Card Name',
        maxLines: 1,
        controller: _bankAccountNameController,
        keyboardType: TextInputType.text,
        //validator: (_) => Validators.emailValidator(_!),
        readOnly: true,
      );
    }
  }

  _buildTitlebar(String value) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
        ),
      ],
    );
  }

  _addActions() {
    if (widget.transactionType == TransactionType.both) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildButtton(
            'Pay with Bank Account',
            () => _launchButtonActions(ButtonActionType.next, true),
          ),
          _buildButtton(
            'Pay with Bank Card',
            () => _launchButtonActions(ButtonActionType.next, false),
          ),
          _buildButtton(
            'Cancel',
            () => _launchButtonActions(ButtonActionType.cancel, false),
          )
        ],
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildButtton(
            'Make Payment',
            () => _launchButtonActions(ButtonActionType.next,
                widget.transactionType == TransactionType.bank ? true : false),
          ),
          _buildButtton(
            'Cancel',
            () => _launchButtonActions(ButtonActionType.cancel, false),
          )
        ],
      );
    }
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

  _createJSON(String sender, Address? address, String? mobileNumber,
      String data, bool isBank, Map<String, String> finFields) {
    Map<String, String> body = {
      'senderEmail': sender,
      'receiverEmail': _emailController.text,
      'sendAmount': double.parse(_amountController.text).toStringAsFixed(2),
      'txCost': '-',
      'sAFee': '-',
      'sOFee': '-',
      'recAmount': '-',
      'sender': 'mobile',
      'address1': address!.address1, //'5801 Nicholson Ln',
      'address2': address.address2,
      'city': address.city,
      'state': address.state,
      'zipCode': address.zipCode,
      'country': address.country,
      'sourceTxID': widget.sourceTxID
    };

    if ((_invoiceRefController.text ?? "") != "") {
      body['invoiceRef'] = _invoiceRefController.text;
    }

    body['phone'] = mobileNumber == null ? "" : mobileNumber.toString();
    if (isBank) {
      body['bankAccountData'] = data;
    } else {
      body['bankCardData'] = data;
    }
    body.addAll(finFields);
    return body;
  }

  _launchButtonActions(ButtonActionType action, bool isBank) {
    if (ButtonActionType.cancel == action) {
      Navigator.pop(context);
    } else {
      _processTransaction(isBank);
    }
  }

  _processTransaction(bool isBank) async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      /*if(double.parse(_amountController.text.toString()) > widget.balance) {
        AppDialogImpl.showFailureDialog(
              context,
              () {
                Navigator.pop(context);
              },
              message1: 'Insufficient balance !',
              message2: 'Your current balance is ${widget.balance.toString()} . ',
            );
            return;
      }*/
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
        //===========================================================
        Address? address = await DataExtractor.extractAddress();
        if (address == null) {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
            },
            message1: "Not found ",
            message2:
                "Please login on https://bixportal.com and register address !",
          );
          return;
        }

        String? mobileNumber = await DataExtractor.extractMobile();
        String findata = isBank
            ? await CredentialDataSourceImpl.readFromFile(
                PersistenceResources.bankAccount)
            : await CredentialDataSourceImpl.readFromFile(
                PersistenceResources.bankCard);
        Map<String, String>? finFields = isBank
            ? await FinancialData.bankAccountFields()
            : await FinancialData.cardFields(isDebit: false);
        if (finFields == null) {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
            },
            message1: isBank
                ? 'Bank Account data not found !'
                : 'Credit Card data not found !',
            message2: isBank
                ? 'Delete Bank Account and register it again.'
                : 'Delete Credit Card and register it again.',
          );
          return;
        }
        Map<String, String> updatedBody = _createJSON(
            storedEmail, address, mobileNumber, findata, isBank, finFields);

        //===============================================================
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: isBank
                ? ApiEndpointProvider().wallet.bankAccountsMakePayment
                : ApiEndpointProvider().wallet.bankCardsMakePayment,
            body: updatedBody,
            responseConverter: (_) => _);
        print("Hi $data");
        Navigator.pop(context);
        if (data['status'] == "Error") {
          AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
        } else if (data['status'] == "Info") {
          AppDialogImpl.showInfoDialog(
            context,
            () {
              Navigator.pop(context);
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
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
