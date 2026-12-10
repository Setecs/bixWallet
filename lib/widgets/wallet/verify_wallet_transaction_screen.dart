// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/home/home_widget.dart';
import 'send_receive_screen.dart';

class VerifyWalletTransactionScreen extends StatefulWidget {
  final SendReceiveScreenType type;
  final Map<String, String> body;
  final String userEmail;
  const VerifyWalletTransactionScreen(
      {super.key,
      required this.body,
      required this.type,
      required this.userEmail});

  @override
  State<VerifyWalletTransactionScreen> createState() =>
      _VerifyWalletTransactionScreenState();
}

class _VerifyWalletTransactionScreenState
    extends State<VerifyWalletTransactionScreen> {
  final TextEditingController _passWordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              SizedBox(
                height: 20.h,
              ),
              _buildTitlebar(
                  'Email',
                  widget.type == SendReceiveScreenType.send
                      ? widget.body['receiverEmail'] ?? ''
                      : widget.body['receiverEmail'] ?? ''),
              SizedBox(
                height: 5.h,
              ),
              _buildTitlebar('Amount', 'BIX ${widget.body['sendAmount']}'),
              SizedBox(
                height: 20.h,
              ),
              AppTextField(
                hint: 'PIN (8 digits)',
                controller: _passWordController,
                isObscure: true,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(8)
                ],
                validator: (_) => Validators.passwordValidator(_!),
              ),
              SizedBox(
                height: 20.h,
              ),
              AppFilledButton(
                text: 'Done',
                onTap: _handleNext,
              ),
            ],
          ),
        ),
      ),
    );
  }

  _buildTitlebar(String title, String value) {
    return Column(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 14),
        ),
        SizedBox(
          height: 10.h,
        ),
        Text(
          value,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: ColorPalette.secondaryColor100),
        ),
      ],
    );
  }

  _handleNext() async {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      AppDialogImpl.showLoadingDialog(context);
      try {
        String fileData = await AuthDataSourceImpl.readFromFile();
        String storedEmail = fileData.split(',')[0];
        String encryptedPaassword = fileData.split(',')[1];
        String email =
            AppEncryter.decrypt(encryptedPaassword, _passWordController.text);
        if (email == storedEmail) {
          Map<String, dynamic> data = await HttpClientImpl.handleRequest(
              apiEndpoint: widget.type == SendReceiveScreenType.send
                  ? ApiEndpointProvider().wallet.bixCoinsMakePayment
                  : ApiEndpointProvider().wallet.bixCoinsRequestPayment,
              body: widget.body,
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
