// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';

//enum SendReceiveScreenType { send, receive }

class RequestPayment extends StatefulWidget {
  final double balance;
  //final SendReceiveScreenType type;
  const RequestPayment(
      {super.key, required this.balance});

  @override
  State<RequestPayment> createState() => _RequestPaymentState();
}

class _RequestPaymentState extends State<RequestPayment> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  //late SendReceiveScreenType screenType;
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
    return Scaffold (
      body: Column(
            children: [
               SizedBox(
                  height: 32.h,
                ),
              // Added by AG
              AppBar(
                leading: IconButton(
                  color: Colors.black,
                icon: const Icon(Icons.arrow_back),
                onPressed: () {
                  Navigator.pop(context); // Manually pop the current screen
          },
        ),          
                backgroundColor: Colors.transparent,
                flexibleSpace : Image.asset(SharedResourcesManager.sharedResources_.header(), fit: BoxFit.cover),
                
              ),
        
              Expanded(
                child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height-kToolbarHeight-56,
          child: Form(
            key: _formKey,
            child: Column(
              //mainAxisAlignment: MainAxisAlignment.center,
              children: [
                
                AppTextField(
                  hint: 'Request Payment',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (_) => Validators.emailValidator(_!),
                ),
                SizedBox(
                  height: 20.h,
                ),
                AppTextField(
                  hint: 'Amount to pay',
                  controller: _amountController,
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  validator: (_) => Validators.emptyAmountValidator(_!),
                ),
                SizedBox(
                  height: 20.h,
                ),
                AppFilledButton(text: "Back", onTap: _launchSendReceiveScreen),                
              ],
            ),
          ),
        ),
      ),
    ),
    ]),);
  }

  _launchSendReceiveScreen() async {
    if (_formKey.currentState!.validate()) {
      // check for the balance

     
      Map<String, String> body = {};
      userEmail ??=
          (await AuthDataSourceImpl.readFromFile()).toString().split(",")[0];

      if (_emailController.text == userEmail) {
        AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          },
              message1: "You can not send payment to yourself",
              message2: "Specify another Recipient");
          return;
      }
    
        body = {
          'senderEmail': userEmail!,
          'receiverEmail': _emailController.text,
          'sendAmount': _amountController.text,
          'sender': 'mobile'
        };
        Navigator.pop(context);
      /*Route route = MaterialPageRoute(
          builder: (_) => VerifyWalletTransactionScreen(
              body: body, type: screenType, userEmail: userEmail!));
      Navigator.push(context, route);*/
    }
  }
}
