// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/home/home_widget.dart';

enum ButtonActionType { next, cancel }

class SellBixCoinScreen extends StatefulWidget {
  final double balance;

  const SellBixCoinScreen({super.key, required this.balance});

  @override
  State<SellBixCoinScreen> createState() => SellBixCoinState();
}

class SellBixCoinState extends State<SellBixCoinScreen> {
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _banknameController = TextEditingController();
  final TextEditingController _bankAccountOwnerController =
      TextEditingController();
  final TextEditingController _routingNumberController =
      TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();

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
      body: SafeArea(
          child: Column(
        children: [
          AppBar(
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
            "Sell / Cash-out BIX Points",
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: SizedBox(
                  width: MediaQuery.sizeOf(context).width, child: addForm()),
            ),
          )
        ],
      )),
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
          hint: 'Amount to sell (BIX)',
          maxLines: 1,
          controller: _amountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Bank Name',
          maxLines: 1,
          controller: _banknameController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Bank Account Owner',
          maxLines: 1,
          controller: _bankAccountOwnerController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Routing Number (nine digits)',
          maxLines: 1,
          controller: _routingNumberController,
          keyboardType: TextInputType.number,
          validator: (_) => Validators.routinNumberValidator(_!),
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Account Number',
          maxLines: 1,
          controller: _accountNumberController,
          keyboardType: TextInputType.number,
          validator: (_) => Validators.accountNumberValidator(_!),
        ),
        SizedBox(
          height: 10.h,
        ),
        _buildTitlebar('Card Fee (2.00 % + \$0.00):'),
        SizedBox(
          height: 5.h,
        ),
        _buildTitlebar('BIX Fee (4.00 % + \$0.10):'),
        SizedBox(
          height: 5.h,
        ),
        _buildTitlebar('Total (received):'),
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
          'Calculate Fee',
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

  _createJSON(String sender) {
    Map<String, String> body = {
      // 'requestedService': 'bixCoinsRequestPayment',// TODO: Chnage this with static or enum
      //  'authorizationKey': authorizationKey,
      'senderEmail': sender,
      'receiverEmail': '',
      'sendAmount': _amountController.text,
      'txCost': '',
      'sAFee': '',
      'sOFee': '',
      'recAmount': '', // TODO: How to manage this
      'sender': 'mobile'
    };

    return body;
  }

  _launchButtonActions(ButtonActionType action) {
    if (ButtonActionType.cancel == action) {
      Navigator.pop(context);
    } else {
      AppDialogImpl.showSuccessDialog(
        context,
        () {
          Navigator.pop(context);
        },
        message1: 'Comming soon !',
        message2: 'Implement action here. ',
      );
      //_processTransaction();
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
        String email = AppEncryter.decrypt(
            encryptedPaassword, "11111111"); //_passWordController.text);
        Map<String, String> updatedBody = _createJSON(email);
        if (email == storedEmail) {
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
}
