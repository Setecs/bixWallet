// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/coins/storeddata_make_payment.dart';
import 'package:wallet/widgets/custom_widgets/cards/transaction_card.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/dboard/make_qr_pyment.dart';
import 'package:wallet/widgets/dboard/request_qr_payment.dart';

class DashBoardScreen extends StatefulWidget {
  final dashBoardData;

  const DashBoardScreen({super.key, this.dashBoardData});

  @override
  State<DashBoardScreen> createState() => _DashBoardScreenState();
}

class _DashBoardScreenState extends State<DashBoardScreen> {
  List<dynamic> _walletDetail = [];
  List<dynamic> _transactions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _getWalletDetails();
  }

  _getWalletDetails() async {
    try {
      // ignore: prefer_typing_uninitialized_variables
      var data;
      if (widget.dashBoardData != null) {
        data = widget.dashBoardData;
      } else {
        setState(() {
          _isLoading = true;
        });
        data = await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider().wallet.bixCoinsListTransactions,
          body: {
            "senderEmail":
                (await AuthDataSourceImpl.readFromFile()).split(',')[0],
            'sender': 'mobile'
          },
          responseConverter: (_) => _,
        );
      }
      print(data);

      if (data['status'] == "Info" || data['status'] == "Error") {
        try {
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
          
        } catch (e) {}
        return;
      }
      _walletDetail = data['data'];
      if (_walletDetail.isEmpty) {
        setState(() {
          _isLoading = false;
        });
        return;
      }
      if (_walletDetail[0] == "") {
        setState(() {
          _isLoading = false;
        });
      } else if ((double.tryParse(_walletDetail[0].toString()) ?? 0) >= 0) {
        if (_walletDetail[3] == '') {
        } else {
          _transactions = _walletDetail[3]
              .toString()
              .split(";")
              .toList()
              .map((e) => jsonDecode(e))
              .toList();
        }

        setState(() {
          _isLoading = false;
        });
      } else {}
    } on AppError catch (e) {
      //   setState(() {
      //   _isLoading = false;
      // });
      AppDialogImpl.showFailureDialog(context, () {
        Navigator.pop(context);
      }, message1: e.message1, message2: e.message2);
    } catch (e, s) {
      AppLogger.logMessage("$e $s");
      AppDialogImpl.showFailureDialog(
        context,
        () {
          Navigator.pop(context);
        },
        message1: AppError.common().message1,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    List _sourceIds = _transactions.map((e) => e['sourceTxID']).toList();
    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: SizedBox(
                    width: MediaQuery.sizeOf(context).width,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 30.h,
                        ),
                        _buildWalletCard(),
                        // SizedBox(
                        //   height: 20.h,
                        // ),
                        // _buildMembershipCard(),
                        SizedBox(
                          height: 10.h,
                        ),
                        _buildSendRecieveButton(),
                        SizedBox(
                          height: 10.h,
                        ),
                        Text(
                          _transactions.isEmpty
                              ? "No BIX ${SharedResourcesManager.sharedResources_.coinType()}s Transactions"
                              : "Recent BIX ${SharedResourcesManager.sharedResources_.coinType()}s Transactions",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        ),

                        // if(_transactions.isEmpty)
                        // Container(
                        //   margin: EdgeInsets.symmetric(vertical: 10.h),
                        //   child: Text('No '),
                        // ),
                        for (int i = 0;
                            i <
                                (_transactions.length > 5
                                    ? 5
                                    : _transactions.length);
                            i++)
                          TransactionCard(
                              isCompleted:
                                  _sourceIds.contains(_transactions[i]['txID']),
                              transaction: _transactions[i],
                              balance: _walletDetail[0].toString())
                        // Container(
                        //   margin: EdgeInsets.symmetric(vertical: 5.h),
                        //   decoration: BoxDecoration(
                        //       color: Colors.grey.shade200,
                        //       borderRadius: BorderRadius.circular(5.r)),
                        //   padding: EdgeInsets.symmetric(
                        //       horizontal: 10, vertical: 5),
                        //   child: Column(
                        //     children: [
                        //       SizedBox(
                        //         height: 10.h,
                        //       ),
                        //       _buildTitlebar(
                        //           '${_transactions[i]['txAction']} Amount:',
                        //           _transactions[i]['txAmount'].toString()),
                        //       // _buildTitlebar('Transaction Type:',
                        //       //     _transactions[i]['txType'].toString()),
                        //       _buildTitlebar(
                        //           _transactions[i]['txLabel'].toString(),
                        //           _transactions[i]['txParty'].toString()),
                        //       _buildTitlebar('Date / Time:',
                        //           _transactions[i]['dateTime'].toString()),
                        //       SizedBox(
                        //         height: 10.h,
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
  }

  _buildTitlebar(String title, String value) {
    return Row(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontSize: 12),
        ),
        const Spacer(),
        Text(
          value,
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  _buildWalletCard() {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40.w,
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
      decoration: BoxDecoration(
          color: ColorPalette.primaryColor100,
          borderRadius: BorderRadius.circular(5.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Balance (BIX ${SharedResourcesManager.sharedResources_.coinType()}s): ${_walletDetail.isEmpty ? 0 : (_walletDetail[0] ?? 0)}",
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: Colors.white),
          ),
          // Text(
          //   "Total Points: ".toUpperCase() + (_walletDetail[0] ?? 0).toString(),
          //   style: Theme.of(context)
          //       .textTheme
          //       .bodyMedium!
          //       .copyWith(color: Colors.white, fontSize: 28.sp),
          // ),
          // Text(
          //   "300",
          //   style: Theme.of(context)
          //       .textTheme
          //       .displayMedium!
          //       .copyWith(color: Colors.white),
          // ),
        ],
      ),
    );
  }

  _buildMembershipCard() {
    return Container(
      width: MediaQuery.sizeOf(context).width - 40.w,
      padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 20.w),
      decoration: BoxDecoration(
          color: ColorPalette.primaryColor100,
          borderRadius: BorderRadius.circular(5.r)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${"Total Memberships: ".toUpperCase()}5",
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: Colors.white),
          ),
          // Text(
          //   "5",
          //   style: Theme.of(context)
          //       .textTheme
          //       .displayMedium!
          //       .copyWith(color: Colors.white),
          // ),
        ],
      ),
    );
  }

  // Code added by AG
  _buildSendRecieveButton() {
    return Row(
      children: [
        _buildButton('Pay', () => _launchQRMakePaymentScreen()),
        const Spacer(),
        _buildButton('Request', () => _launchRequestPaymentScreen())
      ],
    );
  }

  _launchQRMakePaymentScreen() async {
    String barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
        "#ff6666", "Cancel", false, ScanMode.QR);

    if (barcodeScanRes.isEmpty) {
      return;
    }

    Map<String, String> body_ = {
      'email': barcodeScanRes.split(';')[0],
      'amount': barcodeScanRes.split(';')[1]
    };
    String tempBalance = _walletDetail.isEmpty ? 0 : (_walletDetail[0] ?? 0);
    if (double.parse(tempBalance) >
        double.parse(barcodeScanRes.split(';')[1])) {
      Route route = MaterialPageRoute(
          builder: (_) => QRMakePaymentScreen(
                isFromQR: true,
                body_: body_,
                balance: double.parse(tempBalance),
                readOnly: true,
              ));
      Navigator.push(context, route);
    }
    // else if (await CredentialDataSourceImpl.isCredentialsExist(
    //     PersistenceResources.bankCard) && await CredentialDataSourceImpl.isCredentialsExist(
    //     PersistenceResources.bankAccount)) {
    //   String bankData = await CredentialDataSourceImpl.readFromFile(
    //       PersistenceResources.bankAccount);
    //   List<String> accountDataList = bankData.split(';');
    //   Route route = MaterialPageRoute(
    //     builder: (_) => StoredDataMakePaymentScreen(
    //       body_: body_,
    //       balance: _walletDetail[0].isEmpty
    //           ? 0
    //           : double.parse(_walletDetail[0].toString()),
    //       bankaccountname: accountDataList.first,
    //       transactionType: TransactionType.both,
    //     ),
    //   );
    //   Navigator.push(context, route);
    // }
    else if (await CredentialDataSourceImpl.isCredentialsExist(
        PersistenceResources.bankAccount)) {
      print("1");
      String bankData = await CredentialDataSourceImpl.readFromFile(
          PersistenceResources.bankAccount);
      List<String> accountDataList = bankData.split(';');
      Map<String, String> body_ = {
        'receiverEmail': barcodeScanRes.split(';')[0],
        'sendAmount': barcodeScanRes.split(';')[1]
      };
      Route route = MaterialPageRoute(
        builder: (_) => StoredDataMakePaymentScreen(
            isFromQR: true,
            body_: body_,
            balance: _walletDetail[0].isEmpty
                ? 0
                : double.parse(_walletDetail[0].toString()),
            bankaccountname: accountDataList.first,
            transactionType: TransactionType.bank),
      );
      Navigator.push(context, route);
    } else if (await CredentialDataSourceImpl.isCredentialsExist(
        PersistenceResources.bankCard)) {
      print("2");
      Map<String, String> body_ = {
        'receiverEmail': barcodeScanRes.split(';')[0],
        'sendAmount': barcodeScanRes.split(';')[1]
      };
      String bankData = await CredentialDataSourceImpl.readFromFile(
          PersistenceResources.bankCard);
      List<String> accountDataList = bankData.split(';');
      Route route = MaterialPageRoute(
        builder: (_) => StoredDataMakePaymentScreen(
            isFromQR: true,
            body_: body_,
            balance: _walletDetail[0].isEmpty
                ? 0
                : double.parse(_walletDetail[0].toString()),
            bankaccountname: accountDataList.first,
            transactionType: TransactionType.card),
      );
      Navigator.push(context, route);
    } else {
      AppDialogImpl.showInfoDialog(
        context,
        () {
          Navigator.pop(context);
        },
        message1: 'Insufficient Balance',
        message2:
            'You do not have enough balance or registered card or bank account for payment ! ',
      );
    }
  }

  _launchRequestPaymentScreen() {
    Route route = MaterialPageRoute(
        builder: (_) => const RequestQRPaymentScreen(
              balance: 10, //double.parse(_walletDetail[0].toString()),
            ));
    Navigator.push(context, route);
  }

  _buildButton(String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 60) / 2,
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
        )),
      ),
    );
    // END Edit by AG
  }
}
