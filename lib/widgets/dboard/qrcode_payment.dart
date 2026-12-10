// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
//import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/widgets/home/home_widget.dart';
//import 'package:wallet/widgets/coins/confirmtransaction.dart';

enum ButtonActionType { next, cancel }

class QRCodePaymentScreen extends StatefulWidget {
  final Map<String, String> body;
  final double balance;

  const QRCodePaymentScreen(
      {super.key, required this.body, required this.balance});

  @override
  State<QRCodePaymentScreen> createState() => _QRCodePaymentState();
}

class _QRCodePaymentState extends State<QRCodePaymentScreen> {
  final TextEditingController _amountController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  String? userEmail;

  @override
  void initState() {
    super.initState();
    _amountController.text = widget.body['sendAmount'] ?? "";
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
            "Request Payment",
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        SizedBox(
          height: 15.h,
        ),
        const Text('Amount to Pay:'),
        Text(
          '\$${double.parse(widget.body['sendAmount'].toString()).toStringAsFixed(2)}',
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(fontWeight: FontWeight.bold),
        ),
        // AppTextField(
        //   hint: 'Amount to pay (BIX)',
        //   maxLines: 1,
        //   readOnly: true,
        //   controller: _amountController,
        //   keyboardType: TextInputType.number,
        //   validator: (_) => Validators.emptyAmountValidator(_!),
        // ),
        SizedBox(
          height: 10.h,
        ),
        // Center(
        //     child: Text(
        //   "Scane QR Code",
        //   style: Theme.of(context)
        //       .textTheme
        //       .bodyMedium!
        //       .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
        // )),
        // SizedBox(
        //   height: 7.h,
        // ),
        Center(child: _buildQrCode()),
        SizedBox(
          height: 7.h,
        ),
        Center(
            child: _buildButtton(
                "Close QR Image", displayQRCode, Colors.black, Colors.white)),
      ]),
    );
  }

  _buildButtton(String title, GestureTapCallback onTap, Color textColor,
      Color backgroundColor) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 100) / 2,
        decoration: BoxDecoration(
          color: backgroundColor, //ColorPalette.primaryColor100 ,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: textColor), //ColorPalette.primaryColor100),
        ),
        child: Center(
          child: Text(
            title,
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: textColor, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  displayQRCode() {
    Route route = MaterialPageRoute(builder: (_) => const HomeWidget());
    Navigator.pushAndRemoveUntil(context, route, (route) => false);
  }

  _buildQrCode() {
    print("'${widget.body['receiverEmail']};${widget.body['sendAmount']}'");
    return (QrImageView(
      data:
          '${widget.body['receiverEmail']};${widget.body['sendAmount']}', //'{\'1\':\'${widget.body['receiverEmail']}\',\'2\':\'${widget.body['sendAmount']}\' }' ,
      version: QrVersions.auto,
      size: 200,
      gapless: false,
    ));
  }
}
