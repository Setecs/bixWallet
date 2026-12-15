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
import 'package:wallet/widgets/home/home_widget.dart';

enum ButtonActionType { next, cancel }

class BuyCoinsWithBankCardScreen extends StatefulWidget {
  final double balance;
  final bool isBank;
  const BuyCoinsWithBankCardScreen(
      {super.key, required this.balance, required this.isBank});

  @override
  State<BuyCoinsWithBankCardScreen> createState() =>
      BuyCoinsWithBankCardState();
}

class BuyCoinsWithBankCardState extends State<BuyCoinsWithBankCardScreen> {
  bool showCustomKeyboardMobile = true, showCustomKeyboardConfirmPin = false;
  final FocusNode _amountFocus = FocusNode();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();
  //final List<String> _values = ['setecs', 'bixfin', 'nordea'];
  String? _selectedValue;
  final _formKey = GlobalKey<FormState>();
  String? userEmail;

  @override
  void initState() {
    super.initState();

    _getEmail();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _amountFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _amountFocus.dispose();
    super.dispose();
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
                widget.isBank
                    ? "BIX ${SharedResourcesManager.sharedResources_.coinType()}s - Buy with Bank Account"
                    : "BIX ${SharedResourcesManager.sharedResources_.coinType()}s - Buy with Bank Card",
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

  /* _displaySelectBankCard() {
    return SizedBox(
      width: MediaQuery.sizeOf(context).width, // Set the desired width
      child: DropdownButton<String>(
        value: _selectedValue,
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
            fontSize: 18, fontWeight: FontWeight.normal, color: Colors.black),
        hint: const Text("Select bank card"),
        items: _values.map((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(
              value.toString(),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            _selectedValue = newValue;
          });
        },
      ),
    );
  }*/

  addForm() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          height: 15.h,
        ),
        FutureBuilder(
            future: widget.isBank
                ? CredentialDataSourceImpl.readFromFile(
                    PersistenceResources.bankAccount)
                : CredentialDataSourceImpl.readFromFile(
                    PersistenceResources.bankCard),
            builder: (_, snapshot) {
              String name = '';
              if (snapshot.data != null) {
                name = (snapshot.data!.split(';')[0]).replaceAll("_", " ");
              }
              return Text(
                widget.isBank ? 'Account Name: $name' : 'Card Name: $name',
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium!
                    .copyWith(fontWeight: FontWeight.bold),
              );
              // return Text('${name}');
            }),

        SizedBox(
          height: 15.h,
        ),
        AppTextField(
          hint: 'Amount to buy (BIX)',
          maxLines: 1,
          controller: _amountController,
          focusNode: _amountFocus,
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
          keyboardType: TextInputType.number,
          // backgroundColor:Color.fromARGB(149, 8, 243, 67),
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],
          readOnly: true,
          showCursor: showCustomKeyboardConfirmPin,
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

        // SizedBox(
        //   height: 10.h,
        // ),
        // _displaySelectBankCard(),
        // SizedBox(
        //   height: 10.h,
        // ),
        // _buildTitlebar('Card Fee (2.00 % + \$0.00):'),
        // SizedBox(
        //   height: 5.h,
        // ),
        // _buildTitlebar('BIX Fee (4.00 % + \$0.10):'),
        // SizedBox(
        //   height: 5.h,
        // ),
        // _buildTitlebar('Total (received):'),
        SizedBox(
          height: 20.h,
        ),
        _addActions(),
      ]),
    );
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildButtton(
          'Buy',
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
        width: (MediaQuery.sizeOf(context).width - 130) / 2,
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

  Map<String, String> _createJSON(String sender, Address? address,
      String? mobileNumber, String? cryptodata, Map<String, String> finFields) {
    if (widget.isBank) {
      return {
        'senderEmail': sender,
        'receiverEmail': sender,
        // 'sead.muftic@setecs.com',
        'invoiceRef': '-',
        'sendAmount': double.parse(_amountController.text).toStringAsFixed(2),
        'txCost': '-',
        'sAFee': '-',
        'sOFee': '-',
        'recAmount': '-',
        'sender': 'mobile',
        'cardProcessor': 'nuvei',
        'address1': address!.address1, //'5801 Nicholson Ln',
        'address2': address.address2,
        'city': address.city,
        'state': address.state,
        'zipCode': address.zipCode,
        'country': address.country,
        'phone': mobileNumber == null ? "" : mobileNumber.toString(),
        'bankAccountData': cryptodata!,
        ...finFields,
      };
    } else {
      return {
        'senderEmail': sender,
        'receiverEmail': 'sead.muftic@bixsystem.com',
        'invoiceRef': '-',
        'bankCardData': '-',
        'sendAmount': double.parse(_amountController.text).toStringAsFixed(2),
        'txCost': '0.00',
        'sAFee': '0.00',
        'sOFee': '0.00',
        'recAmount': '0.00',
        'sender': 'mobile',
        ...FinancialData.addressFields(address!, mobileNumber),
        ...finFields,
      };
    }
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
        String findata = widget.isBank
            ? await CredentialDataSourceImpl.readFromFile(
                PersistenceResources.bankAccount)
            : await CredentialDataSourceImpl.readFromFile(
                PersistenceResources.bankCard);

        Map<String, String>? finFields = widget.isBank
            ? await FinancialData.bankAccountFields()
            : await FinancialData.cardFields(isDebit: false);
        if (finFields == null) {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
            },
            message1: widget.isBank
                ? 'Bank Account data not found !'
                : 'Credit Card data not found !',
            message2: widget.isBank
                ? 'Delete Bank Account and register it again.'
                : 'Delete Credit Card and register it again.',
          );
          return;
        }

        Map<String, String>? updatedBody = _createJSON(
            storedEmail, address, mobileNumber, findata, finFields);
        //===========================================================
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: widget.isBank
                ? ApiEndpointProvider().wallet.bixCoinsBuyUsingBankAccount
                : ApiEndpointProvider().wallet.bixCoinsBuyUsingCreditCard,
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
}
