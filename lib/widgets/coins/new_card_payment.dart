// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/credentials/address_model.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/logger/app_logger.dart';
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

class NewCardPayment extends StatefulWidget {
  const NewCardPayment({super.key});

  @override
  State<NewCardPayment> createState() => _RegisterCardState();
}

class _RegisterCardState extends State<NewCardPayment> {
  bool showCustomKeyboardSaleAmount = false,
      showCustomKeyboardTipAmount = false;
  bool showCustomKeyboardCardNumber = false,
      showCustomKeyboardExpiryMonth = false;
  bool showCustomKeyboardExpiryYear = false, showCustomKeyboardCVV = false;
  bool showCustomKeyboardPassword = false;
  TextEditingController _receiverEmailController = TextEditingController();
  final TextEditingController _invocieController = TextEditingController();
  final TextEditingController _saleAmountController = TextEditingController();
  final TextEditingController _tipAmountController = TextEditingController();
  final TextEditingController _cardOwnerController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _mmController = TextEditingController();
  final TextEditingController _yyController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? userEmail;
  String? _selectedOption;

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
          GestureDetector(
            onTap: () => FocusScope.of(context).unfocus(),
            child: SafeArea(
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
                Container(
                  height: 30.h,
                ),
                Text(
                  "New Card Payment",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.only(
                        bottom: isCustomKeypadActive() ? 190.h : 0,
                        left: 20.w,
                        right: 20.w),
                    child: SizedBox(
                        width: MediaQuery.sizeOf(context).width,
                        child: addForm()),
                  ),
                )
              ],
            )),
          ),
          _buildNumpad(),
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
            hint: 'Receiver\'s Email',
            maxLines: 1,
            onTap: () => _clearTheValues(),
            controller: _receiverEmailController,
            keyboardType: TextInputType.emailAddress,
            validator: (_) => Validators.emailValidator(_!),
            textInputAction: TextInputAction.next,
            suffix: ReceipeintButton(onTap: (_) {
              if (_ != null) {
                _receiverEmailController = TextEditingController(text: _);
                setState(() {});
              }
            })),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Invoice/Reference',
          onTap: () => _clearTheValues(),
          maxLines: 1,
          controller: _invocieController,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Sale Amount (\$)',
          maxLines: 1,
          readOnly: true,
          showCursor: true,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardSaleAmount;
              _clearTheValues();
              showCustomKeyboardSaleAmount = !temp;
            });
          },
          controller: _saleAmountController,
          keyboardType: TextInputType.number,
          validator: (_) => Validators.emptyValidator(_!),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Tip Amount (\$)',
          maxLines: 1,
          readOnly: true,
          showCursor: true,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardTipAmount;
              _clearTheValues();
              showCustomKeyboardTipAmount = !temp;
            });
          },
          controller: _tipAmountController,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        // AppTextField(
        //   hint: 'BIX Card Name (No special chars)',
        //   maxLines: 1,
        //   controller: _cardNameController,
        //   keyboardType: TextInputType.text,
        //   validator: (_) => Validators.emptyValidator(_!),
        //   textInputAction: TextInputAction.next,
        // ),
        // SizedBox(
        //   height: 5.h,
        // ),
        AppTextField(
          hint: 'Name on the Card / Card Owner',
          maxLines: 1,
          controller: _cardOwnerController,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.next,
          onTap: () => _clearTheValues(),
        ),
        SizedBox(
          height: 5.h,
        ),
        // AppTextField(
        //   hint: 'Company',
        //   maxLines: 1,
        //   controller: _companyController,
        //   keyboardType: TextInputType.text,
        //   // validator: (_) => Validators.emptyValidator(_!),
        //   textInputAction: TextInputAction.next,
        // ),
        // SizedBox(
        //   height: 5.h,
        // ),
        AppTextField(
          hint: 'Card Number',
          maxLines: 1,
          controller: _cardNumberController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(16)
          ],
          readOnly: true,
          showCursor: true,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardCardNumber;
              _clearTheValues();
              showCustomKeyboardCardNumber = !temp;
            });
          },
          validator: (_) => Validators.emptyValidator(_!),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        Row(children: [
          Text(
            'Expiration:',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(
            width: 15.w,
          ),
          SizedBox(
            width: 65.w,
            child: AppTextField(
              hint: 'MM',
              readOnly: true,
              showCursor: true,
              onTap: () {
                setState(() {
                  var temp = showCustomKeyboardExpiryMonth;
                  _clearTheValues();
                  showCustomKeyboardExpiryMonth = !temp;
                });
              },
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2)
              ],
              textAlign: TextAlign.center,
              maxLines: 1,
              controller: _mmController,
              keyboardType: TextInputType.number,
              validator: (_) => Validators.emptyAmountValidator(_!),
              textInputAction: TextInputAction.next,
            ),
          ),
          SizedBox(
            width: 15.w,
          ),
          SizedBox(
            width: 65.w,
            child: AppTextField(
              hint: 'YY',
              readOnly: true,
              showCursor: true,
              onTap: () {
                setState(() {
                  var temp = showCustomKeyboardExpiryYear;
                  _clearTheValues();
                  showCustomKeyboardExpiryYear = !temp;
                });
              },
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4)
              ],
              maxLines: 1,
              textAlign: TextAlign.center,
              controller: _yyController,
              keyboardType: TextInputType.number,
              validator: (_) => Validators.emptyAmountValidator(_!),
              textInputAction: TextInputAction.next,
            ),
          ),
          SizedBox(
            width: 15.w,
          )
        ]),
        SizedBox(
          height: 5.h,
        ),
        Row(children: [
          Text(
            'CVV Code:',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(
            width: 15.w,
          ),
          SizedBox(
            width: 65.w,
            child: AppTextField(
              hint: 'CVV',
              readOnly: true,
              showCursor: true,
              onTap: () {
                setState(() {
                  var temp = showCustomKeyboardCVV;
                  _clearTheValues();
                  showCustomKeyboardCVV = !temp;
                });
              },
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(3)
              ],
              maxLines: 1,
              textAlign: TextAlign.center,
              controller: _cvvController,
              keyboardType: TextInputType.number,
              validator: (_) => Validators.emptyAmountValidator(_!),
              textInputAction: TextInputAction.next,
            ),
          )
        ]),
        SizedBox(
          height: 5.h,
        ),
        Row(children: [
          Text(
            'Card Type:',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontWeight: FontWeight.bold),
          ),
          SizedBox(
            width: 15.w,
          ),
          Radio(
              value: 'Credit',
              groupValue: _selectedOption,
              onChanged: (String? value) {
                setState(() {
                  _selectedOption = value;
                });
              }),
          Text(
            'Credit',
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontSize: 16, fontWeight: FontWeight.normal),
          ),
          Radio(
              value: 'Debit',
              groupValue: _selectedOption,
              onChanged: (String? value) {
                setState(() {
                  _selectedOption = value;
                });
              }),
          Text(
            'Debit',
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontSize: 16, fontWeight: FontWeight.normal),
          ),
        ]),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'PIN (8 digits)',
          controller: _passWordController,
          readOnly: true,
          showCursor: true,
          isObscure: true,
          keyboardType: TextInputType.number,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardPassword;
              _clearTheValues();
              showCustomKeyboardPassword = !temp;
            });
          },
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],
          validator: (_) => Validators.passwordValidator(_!),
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

  _createJSON(String sender, Address? address, String? mobileNumber) {
    if (_selectedOption == null || _selectedOption!.isEmpty) {
      _selectedOption = "";
    }

    Map<String, String> body = {
      'senderEmail': sender,
      'receiverEmail': _receiverEmailController.text,
      'invoiceRef':
          _invocieController.text.isEmpty ? "-" : _invocieController.text,
      'sendAmount': _saleAmountController.text.isNotEmpty
          ? double.parse(_saleAmountController.text).toStringAsFixed(2)
          // '${_saleAmountController.text}.00'
          : "-",
      'tipAmount': _tipAmountController.text.isNotEmpty
          ? double.parse(_tipAmountController.text).toStringAsFixed(2)
          // _tipAmountController.text
          : "-",
      'recAmount': '-',
      'cardOwner': _cardOwnerController.text,
      'txCost': '-',
      'sAFee': '-',
      'sOFee': '-',
      // 'sendAmount': '-',
      'cardNumber': _cardNumberController.text,
      'cardCVV': _cvvController.text,
      'expirationMonth': _mmController.text,
      'expirationYear': '20${_yyController.text}',
      'cardType': _selectedOption!.toLowerCase().toString(),
      'sender': 'mobile',
      'cardProcessor': 'nuvei',
      'address1': address!.address1, //'5801 Nicholson Ln',
      'address2': address.address2,
      'city': address.city,
      'state': address.state,
      'zipCode': address.zipCode,
      'country': address.country,
      'phone': mobileNumber == null ? "" : mobileNumber.toString(),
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
      if (_selectedOption == null || _selectedOption!.isEmpty) {
        AppDialogImpl.showFailureDialog(
          context,
          () {
            Navigator.pop(context);
          },
          message1: 'Card type selection !',
          message2: 'Please select card type. ',
        );
        return;
      }
      //===================================================

      //===================================================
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

        // Handling Address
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
                "Please login on http://www.demo.bixwallet.com and register address !",
          );
          return;
        }
        String? mobileNumber = await DataExtractor.extractMobile();
        Map<String, String> updatedBody =
            _createJSON(storedEmail, address, mobileNumber);
        AppLogger.logMessage(updatedBody.toString());
        //============================================================
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().wallet.bankCardsCardPayment,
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
          // Store card here
          // String secureCard = data['data'][0];
          AppLogger.logMessage(
              "*****************************************************");
          // AppLogger.logMessage(secureCard);
          // CredentialDataSourceImpl.writeToFile(
          //     PersistenceResources.bankCard, data['data'][0]);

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
              currentPageIndex: 0,
            ));
    Navigator.pushAndRemoveUntil(
      context,
      route,
      (route) => false,
    );
  }

  _clearTheValues() {
    showCustomKeyboardSaleAmount = false;
    showCustomKeyboardTipAmount = false;
    showCustomKeyboardCardNumber = false;
    showCustomKeyboardExpiryMonth = false;
    showCustomKeyboardExpiryYear = false;
    showCustomKeyboardCVV = false;
    showCustomKeyboardPassword = false;
    setState(() {});
  }

  bool isCustomKeypadActive() {
    return showCustomKeyboardSaleAmount ||
        showCustomKeyboardTipAmount ||
        showCustomKeyboardCardNumber ||
        showCustomKeyboardExpiryMonth ||
        showCustomKeyboardExpiryYear ||
        showCustomKeyboardCVV ||
        showCustomKeyboardPassword;
  }

  _buildNumpad() {
    return (showCustomKeyboardSaleAmount ||
            showCustomKeyboardTipAmount ||
            showCustomKeyboardCardNumber ||
            showCustomKeyboardExpiryMonth ||
            showCustomKeyboardExpiryYear ||
            showCustomKeyboardCVV ||
            showCustomKeyboardPassword)
        ? Align(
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
                    isDecimal: showCustomKeyboardSaleAmount ||
                        showCustomKeyboardTipAmount,
                    onNumberpress: (dynamic value) {
                      if (showCustomKeyboardSaleAmount) {
                        _saleAmountController.text =
                            NumKeypadHelper.parseDecimal(
                                _saleAmountController.text, value);
                        // _saleAmountController.text =
                        //     '${_saleAmountController.text}$value';
                      } else if (showCustomKeyboardTipAmount) {
                        _tipAmountController.text =
                            NumKeypadHelper.parseDecimal(
                                _tipAmountController.text, value);
                        // _tipAmountController.text =
                        //     '${_tipAmountController.text}$value';
                      } else if (showCustomKeyboardCardNumber) {
                        if (_cardNumberController.text.length <= 15) {
                          _cardNumberController.text =
                              '${_cardNumberController.text}$value';
                        }
                      } else if (showCustomKeyboardExpiryMonth) {
                        if (_mmController.text.length <= 1) {
                          _mmController.text = '${_mmController.text}$value';
                        }
                      } else if (showCustomKeyboardExpiryYear) {
                        if (_yyController.text.length <= 1) {
                          _yyController.text = '${_yyController.text}$value';
                        }
                      } else if (showCustomKeyboardCVV) {
                        if (_cvvController.text.length <= 2) {
                          _cvvController.text = '${_cvvController.text}$value';
                        }
                      } else if (showCustomKeyboardPassword) {
                        if (_passWordController.text.length <= 7) {
                          _passWordController.text =
                              '${_passWordController.text}$value';
                        }
                      } else {
                        // _amountController.text =
                        //     '${_amountController.text}$value';
                      }

                      setState(() {});
                    },
                    onBackPress: () {
                      if (showCustomKeyboardSaleAmount) {
                        if (_saleAmountController.text.isNotEmpty) {
                          _saleAmountController.text =
                              _saleAmountController.text.substring(
                                  0, _saleAmountController.text.length - 1);
                        }
                      } else if (showCustomKeyboardTipAmount) {
                        if (_tipAmountController.text.isNotEmpty) {
                          _tipAmountController.text = _tipAmountController.text
                              .substring(
                                  0, _tipAmountController.text.length - 1);
                        }
                      }
                      // if (showCustomKeyboardCardNumber) {
                      //   if (_cardNumberController.text.isNotEmpty) {
                      //     _cardNumberController.text = _cardNumberController.text
                      //         .substring(
                      //             0, _cardNumberController.text.length - 1);
                      //   }
                      // }
                      if (showCustomKeyboardCardNumber) {
                        if (_cardNumberController.text.isNotEmpty) {
                          _cardNumberController.text =
                              _cardNumberController.text.substring(
                                  0, _cardNumberController.text.length - 1);
                        }
                      }
                      if (showCustomKeyboardExpiryMonth) {
                        if (_mmController.text.isNotEmpty) {
                          _mmController.text = _mmController.text
                              .substring(0, _mmController.text.length - 1);
                        }
                      }
                      if (showCustomKeyboardExpiryYear) {
                        if (_yyController.text.isNotEmpty) {
                          _yyController.text = _yyController.text
                              .substring(0, _yyController.text.length - 1);
                        }
                      }
                      if (showCustomKeyboardCVV) {
                        if (_cvvController.text.isNotEmpty) {
                          _cvvController.text = _cvvController.text
                              .substring(0, _cvvController.text.length - 1);
                        }
                      }
                      if (showCustomKeyboardPassword) {
                        if (_passWordController.text.isNotEmpty) {
                          _passWordController.text = _passWordController.text
                              .substring(
                                  0, _passWordController.text.length - 1);
                        }
                      } else {}

                      setState(() {});
                    },
                    onClosePress: () {
                      _clearTheValues();
                    },
                  ),
                )),
              ],
            ))
        : SizedBox();
  }
}
