// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/widgets/coins/storeddata_make_payment.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/dboard/make_qr_pyment.dart';

class TransactionCard extends StatelessWidget {
  final bool isBankTransaction;
  final Map<String, dynamic> transaction;
  final String balance;
  final bool isCompleted;
  final Map<String, Color> clrMap = {
    'red': Colors.red,
    'green': Colors.green,
    'black': Colors.black,
    'blue': Colors.blue
  };
  TransactionCard(
      {super.key,
      required this.transaction,
      required this.balance,
      this.isCompleted = false,
      this.isBankTransaction = false});

  _getDatTime() {
    if (transaction['dateTime'].toString().length <= 10) {
      return '${transaction['dateTime'].toString().substring(0, 10)}';
    } else {
      return '${transaction['dateTime'].toString().substring(0, 10)} ${transaction['dateTime'].toString().substring(11, 19)}';
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        if (isCompleted) {
          return;
        }
        if (clrMap[transaction['txColor']] == Colors.blue) {
          if (isBankTransaction) {
            Map<String, String> body = {
              'receiverEmail': transaction['senderEmail'].toString(),
              'txID': transaction['txID'].toString(),
              'sendAmount': transaction['txAmount'].toString().split(" ")[1]
            };
            print(body);
            _performMakePayment(context, body);
            return;
          }
          Map<String, String> body_ = {
            'email': transaction['txPartyEmail'].toString(),
            'txID': transaction['txID'].toString(),
            'amount': _number(transaction['txAmount'])
          };
          Route route = MaterialPageRoute(
              builder: (_) => QRMakePaymentScreen(
                    body_: body_,
                    sourceTxID: body_['txID'] ?? '-',
                    balance: double.tryParse(_number(balance)) ?? 0.0,
                    readOnly: true,
                  ));
          Navigator.push(context, route);
        }
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 2.h),
        decoration: BoxDecoration(
            color: Colors.grey.shade200,
            borderRadius: BorderRadius.circular(5.r)),
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
        child: Row(
          children: [
            // 1==1?CircleAvatar(
            //   backgroundColor: ColorPalette.secondaryColor100,
            //   radius: 36.h/2,
            //   child: Icon(Icons.person,size: 25.r),
            // ) :Image.asset(
            //   ImageStorage.snow,
            //   height: 40.h,
            //   width: 40.h,
            // ),

            // SizedBox(
            //   width: 5.w,
            // ),
            Expanded(
              child: Column(
                children: [
                  // Text(transaction.toString()),
                  //  Text(transaction.toString()),
                  const SizedBox(
                      //  height: 5.h,
                      ),
                  Row(
                    children: [
                      SizedBox(
                        // width: (MediaQuery.sizeOf(context).width - 150) / 2,
                        child: Text(
                          'Amount${_getPrefix()}:',
                          textAlign: TextAlign.left,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                  fontSize: 12, fontWeight: FontWeight.normal),
                        ),
                      ),
                      // const Padding(
                      //   padding: EdgeInsets.symmetric(horizontal: 5),
                      //   child: CircleAvatar(
                      //     radius: 2,
                      //     backgroundColor: Colors.grey,
                      //   ),
                      // ),
                      const Spacer(),
                      Text(
                        '${transaction['txAmount']}',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: isCompleted
                                ? clrMap['black']
                                : clrMap[transaction['txColor']]),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Text(
                        '${transaction['txAction']}:',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: 12, fontWeight: FontWeight.normal),
                      ),
                      // const Padding(
                      //   padding: EdgeInsets.symmetric(horizontal: 5),
                      //   child: CircleAvatar(
                      //     radius: 2,
                      //     backgroundColor: Colors.grey,
                      //   ),
                      // ),
                      const Spacer(),
                      Text(
                        transaction['txParty'] ?? '',
                        textAlign: TextAlign.left,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: 12, fontWeight: FontWeight.normal),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      SizedBox(
                        // width: (MediaQuery.sizeOf(context).width-150) / 2,
                        child: Text(
                          'Date / Time',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                  fontSize: 12, fontWeight: FontWeight.normal),
                        ),
                      ),
                      //  const Padding(
                      //   padding: EdgeInsets.symmetric(horizontal: 5),
                      // ),
                      const Spacer(),

                      Text(
                        _getDatTime(),
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: 12, fontWeight: FontWeight.normal),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 5.w,
            ),
            if (1 == 2)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5.r),
                  color: Colors.grey.shade300,
                ),
                child: Text(
                  transaction['txAmount'],
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: clrMap[transaction['txColor']]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _number(dynamic value) {
    final Match? m =
        RegExp(r'-?\d[\d,]*(\.\d+)?').firstMatch(value?.toString() ?? '');
    return m == null ? '' : m.group(0)!.replaceAll(',', '');
  }

  _getPrefix() {
    if (transaction['txColor'] == 'black') {
      return ' (Wait for Payment)';
    }
    if (transaction['txColor'] == 'blue') {
      return ' (Click to Pay)';
    }
    return '';
  }

  _performMakePayment(BuildContext context, Map<String, String> body) async {
    if (!await CredentialDataSourceImpl.isCredentialsExist(
        PersistenceResources.bankAccount)) {
      AppDialogImpl.showInfoDialog(
        context,
        () {
          Navigator.pop(context);
        },
        message1: 'Bank Account is not registered',
        message2: 'Register new Bank Account',
      );
      return;
    }
    String bankData = await CredentialDataSourceImpl.readFromFile(
        PersistenceResources.bankAccount);
    List<String> accountDataList = bankData.split(';');
    Map<String, String> body_ = body;
    Route route = MaterialPageRoute(
      builder: (_) => StoredDataMakePaymentScreen(
        body_: body_,
        balance: 0,
        sourceTxID: body['txID'] ?? '-',
        bankaccountname: accountDataList.first,
        transactionType: TransactionType.bank,
      ),
    );
    Navigator.push(context, route);
  }
}
