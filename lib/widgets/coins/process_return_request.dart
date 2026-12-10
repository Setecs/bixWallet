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

enum ButtonActionType { next, reject, cancel }

class ProcessReturnRequestScreen extends StatefulWidget {
  final double balance;

  const ProcessReturnRequestScreen({super.key, required this.balance});

  @override
  State<ProcessReturnRequestScreen> createState() =>
      ProcessReturnRequestState();
}

class ProcessReturnRequestState extends State<ProcessReturnRequestScreen> {
  final TextEditingController _transactionIDController =
      TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _justificationController =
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
            "Process Return Request",
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(fontSize: 20, fontWeight: FontWeight.bold),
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
        _buildTitlebar(
            'If Amount is specified, it must be less than payment amount. If not specified, full payment amount will be returned'),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Transaction ID',
          maxLines: 1,
          controller: _transactionIDController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Amount to return',
          maxLines: 1,
          controller: _amountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Justification for the Tx Receiver',
          maxLines: 3,
          controller: _justificationController,
          keyboardType: TextInputType.text,
          textStylee: Theme.of(context).textTheme.bodyMedium!.copyWith(
              fontSize: 16, fontWeight: FontWeight.normal, color: Colors.grey),
        ),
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
              fontSize: 16, fontWeight: FontWeight.normal, color: Colors.black),
        ),
      ],
    );
  }

  _addActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildButtton(
          'Accept',
          () => _launchButtonActions(ButtonActionType.next),
        ),
        _buildButtton(
          'Reject',
          () => _launchButtonActions(ButtonActionType.reject),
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
        width: (MediaQuery.sizeOf(context).width - 130) / 3,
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
      // 'requestedService': 'bixCoinsRequestPayment',// TODO: Change this with static or enum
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
    } else if (ButtonActionType.reject == action) {
      AppDialogImpl.showSuccessDialog(
        context,
        () {
          Navigator.pop(context);
        },
        message1: 'Comming soon !',
        message2: 'Implement action here. ',
      );
    } else {
      AppDialogImpl.showSuccessDialog(
        context,
        () {
          Navigator.pop(context);
        },
        message1: 'Comming soon !',
        message2: 'Implement action here. ',
      );
      // Fill JSON and Fix following method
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
