// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_ml_kit/google_ml_kit.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wallet/utils/card_text_parser.dart';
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
import 'package:wallet/widgets/home/home_widget.dart';

enum ButtonActionType { next, cancel }

class RegisterCardScreen extends StatefulWidget {
  const RegisterCardScreen({super.key, this.isDebit = false});

  final bool isDebit;

  @override
  State<RegisterCardScreen> createState() => _RegisterCardState();
}

class _RegisterCardState extends State<RegisterCardScreen> {
  bool showCustomKeyboardSaleAmount = false,
      showCustomKeyboardTipAmount = false;
  bool showCustomKeyboardCardNumber = false,
      showCustomKeyboardExpiryMonth = false;
  bool showCustomKeyboardExpiryYear = false, showCustomKeyboardCVV = false;
  bool showCustomKeyboardPassword = false;

  final TextEditingController _cardNameController = TextEditingController();
  final TextEditingController _cardOwnerController = TextEditingController();
  final TextEditingController _companyController = TextEditingController();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _mmController = TextEditingController();
  final TextEditingController _yyController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();

  final FocusNode _cardNumberFocus = FocusNode();
  final FocusNode _mmFocus = FocusNode();
  final FocusNode _yyFocus = FocusNode();
  final FocusNode _cvvFocus = FocusNode();

  @override
  void dispose() {
    _cardNumberFocus.dispose();
    _mmFocus.dispose();
    _yyFocus.dispose();
    _cvvFocus.dispose();
    super.dispose();
  }

  final _formKey = GlobalKey<FormState>();

