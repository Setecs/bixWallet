// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/custom_widgets/receipent_button.dart';
import 'package:wallet/widgets/home/home_widget.dart';
import 'package:wallet/widgets/home/membership_screen.dart';

enum ButtonActionType { next, cancel }

class RequestPaymentScreen extends StatefulWidget {
  final double balance;

  const RequestPaymentScreen({super.key, required this.balance});

  @override
  State<RequestPaymentScreen> createState() => _RequestPaymentState();
}

class _RequestPaymentState extends State<RequestPaymentScreen> {
  TextEditingController _emailController = TextEditingController();
  final TextEditingController _invoiceRefController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();
  bool showCustomKeyboard = false;

  final _formKey = GlobalKey<FormState>();
  String? userEmail;
  final FocusNode _receiverFocus = FocusNode();

  @override
  void initState() {
    super.initState();

    _getEmail();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _receiverFocus.requestFocus();
    });
  }

  @override
  void dispose() {
    _receiverFocus.dispose();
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
                "BIX ${SharedResourcesManager.sharedResources_.coinType()}s - Request Payment",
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
                          _amountController.text = NumKeypadHelper.parseDecimal(
                              _amountController.text, value);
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
        Row(
          children: [
            Expanded(
              child: AppTextField(
                  hint: 'Receiver’s E-mail',
                  maxLines: 1,
                  controller: _emailController,
                  focusNode: _receiverFocus,
                  keyboardType: TextInputType.emailAddress,
                  validator: (_) => Validators.emailValidator(_!),
                  onTap: () => _clearTheVallues(),
                  suffix: ReceipeintButton(onTap: (_) {
                    if (_ != null) {
                      _emailController = TextEditingController(text: _);
                      setState(() {});
                    }
                  })),
            ),
            // SizedBox(
            //   width: 15.w,
            // ),
            //  Icon(Icons.person_add,size: 30.h),
            // SizedBox(
            //  // width: 15.w,
            // ),
          ],
        ),
        SizedBox(
          height: 5.h,
        ),
        AppTextField(
          hint: 'Invoice Reference (Optional)',
          maxLines: 1,
          onTap: () => _clearTheVallues(),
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
        _addActions(),
      ]),
    );
  }

  _addActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildButtton(
          'Send Request',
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
        width: (MediaQuery.sizeOf(context).width - 80) / 2,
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
      'sendAmount': _amountController.text,
      'txCost': '-',
      'sAFee': '-',
      'sOFee': '-',
      'recAmount': '-',
      'sender': 'mobile',
      'invoiceRef':
          _invoiceRefController.text.isEmpty ? '-' : _invoiceRefController.text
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
      AppDialogImpl.showLoadingDialog(context);
      try {
        String fileData = await AuthDataSourceImpl.readFromFile();
        String storedEmail = fileData.split(',')[0];

        Map<String, String> updatedBody = _createJSON(storedEmail);

        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().wallet.bixCoinsRequestPayment,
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

  _clearTheVallues() {
    setState(() {
      showCustomKeyboard = false;
    });
  }
}
