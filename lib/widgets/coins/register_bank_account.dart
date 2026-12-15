// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scalable_ocr/flutter_scalable_ocr.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/credentials/address_model.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/ocr_scanner.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/home/home_widget.dart';

enum ButtonActionType { next, cancel }

class RegisterBankAccountScreen extends StatefulWidget {
  const RegisterBankAccountScreen({super.key});

  @override
  State<RegisterBankAccountScreen> createState() => _RegisterBankAccountState();
}

class _RegisterBankAccountState extends State<RegisterBankAccountScreen> {
  bool showCustomKeyboardRoutingNumber = false,
      showCustomKeyboardTipAmount = false;
  bool showCustomKeyboardCardNumber = false,
      showCustomKeyboardExpiryMonth = false;
  bool showCustomKeyboardExpiryYear = false, showCustomKeyboardCVV = false;
  bool showCustomKeyboardPassword = false;
  final TextEditingController _accountNameController = TextEditingController();
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _accountOwnerController = TextEditingController();
  final TextEditingController _routingNumberController =
      TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? userEmail;
  String? _selectedOption = "";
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
                "Register Bank Account",
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                      bottom: isCustomKeypadActive() ? 170.h : 0,
                      left: 20.w,
                      right: 20.w),
                  child: SizedBox(
                      width: MediaQuery.sizeOf(context).width,
                      child: addForm()),
                ),
              )
            ],
          )),
          _buildNumpad()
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
          hint: 'Account Name (No special chars)',
          maxLines: 1,
          onTap: () => _clearTheValues(),
          controller: _accountNameController,
          keyboardType: TextInputType.text,
          validator: (_) => Validators.emptyValidator(_!),
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'The Name of the Bank',
          onTap: () => _clearTheValues(),
          maxLines: 1,
          controller: _bankNameController,
          keyboardType: TextInputType.text,
          validator: (_) => Validators.emptyValidator(_!),
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Bank Account Owner',
          onTap: () => _clearTheValues(),
          maxLines: 1,
          controller: _accountOwnerController,
          keyboardType: TextInputType.text,
          validator: (_) => Validators.emptyValidator(_!),
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Routing Number (from Check)',
          maxLines: 1,
          readOnly: true,
          showCursor: true,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardRoutingNumber;
              _clearTheValues();
              showCustomKeyboardRoutingNumber = !temp;
            });
          },
          controller: _routingNumberController,
          keyboardType: TextInputType.number,
          validator: (_) => Validators.routinNumberValidator(_!),
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Account Number (from Check)',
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
          controller: _accountNumberController,
          keyboardType: TextInputType.number,
          validator: (_) => Validators.emptyValidator(_!),
        ),
        // SizedBox(
        //   height: 5.h,
        // ),
        // _buildButtto1n('Scan Routing Number', () {
        //   OCRScanner.show(context, (getScannedText) {
        //     if (getScannedText.toString().replaceAll(' ', '').length == 9) {
        //       // Navigator.pop(context);
        //       showDialog(
        //           context: context,
        //           builder: (_) {
        //             return Dialog(
        //               child: Text(
        //                   'RN is ${getScannedText.toString().replaceAll(' ', '')}'),
        //             );
        //           });
        //     }
        //   });
        // }),

        Row(children: [
          Text(
            'Type:',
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
              value: 'Checking',
              groupValue: _selectedOption,
              onChanged: (String? value) {
                setState(() {
                  _selectedOption = value;
                });
              }),
          Text(
            'Checking',
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontSize: 16, fontWeight: FontWeight.normal),
          ),
          Radio(
              value: 'Saving',
              groupValue: _selectedOption,
              onChanged: (String? value) {
                setState(() {
                  _selectedOption = value;
                });
              }),
          Text(
            'Saving',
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
          isObscure: true,
          keyboardType: TextInputType.number,
          // backgroundColor:Color.fromARGB(149, 8, 243, 67),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],

          validator: (_) => Validators.passwordValidator(_!),
          readOnly: true,
          showCursor: true,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardPassword;
              _clearTheValues();
              showCustomKeyboardPassword = !temp;
            });
          },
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
          'Register',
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
        width: (MediaQuery.sizeOf(context).width - 150) / 2,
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

  _buildButtto1n(String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 150) / 1.3,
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
      'bankAccountFriendlyName': _accountNameController.text,
      'bankName': _bankNameController.text,
      'accountOwner': _accountOwnerController.text,
      'routingNumber': _routingNumberController.text,
      'accountNumber': _accountNumberController.text,
      'accountType': _selectedOption.toString(),
      'sender': 'mobile',
      // 'cardProcessor': 'nuvei',
      // 'address1': address!.address1,//'5801 Nicholson Ln',
      // 'address2': address.address2,
      // 'city': address.city,
      // 'state': address.state,
      // 'zipCode': address.zipCode,
      // 'country': address.country,
      // 'phone': mobileNumber==null ? "": mobileNumber.toString(),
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
          message1: 'Account type selection !',
          message2: 'Please select account type. ',
        );
        return;
      }
      
      if (await CredentialDataSourceImpl.isCredentialsExist(
          PersistenceResources.bankAccount)) {
        
        AppDialogImpl.showFailureDialog(
          context,
          () {
            Navigator.pop(context);
          },
          message1: 'Bank Account is already registered !',
          message2: 'Delete current Account and register new Account.',
          // data: data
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
                "Please login on https://bixportal.com and register address !",
          );
          return;
        }
        String? mobileNumber = await DataExtractor.extractMobile();

        Map<String, String> updatedBody =
            _createJSON(email, address, mobileNumber);
        //============================================================

        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint:
                ApiEndpointProvider().wallet.bankAccountsRegisterBankAccount,
            body: updatedBody,
            responseConverter: (_) => _);
        Navigator.pop(context);
        if (!CredentialDataSourceImpl.isSuccessWithData(data, 2)) {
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
              message1: data['messageLine1'] ?? 'Error',
              message2: data['messageLine2'] ?? 'Bank Account is not registered.',
            );
          }
        } else {
          final bool saved = await CredentialDataSourceImpl.saveAll({
            PersistenceResources.bankAccount: data['data'][0].toString(),
            PersistenceResources.bankAccountDetail: data['data'][1].toString(),
            PersistenceResources.bankAccountData: jsonEncode({
              'bankAccountFriendlyName': _accountNameController.text.trim(),
              'bankName': _bankNameController.text.trim(),
              'accountOwner': _accountOwnerController.text.trim(),
              'routingNumber': _routingNumberController.text.trim(),
              'accountNumber': _accountNumberController.text.trim(),
              'accountType': _selectedOption.toString(),
            }),
          });
          if (!saved) {
            AppDialogImpl.showFailureDialog(
              context,
              () {
                Navigator.pop(context);
              },
              message1: 'Bank Account is not saved on this phone !',
              message2: 'Please try again.',
            );
            return;
          }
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
    showCustomKeyboardRoutingNumber = false;
    showCustomKeyboardTipAmount = false;
    showCustomKeyboardCardNumber = false;
    showCustomKeyboardExpiryMonth = false;
    showCustomKeyboardExpiryYear = false;
    showCustomKeyboardCVV = false;
    showCustomKeyboardPassword = false;
    setState(() {});
  }

  bool isCustomKeypadActive() {
    return showCustomKeyboardRoutingNumber ||
        showCustomKeyboardTipAmount ||
        showCustomKeyboardCardNumber ||
        showCustomKeyboardExpiryMonth ||
        showCustomKeyboardExpiryYear ||
        showCustomKeyboardCVV ||
        showCustomKeyboardPassword;
  }

  _buildNumpad() {
    return (showCustomKeyboardRoutingNumber ||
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
                    onNumberpress: (dynamic value) {
                      if (showCustomKeyboardRoutingNumber) {
                        _routingNumberController.text =
                            '${_routingNumberController.text}$value';
                      } else if (showCustomKeyboardTipAmount) {
                        _accountNumberController.text =
                            '${_accountNumberController.text}$value';
                      }
                      //  else if (showCustomKeyboardCardNumber) {
                      //   if (_cardNumberController.text.length <= 15) {
                      //     _cardNumberController.text =
                      //         '${_cardNumberController.text}$value';
                      //   }
                      // } else if (showCustomKeyboardExpiryMonth) {
                      //   if (_mmController.text.length <= 1) {
                      //     _mmController.text = '${_mmController.text}$value';
                      //   }
                      // } else if (showCustomKeyboardExpiryYear) {
                      //   if (_yyController.text.length <= 1) {
                      //     _yyController.text = '${_yyController.text}$value';
                      //   }
                      // } else if (showCustomKeyboardCVV) {
                      //   if (_cvvController.text.length <= 2) {
                      //     _cvvController.text = '${_cvvController.text}$value';
                      //   }
                      // }
                      else if (showCustomKeyboardPassword) {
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
                      if (showCustomKeyboardRoutingNumber) {
                        if (_routingNumberController.text.isNotEmpty) {
                          _routingNumberController.text =
                              _routingNumberController.text.substring(
                                  0, _routingNumberController.text.length - 1);
                        }
                      } else if (showCustomKeyboardTipAmount) {
                        if (_accountNumberController.text.isNotEmpty) {
                          _accountNumberController.text =
                              _accountNumberController.text.substring(
                                  0, _accountNumberController.text.length - 1);
                        }
                      }
                      // if (showCustomKeyboardCardNumber) {
                      //   if (_cardNumberController.text.isNotEmpty) {
                      //     _cardNumberController.text = _cardNumberController.text
                      //         .substring(
                      //             0, _cardNumberController.text.length - 1);
                      //   }
                      // }
                      // if (showCustomKeyboardCardNumber) {
                      //   if (_cardNumberController.text.isNotEmpty) {
                      //     _cardNumberController.text = _cardNumberController.text
                      //         .substring(
                      //             0, _cardNumberController.text.length - 1);
                      //   }
                      // }
                      // if (showCustomKeyboardExpiryMonth) {
                      //   if (_mmController.text.isNotEmpty) {
                      //     _mmController.text = _mmController.text
                      //         .substring(
                      //             0, _mmController.text.length - 1);
                      //   }
                      // }
                      // if (showCustomKeyboardExpiryYear) {
                      //   if (_yyController.text.isNotEmpty) {
                      //     _yyController.text = _yyController.text
                      //         .substring(
                      //             0, _yyController.text.length - 1);
                      //   }
                      // }
                      // if (showCustomKeyboardCVV) {
                      //   if (_cvvController.text.isNotEmpty) {
                      //     _cvvController.text = _cvvController.text
                      //         .substring(
                      //             0, _cvvController.text.length - 1);
                      //   }
                      // }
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