  String get _cardFile => widget.isDebit
      ? PersistenceResources.debitCard
      : PersistenceResources.bankCard;
  String get _cardDetailFile => widget.isDebit
      ? PersistenceResources.debitCardDetail
      : PersistenceResources.bankCardDetail;
  String get _cardDataFile => widget.isDebit
      ? PersistenceResources.debitCardData
      : PersistenceResources.creditCardData;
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
                  widget.isDebit ? "Register Debit Card" : "Register Credit Card",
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
          hint: 'BIX Card Name (No special chars)',
          maxLines: 1,
          controller: _cardNameController,
          keyboardType: TextInputType.text,
          validator: (_) => Validators.emptyValidator(_!),
          onTap: () => _clearTheValues(),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Name on the Card / Card Owner',
          maxLines: 1,
          controller: _cardOwnerController,
          keyboardType: TextInputType.text,
          onTap: () => _clearTheValues(),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Company',
          maxLines: 1,
          controller: _companyController,
          keyboardType: TextInputType.text,
          // validator: (_) => Validators.emptyValidator(_!),
          onTap: () => _clearTheValues(),
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Card Number',
          maxLines: 1,
          controller: _cardNumberController,
          focusNode: _cardNumberFocus,
          keyboardType: TextInputType.number,
          inputFormatters: [LengthLimitingTextInputFormatter(19)],
          validator: (_) => Validators.emptyValidator(_!),
          readOnly: true,
          showCursor: true,
          onTap: () {
            setState(() {
              var temp = showCustomKeyboardCardNumber;
              _clearTheValues();
              showCustomKeyboardCardNumber = !temp;
            });
          },
          textInputAction: TextInputAction.next,
        ),
        SizedBox(
          height: 5.h,
        ),
        Row(children: [
          _smallField('MM', _mmController, _mmFocus, 2, () {
            setState(() {
              var temp = showCustomKeyboardExpiryMonth;
              _clearTheValues();
              showCustomKeyboardExpiryMonth = !temp;
            });
          }),
          SizedBox(
            width: 15.w,
          ),
          _smallField('YY', _yyController, _yyFocus, 2, () {
            setState(() {
              var temp = showCustomKeyboardExpiryYear;
              _clearTheValues();
              showCustomKeyboardExpiryYear = !temp;
            });
          }),
          SizedBox(
            width: 15.w,
          ),
          _smallField('CVV', _cvvController, _cvvFocus, 3, () {
            setState(() {
              var temp = showCustomKeyboardCVV;
              _clearTheValues();
              showCustomKeyboardCVV = !temp;
            });
          }),
        ]),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'PIN (8 digits)',
          controller: _passWordController,
          isObscure: true,
          keyboardType: TextInputType.number,
          readOnly: true,
          showCursor: true,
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

  Widget _smallField(String hint, TextEditingController controller,
      FocusNode focusNode, int maxLength, GestureTapCallback onTap) {
    return SizedBox(
      width: 90.w,
      child: AppTextField(
        hint: hint,
        readOnly: true,
        showCursor: true,
        onTap: onTap,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(maxLength)
        ],
        maxLines: 1,
        textAlign: TextAlign.center,
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        validator: (_) => Validators.emptyAmountValidator(_!),
        textInputAction: TextInputAction.next,
      ),
    );
  }

  String _digits(String text) => text.replaceAll(RegExp(r'\D'), '');

  String _groupCardNumber(String digits) {
    final StringBuffer grouped = StringBuffer();
    for (int i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) grouped.write(' ');
      grouped.write(digits[i]);
    }
    return grouped.toString();
  }

  _addActions() {
    return Column(
      children: [
        Row(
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
        ),
        SizedBox(
          height: 10.h,
        ),
        _buildButtton('Scan Card', () => _scanCard()),
      ],
    );
  }

  _scanCard() async {
    FocusScope.of(context).unfocus();
    _clearTheValues();
    final XFile? photo =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (photo == null) return;
    AppDialogImpl.showLoadingDialog(context);

    final List<String> lines = [];
    final TextRecognizer recognizer =
        TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final RecognizedText recognized =
          await recognizer.processImage(InputImage.fromFilePath(photo.path));
      for (final TextBlock block in recognized.blocks) {
        for (final TextLine line in block.lines) {
          lines.add(line.text);
        }
      }
    } catch (_) {
    } finally {
      await recognizer.close();
      try {
        await File(photo.path).delete();
      } catch (_) {}
    }

    String? userName;
    try {
      userName = (await DataExtractor.extractData())?.name;
    } catch (_) {}
    final ScannedCard card = CardTextParser.parse(lines, userName: userName);

    final List<String> filled = [];
    bool fill(TextEditingController controller, String? value) {
      if (value == null || value.isEmpty || controller.text.isNotEmpty) {
        return false;
      }
      controller.text = value;
      return true;
    }

    setState(() {
      if (fill(_cardOwnerController, card.owner)) filled.add('Card Owner');
      if (fill(_companyController, card.company)) filled.add('Company');
      if (fill(_cardNumberController,
          card.cardNumber == null ? null : _groupCardNumber(card.cardNumber!))) filled.add('Card Number');
      final bool month = fill(_mmController, card.expiryMonth);
      final bool year = fill(_yyController, card.expiryYear);
      if (month || year) filled.add('Expiration');
      if (fill(_cvvController, card.cvv)) filled.add('CVV');
    });

    Navigator.pop(context);
    AppDialogImpl.showInfoDialog(
      context,
      () {
        Navigator.pop(context);
      },
      message1: filled.isEmpty
          ? 'Nothing new recognized on the card !'
          : 'Scanned: ${filled.join(', ')}',
      message2: 'Check all fields before Register.',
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

  _createJSON(String sender, Address? address, String? mobileNumber) {
    Map<String, String> body = {
      'senderEmail': sender,
      widget.isDebit ? 'debitCardFriendlyName' : 'cardFriendlyName':
          _cardNameController.text,
      'cardOwner': _cardOwnerController.text,
      'company':
          (_companyController.text.isEmpty) ? '-' : _companyController.text,
      'cardNumber': _digits(_cardNumberController.text),
      'cardCVV': _cvvController.text,
      'expirationMonth': _mmController.text,
      'expirationYear': '20${_yyController.text}',
      'cardType': widget.isDebit ? 'Debit' : 'Credit',
      'sender': 'mobile',
      // 'cardProcessor': 'nuvei',
      // 'address1': address!.address1, //'5801 Nicholson Ln',
      // 'address2': address.address2,
      // 'city': address.city,
      // 'state': address.state,
      // 'zipCode': address.zipCode,
      // 'country': address.country,
      // 'phone': mobileNumber == null ? "" : mobileNumber.toString()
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
      //===================================================
      if (await CredentialDataSourceImpl.isCredentialsExist(_cardFile)) {
        AppDialogImpl.showFailureDialog(
          context,
          () {
            Navigator.pop(context);
          },
          message1: widget.isDebit
              ? 'Debit Card is already registered !'
              : 'Credit Card is already registered !',
          message2: 'Delete current Card and register new Card.',
        );
        return;
      }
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
                "Please login on https://bixportal.com and register address !",
          );
          return;
        }
        String? mobileNumber = await DataExtractor.extractMobile();
        Map<String, String> updatedBody =
            _createJSON(storedEmail, address, mobileNumber);
        AppLogger.logMessage(updatedBody.toString());
        //============================================================
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: widget.isDebit
                ? ApiEndpointProvider().wallet.bankAccountsRegisterDebitCard
                : ApiEndpointProvider().wallet.bankCardsRegisterCreditCard,
            body: updatedBody,
            responseConverter: (_) => _);
        Navigator.pop(context);
        if (!CredentialDataSourceImpl.isSuccessWithData(
            data, widget.isDebit ? 0 : 2)) {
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
              message2: data['messageLine2'] ??
                  (widget.isDebit
                      ? 'Debit Card is not registered.'
                      : 'Credit Card is not registered.'),
            );
          }
        } else {
          final List<dynamic> replyData =
              data['data'] is List ? data['data'] as List<dynamic> : [];
          String replyItem(int i) => replyData.length > i && replyData[i] != null
              ? replyData[i].toString()
              : '';
          final bool saved = await CredentialDataSourceImpl.saveAll({
            if (replyItem(0).isNotEmpty) _cardFile: replyItem(0),
            if (replyItem(1).isNotEmpty) _cardDetailFile: replyItem(1),
            _cardDataFile: jsonEncode({
              'cardFriendlyName': _cardNameController.text.trim(),
              'cardOwner': _cardOwnerController.text.trim(),
              'company': _companyController.text.trim(),
              'cardNumber': _digits(_cardNumberController.text),
              'expirationMonth': _mmController.text,
              'expirationYear': '20${_yyController.text}',
              'cvvDiff': CardCvv.encode(
                  _cvvController.text, _digits(_cardNumberController.text)),
              'cardType': widget.isDebit ? 'Debit' : 'Credit',
            }),
          });
          if (!saved) {
            AppDialogImpl.showFailureDialog(
              context,
              () {
                Navigator.pop(context);
              },
              message1: widget.isDebit
                  ? 'Debit Card is not saved on this phone !'
                  : 'Credit Card is not saved on this phone !',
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
                    onNumberpress: (dynamic value) {
                      // if (showCustomKeyboardSaleAmount) {
                      //   _saleAmountController.text =
                      //       '${_saleAmountController.text}$value';
                      // } else if (showCustomKeyboardTipAmount) {
                      //   _tipAmountController.text =
                      //       '${_tipAmountController.text}$value';
                      // } else
                      if (showCustomKeyboardCardNumber) {
                        String digits = _digits(_cardNumberController.text);
                        if (digits.length < 16) {
                          digits = '$digits$value';
                          _cardNumberController.text = _groupCardNumber(digits);
                        }
                        if (digits.length == 16) {
                          showCustomKeyboardCardNumber = false;
                          showCustomKeyboardExpiryMonth = true;
                          _mmFocus.requestFocus();
                        }
                      } else if (showCustomKeyboardExpiryMonth) {
                        if (_mmController.text.length <= 1) {
                          _mmController.text = '${_mmController.text}$value';
                        }
                        if (_mmController.text.length == 2) {
                          showCustomKeyboardExpiryMonth = false;
                          showCustomKeyboardExpiryYear = true;
                          _yyFocus.requestFocus();
                        }
                      } else if (showCustomKeyboardExpiryYear) {
                        if (_yyController.text.length <= 1) {
                          _yyController.text = '${_yyController.text}$value';
                        }
                        if (_yyController.text.length == 2) {
                          showCustomKeyboardExpiryYear = false;
                          showCustomKeyboardCVV = true;
                          _cvvFocus.requestFocus();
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
                      // if (showCustomKeyboardSaleAmount) {
                      //   if (_saleAmountController.text.isNotEmpty) {
                      //     _saleAmountController.text = _saleAmountController.text
                      //         .substring(
                      //             0, _saleAmountController.text.length - 1);
                      //   }
                      // }
                      // else if (showCustomKeyboardTipAmount) {
                      //   if (_tipAmountController.text.isNotEmpty) {
                      //     _tipAmountController.text = _tipAmountController.text
                      //         .substring(
                      //             0, _tipAmountController.text.length - 1);
                      //   }
                      // }
                      if (showCustomKeyboardCardNumber) {
                        final String digits =
                            _digits(_cardNumberController.text);
                        if (digits.isNotEmpty) {
                          _cardNumberController.text = _groupCardNumber(
                              digits.substring(0, digits.length - 1));
                        }
                      }
                      // if (showCustomKeyboardCardNumber) {
                      //   if (_cardNumberController.text.isNotEmpty) {
                      //     _cardNumberController.text = _cardNumberController.text
                      //         .substring(
                      //             0, _cardNumberController.text.length - 1);
                      //   }
                      // }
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
