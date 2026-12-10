// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/wallet/verify_wallet_transaction_screen.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';

enum SendReceiveScreenType { send, receive }
enum ButtonActionType { next, cancel }
class SendReceiveScreen extends StatefulWidget {
  final double balance;
  final SendReceiveScreenType type;
  const SendReceiveScreen(
      {super.key, required this.type, required this.balance});

  @override
  State<SendReceiveScreen> createState() => _SendReceiveScreenState();
}

class _SendReceiveScreenState extends State<SendReceiveScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _RefNoController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  late SendReceiveScreenType screenType;
  final _formKey = GlobalKey<FormState>();
  String? userEmail;

  @override
  void initState() {
    super.initState();
    screenType = widget.type;
    _getEmail();
  }

  _getEmail() async {
    userEmail =
        (await AuthDataSourceImpl.readFromFile()).toString().split(",")[0];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      appBar: AppBar(
            leading: const SizedBox(),
            
            backgroundColor: Colors.transparent,
            flexibleSpace: Image.asset(
              SharedResourcesManager.sharedResources_.header(),
              fit: BoxFit.fill,
              width: MediaQuery.sizeOf(context).width,
            ),
          ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height-kToolbarHeight-300,
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                
                //Text(screenType == SendReceiveScreenType.send ? 'Send' : 'Receive'),
                 Text(
                          screenType == SendReceiveScreenType.send
                              ? "BIC ${SharedResourcesManager.sharedResources_.coinType()}s - Request Payment "
                              : "BIX ${SharedResourcesManager.sharedResources_.coinType()}s - Make Payment",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),
                  SizedBox(
                  height: 10.h,
                ),
                AppTextField(
                  hint: screenType == SendReceiveScreenType.send
                      ? 'Receiver Account'
                      : 'Sender Account',
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: (_) => Validators.emailValidator(_!),
                ),
                SizedBox(
                  height: 10.h,
                ),
                 AppTextField(
                  hint: 'Invoice Reference (Optional)',                      
                  controller: _RefNoController,
                  keyboardType: TextInputType.text,
                  validator: (_) => Validators.emailValidator(_!),
                ),
                SizedBox(
                  height: 10.h,
                ),
                AppTextField(
                  hint: 'Amount to pay (BIX)',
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
                //AppFilledButton(text: "Next", onTap: _launchSendReceiveScreen),
                _buildActionButton(),
              ],
            ),
          ),
        ),
      ),
    );
  }
_buildButtton(
      String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
      height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 60) / 2,
        decoration: BoxDecoration(
          color: ColorPalette.primaryColor100 ,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: ColorPalette.primaryColor100),
        ),
        child: Center(
            child: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: Colors.white ,
              fontWeight: FontWeight.bold),
        )),
      ),
    );
  }
  _launchSendReceiveScreen() async {
    if (_formKey.currentState!.validate()) {
      // check for the balance

      if (screenType == SendReceiveScreenType.send) {
        if (double.parse(_amountController.text) > widget.balance) {
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          },
              message1: "Transaction failed!",
              message2: "You don't have enough balance in your wallet");
          return;
        }
      }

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
      if (screenType == SendReceiveScreenType.send) {
        body = {
          'senderEmail': userEmail!,
          'receiverEmail': _emailController.text,
          'sendAmount': _amountController.text,
          'sender': 'mobile'
        };
      } else {
        body = {
          'senderEmail': userEmail!,
          'receiverEmail': _emailController.text,
          'sendAmount': _amountController.text,
          'sender': 'mobile'
        };
      }
      Route route = MaterialPageRoute(
          builder: (_) => VerifyWalletTransactionScreen(
              body: body, type: screenType, userEmail: userEmail!));
      Navigator.push(context, route);
    }
  }

  _launchButtonActions(ButtonActionType action){
    if(action== ButtonActionType.cancel){
       Navigator.pop(context);
    } else{
      _launchSendReceiveScreen();
    }
  }
  // Added by AG
   _buildActionButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildButtton(
            screenType == SendReceiveScreenType.send
                      ? 'Send Request'
                      : 'Make Payment',
            () => _launchButtonActions(ButtonActionType.next),
            ),
        _buildButtton(
            'Cancel',
            () => _launchButtonActions(ButtonActionType.cancel),)
        // _buildCoinsButton(
        //     'Coins', () => _launchButtonActions(ThreeButtonType.coins)),
        // _buildCardsButton(
        //     'Cards', () => _launchButtonActions(ThreeButtonType.cards)),
        // _buildBankAccountsButton('Bank Accounts',
        //     () => _launchButtonActions(ThreeButtonType.bankAccount))
      ],
    );
  }
}
