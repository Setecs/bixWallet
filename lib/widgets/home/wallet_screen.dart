// ignore_for_file: use_build_context_synchronously

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/image_storage.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/coins/new_card_payment.dart';
import 'package:wallet/widgets/coins/request_invoice.dart';
import 'package:wallet/widgets/coins/storeddata_make_payment.dart';
import 'package:wallet/widgets/coins/debit_card_payment.dart';
import 'package:wallet/widgets/coins/buy_coins_bank_card.dart';
import 'package:wallet/widgets/coins/register_bank_account.dart';
import 'package:wallet/widgets/coins/register_card.dart';
import 'package:wallet/widgets/custom_widgets/cards/transaction_card.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/coins/request_payment.dart';
import 'package:wallet/widgets/coins/make_payment.dart';

enum ThreeButtonType { coins, cards, bankAccount, walletid }

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  List<dynamic> _walletDetail = [];
  List<dynamic> _transactions = [];
  int selectedItem = -1;
  int _transactionListType = 0;
  bool _isLoading = false;

  bool _configured(String? name) =>
      name != null && name.trim().isNotEmpty && name.trim() != '-';
  bool get _cardOn => _configured(UserStorage.getUser().cardProcessor);
  bool get _achOn => _configured(UserStorage.getUser().achProcessor);
  bool get _rtpOn => _configured(UserStorage.getUser().rtpProcessor);

  @override
  void initState() {
    super.initState();
    _getWalletDetails();
    _loadCardState();
  }

  bool _creditRegistered = false;
  bool _debitRegistered = false;
  bool _accountRegistered = false;

  Future<void> _loadCardState() async {
    final bool credit = await CredentialDataSourceImpl.isCredentialsExist(
        PersistenceResources.creditCardData);
    final bool debit = await CredentialDataSourceImpl.isCredentialsExist(
        PersistenceResources.debitCardData);
    final bool account = await CredentialDataSourceImpl.isCredentialsExist(
        PersistenceResources.bankAccount);
    if (!mounted) return;
    setState(() {
      _creditRegistered = credit;
      _debitRegistered = debit;
      _accountRegistered = account;
    });
  }

  _getWalletDetails() async {
    setState(() {
      _isLoading = true;
    });

    ApiEndpoint apiEndoint =
        ApiEndpointProvider().wallet.bixCoinsListTransactions;
    if (selectedItem == -1 && _transactionListType == 0) {
      apiEndoint = ApiEndpointProvider().wallet.bixCoinsListTransactions;
    }
    if (selectedItem == -1 && _transactionListType == 1) {
      apiEndoint = ApiEndpointProvider().wallet.bankCardsListTransactions;
    }
    if (selectedItem == -1 && _transactionListType == 2) {
      apiEndoint = ApiEndpointProvider().wallet.bankAccountsListTransactions;
    }
    try {
      var data = await HttpClientImpl.handleRequest(
        apiEndpoint: apiEndoint,
        body: {
          "senderEmail":
              (await AuthDataSourceImpl.readFromFile()).split(',')[0],
          'sender': 'mobile'
        },
        responseConverter: (_) => _,
      );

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

        return;
      }
      _walletDetail = data['data'];
      if (_walletDetail[0] == "") {
        setState(() {
          _isLoading = false;
        });
      } else if ((double.tryParse(_walletDetail[0].toString()) ?? 0) >= -1000) {
        AppLogger.logMessage('Wallet Details are ${_walletDetail[3]}');
        if (_walletDetail[3] == '') {
          _transactions = [];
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
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } on AppError catch (e) {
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
    return _isLoading
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Column(
            children: [
              // Added by AG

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
                        SizedBox(
                          height: 20.h,
                        ),
                        _buildThreeButton(),
                        SizedBox(
                          height: 20.h,
                        ),
                        _displayWidgets()
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
  }

  _buildButton(String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 40.h,
        width: (MediaQuery.sizeOf(context).width - 60) / 2,
        decoration: BoxDecoration(
          color: Colors.pink,
          borderRadius: BorderRadius.circular(5.r),
        ),
        child: Center(
            child: Text(
          title,
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(color: Colors.white),
        )),
      ),
    );
  }

  _buildWalletCard() {
    var balance = _walletDetail[0] == null || _walletDetail[0] == ''
        ? 0
        : _walletDetail[0];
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
            "${_getWalletBalanceTitle()}: $balance",
            style: Theme.of(context)
                .textTheme
                .bodyMedium!
                .copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }

  _buildThreeButton() {
    final double total = MediaQuery.sizeOf(context).width - 60.w;
    final bool showCards = _cardOn;
    final bool showBank = _achOn || _rtpOn;
    final int count = 1 + (showCards ? 1 : 0) + (showBank ? 1 : 0);
    final double small = count == 3 ? total * .29 : total * .48;
    final double large = count == 3 ? total * .42 : total * .48;
    return Row(
      mainAxisAlignment: count == 1
          ? MainAxisAlignment.start
          : MainAxisAlignment.spaceBetween,
      children: [
        _buildButtton(
            '${SharedResourcesManager.sharedResources_.coinType()}s',
            () => _launchButtonActions(ThreeButtonType.coins),
            small,
            selectedItem == 0),
        if (showCards)
          _buildButtton(
              'Cards',
              () => _launchButtonActions(ThreeButtonType.cards),
              small,
              selectedItem == 1),
        if (showBank)
          _buildButtton(
              'Bank Accounts',
              () => _launchButtonActions(ThreeButtonType.bankAccount),
              large,
              selectedItem == 2),
      ],
    );
  }

// // Draw three buttons
//   _buildCoinsButton(String title, GestureTapCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         height: 30.h,
//         width: (MediaQuery.sizeOf(context).width - 60.w) * .29,
//         decoration: BoxDecoration(
//           color: _coinsButtonColor, //Color.fromARGB(255, 255, 255, 255),
//           borderRadius: BorderRadius.circular(5.r),
//           border: Border.all(color: Colors.blueAccent),
//         ),
//         child: Center(
//             child: Text(
//           title,
//           style: Theme.of(context)
//               .textTheme
//               .bodyMedium!
//               .copyWith(color: _coinsTextColor),
//         )),
//       ),
//     );
//   }

//   _buildCardsButton(String title, GestureTapCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         height: 30.h,
//         width: (MediaQuery.sizeOf(context).width - 60.w) * .29,
//         decoration: BoxDecoration(
//           color: _cardsButtonColor, //Color.fromARGB(255, 255, 255, 255),
//           borderRadius: BorderRadius.circular(5.r),
//           border: Border.all(color: Colors.blueAccent),
//         ),
//         child: Center(
//             child: Text(
//           title,
//           style: Theme.of(context)
//               .textTheme
//               .bodyMedium!
//               .copyWith(color: _cardsTextColor),
//         )),
//       ),
//     );
//   }

//   _buildBankAccountsButton(String title, GestureTapCallback onTap) {
//     return InkWell(
//       onTap: onTap,
//       child: Container(
//         height: 30.h,
//         width: (MediaQuery.sizeOf(context).width - 60.w) * .42,
//         decoration: BoxDecoration(
//           color: _bankAccountButtonColor,
//           borderRadius: BorderRadius.circular(5.r),
//           border: Border.all(color: Colors.blueAccent),
//         ),
//         child: Center(
//             child: Text(
//           title,
//           style: Theme.of(context)
//               .textTheme
//               .bodyMedium!
//               .copyWith(color: _bankAccountTextColor),
//         )),
//       ),
//     );
//   }

  _buildButtton(
      String title, GestureTapCallback onTap, double width, bool isSelected) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: width,
        decoration: BoxDecoration(
          color: isSelected ? ColorPalette.primaryColor100 : null,
          borderRadius: BorderRadius.circular(5.r),
          border: Border.all(color: ColorPalette.primaryColor100),
        ),
        child: Center(
            child: Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium!.copyWith(
              color: isSelected ? Colors.white : Colors.black,
              fontWeight: isSelected ? FontWeight.bold : null),
        )),
      ),
    );
  }

  //currentSelection = ThreeButtonType.walletid;
  _launchButtonActions(ThreeButtonType type) {
    if (type == ThreeButtonType.coins) {
      setState(() {
        selectedItem = 0;
      });
    } else if (type == ThreeButtonType.cards) {
      setState(() {
        selectedItem = 1;
      });
    } else if (type == ThreeButtonType.bankAccount) {
      setState(() {
        selectedItem = 2;
      });
    } else {
      selectedItem = -1;
    }
  }

  /* _launchSendReceiveScreen(SendReceiveScreenType type) {
    Route route = MaterialPageRoute(
        builder: (_) => SendReceiveScreen(
              type: type,
              balance: double.tryParse(_walletDetail[0].toString())??0,
            ));
    Navigator.push(context, route);
  }*/

  _displayWidgets() {
    if (selectedItem == -1) {
      return _displayWalletData();
    } else if (selectedItem == 0) {
      return _displayCoinstData();
    } else if (selectedItem == 1) {
      return _displayCardsData();
    } else if (selectedItem == 2) {
      return _displayBankAccountData();
    }
  }

  String _getWalletTitle() {
    if (_transactionListType == 0) {
      if (_transactions.isEmpty) {
        return 'No BIX Points Transactions';
      }

      return 'All BIX Points Transactions';
    }
    if (_transactionListType == 1) {
      if (_transactions.isEmpty) {
        return 'No Bank Card Transactions';
      }
      return 'All Bank Card Transactions';
    }
    if (_transactionListType == 2) {
      if (_transactions.isEmpty) {
        return 'No Bank Account Transactions';
      }
      return 'All Bank Account Transactions';
    }
    return '';
  }

  String _getWalletBalanceTitle() {
    print(
        "selectedItem $selectedItem , _transactionListType $_transactionListType");
    if (_transactionListType == 0) {
      return 'Balance (BIX ${SharedResourcesManager.sharedResources_.coinType()}s)';
      // return 'All BIX Points Transactions';
    }
    if (_transactionListType == 1) {
      // if (_transactions.isEmpty) {
      //   return 'No Bank Card Transactions';
      // }
      // return 'All Bank Card Transactions';
      return 'Balance (Bank Cards)';
    }
    if (_transactionListType == 2) {
      return 'Balance (Bank Accounts)';
    }
    return 'Balance (BIX ${SharedResourcesManager.sharedResources_.coinType()}s)';
  }

  _displayWalletData() {
    List _sourceIds = _transactions.map((e) => e['sourceTxID']).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getWalletTitle(),
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(fontWeight: FontWeight.bold),
        ),
        for (int i = 0; i < _transactions.length; i++)
          TransactionCard(
              isCompleted: _sourceIds.contains(_transactions[i]['txID']),
              isBankTransaction: _transactionListType == 2,
              transaction: _transactions[i],
              balance: _walletDetail[0].toString())
      ],
    );
  }

  _showNotImplemented(String function) {
    AppDialogImpl.showInfoDialog(
      context,
      () {
        Navigator.pop(context);
      },
      message1: '$function',
      message2: 'is not implemented yet.',
    );
  }

  _displayCoinstData() {
    return Container(
      child: Column(
        children: [
          _buildListTile('Request Payment', ImageStorage.file, () async {
            Route route = MaterialPageRoute(
              builder: (_) => RequestPaymentScreen(
                balance: _walletDetail[0].isEmpty
                    ? 0
                    : double.tryParse(_walletDetail[0].toString()) ?? 0,
              ),
            );
            Navigator.push(context, route);
            //_launchSendReceiveScreen(SendReceiveScreenType.receive);
          }),
          SizedBox(
            height: 3.h,
          ),
          _buildListTile('Pay to BIX Member', ImageStorage.list, () async {
            Map<String, String> body_ = {};
            Route route = MaterialPageRoute(
              builder: (_) => MakePaymentScreen(
                body_: body_,
                balance: _walletDetail[0].isEmpty
                    ? 0
                    : double.tryParse(_walletDetail[0].toString()) ?? 0,
              ),
            );
            Navigator.push(context, route);
          }),
          SizedBox(
            height: 3.h,
          ),
          if (_achOn) ...[
            _buildListTile('Pay to Bank Account', ImageStorage.file, () async {
              _showNotImplemented('Pay to Bank Account');
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_cardOn) ...[
            _buildListTile('Buy with Credit Card', ImageStorage.list, () async {
              if (!await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.bankCard)) {
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: 'You must first register bank card',
                  message2: 'before buying BIX Points.',
                );
                return;
              }
              Route route = MaterialPageRoute(
                builder: (_) => BuyCoinsWithBankCardScreen(
                  balance: _walletDetail[0].isEmpty
                      ? 0
                      : double.tryParse(_walletDetail[0].toString()) ?? 0,
                  isBank: false,
                ),
              );
              Navigator.push(context, route);
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_achOn) ...[
            _buildListTile('Buy with Bank Account', ImageStorage.file, () async {
              if (!await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.bankAccount)) {
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: 'You must first register bank account',
                  message2: 'before buying BIX Points.',
                );
                return;
              }
              Route route = MaterialPageRoute(
                builder: (_) => BuyCoinsWithBankCardScreen(
                  balance: _walletDetail[0].isEmpty
                      ? 0
                      : double.tryParse(_walletDetail[0].toString()) ?? 0,
                  isBank: true,
                ),
              );
              Navigator.push(context, route);
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_rtpOn) ...[
            _buildListTile('Buy with Debit Card', ImageStorage.list, () async {
              _showNotImplemented('Buy with Debit Card');
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          // Portal only (bixSystem.html), never released in bixWallet: Request Return, Process Return, Cash-out
          // _buildListTile('Request Return', ImageStorage.file, () async {
          //   _showNotImplemented('Request Return');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          // _buildListTile('Process Return', ImageStorage.list, () async {
          //   _showNotImplemented('Process Return');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          // _buildListTile('Cash-out BIX Points', ImageStorage.file, () async {
          //   _showNotImplemented('Cash-out BIX Points');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          _buildListTile('List Transactions', ImageStorage.list, () async {
            setState(() {
              selectedItem = -1;
              _transactionListType = 0;
            });
            _getWalletDetails();
          }),
        ],
      ),
    );
  }

  _displayCardsData() {
    return Container(
      child: Column(
        children: [
          _buildListTile('Stored Card Payment', ImageStorage.list, () async {
            if (!await CredentialDataSourceImpl.isCredentialsExist(
                PersistenceResources.bankCard)) {
              AppDialogImpl.showInfoDialog(
                context,
                () {
                  Navigator.pop(context);
                },
                message1: 'No Bank Card  registered !',
                message2: 'Register new Bank Card.',
              );
              return;
            }
            String bankData = await CredentialDataSourceImpl.readFromFile(
                PersistenceResources.bankCard);
            List<String> accountDataList = bankData.split(';');
            Map<String, String> body_ = {};
            Route route = MaterialPageRoute(
              builder: (_) => StoredDataMakePaymentScreen(
                  isFromQR: false,
                  body_: body_,
                  balance: _walletDetail[0].isEmpty
                      ? 0
                      : double.tryParse(_walletDetail[0].toString()) ?? 0,
                  bankaccountname: accountDataList.first,
                  transactionType: TransactionType.card),
            );
            Navigator.push(context, route);
          }),
          SizedBox(
            height: 3.h,
          ),
          _buildListTile('New Card Payment', ImageStorage.file, () async {
            Route route = MaterialPageRoute(
              builder: (_) => const NewCardPayment(),
            );
            Navigator.push(context, route);
          }),
          SizedBox(
            height: 3.h,
          ),
          // Portal only (bixSystem.html), never released in bixWallet: Request Return, Process Return
          // _buildListTile('Request Return', ImageStorage.list, () async {
          //   _showNotImplemented('Request Return');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          // _buildListTile('Process Return', ImageStorage.file, () async {
          //   _showNotImplemented('Process Return');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          if (!_creditRegistered) ...[
            _buildListTile('Register Credit Card', ImageStorage.file, () async {
              if (await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.bankCard)) {
                String? data = await CredentialDataSourceImpl.readFromFile(
                    PersistenceResources.bankCardDetail);
                AppDialogImpl.showInfoDialogBankCard(context, () {
                  Navigator.pop(context);
                },
                    message1: 'Card already registered !',
                    message2: 'Delete it before registration. ',
                    data: data);
                return;
              }
              Route route = MaterialPageRoute(
                builder: (_) => const RegisterCardScreen(),
              );
              Navigator.push(context, route).then((_) => _loadCardState());
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_creditRegistered) ...[
            _buildListTile('Delete Credit Card', ImageStorage.list, () async {
              //=================================================================================
              if (await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.creditCardData)) {
                String data = await _cardDisplayData(false);
                _deleteCardDialog(context, data, isDebit: false);
                return;
              } else {
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: 'The Card is not registered !',
                  message2: 'It can not be deleted.',
                );
              }
              //=================================================================================
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          _buildListTile('Daily Report', ImageStorage.file, () async {
            _showNotImplemented('Daily Report');
          }),
          SizedBox(
            height: 3.h,
          ),
          _buildListTile('Monthly Report', ImageStorage.list, () async {
            _showNotImplemented('Monthly Report');
          }),
          SizedBox(
            height: 3.h,
          ),
          _buildListTile('List Transactions', ImageStorage.list, () async {
            setState(() {
              selectedItem = -1;
              _transactionListType = 1;
              _getWalletDetails();
            });
          }),
        ],
      ),
    );
  }

  _displayBankAccountData() {
    return Container(
      child: Column(
        children: [
          if (_achOn) ...[
            _buildListTile('Issue Invoice', ImageStorage.file, () async {
              Route route = MaterialPageRoute(
                builder: (_) => RequestInvoiceScreen(
                  balance: 0.0 ??
                      (_walletDetail[0].isEmpty
                          ? 0
                          : double.tryParse(_walletDetail[0].toString())),
                ),
              );
              Navigator.push(context, route);
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_achOn) ...[
            _buildListTile('Make Payment (ACH)', ImageStorage.list, () async {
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
              Map<String, String> body_ = {};
              Route route = MaterialPageRoute(
                builder: (_) => StoredDataMakePaymentScreen(
                  isFromQR: false,
                  body_: body_,
                  balance: _walletDetail[0].isEmpty
                      ? 0
                      : double.tryParse(_walletDetail[0].toString()) ?? 0,
                  bankaccountname: accountDataList.first,
                  transactionType: TransactionType.bank,
                ),
              );
              Navigator.push(context, route);
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_rtpOn) ...[
            _buildListTile('Pay with Debit Card', ImageStorage.file, () async {
              if (!await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.debitCardData)) {
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: 'Debit Card is not registered',
                  message2: 'Register new Debit Card',
                );
                return;
              }
              Route route = MaterialPageRoute(
                builder: (_) => const DebitCardPaymentScreen(),
              );
              Navigator.push(context, route);
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_achOn) ...[
            _buildListTile('Fetch Payment', ImageStorage.list, () async {
              _showNotImplemented('Fetch Payment');
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          // Portal only (bixSystem.html), never released in bixWallet: Request Return, Process Return
          // _buildListTile('Request Return', ImageStorage.file, () async {
          //   _showNotImplemented('Request Return');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          // _buildListTile('Process Return', ImageStorage.list, () async {
          //   _showNotImplemented('Process Return');
          // }),
          // SizedBox(
          //   height: 3.h,
          // ),
          if (_achOn && !_accountRegistered) ...[
            _buildListTile('Register Bank Account', ImageStorage.list, () async {
              if (await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.bankAccount)) {
                String? data = await CredentialDataSourceImpl.readFromFile(
                    PersistenceResources.bankAccountDetail);
                AppDialogImpl.showInfoDialogBankAccount(context, () {
                  Navigator.pop(context);
                },
                    message1: 'Bank Account already registered !',
                    message2: 'Delete it before registration. ',
                    data: data);
                return;
              }
              Route route = MaterialPageRoute(
                builder: (_) => const RegisterBankAccountScreen(),
              );
              Navigator.push(context, route).then((_) => _loadCardState());
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_achOn && _accountRegistered) ...[
            _buildListTile('Delete Bank Account', ImageStorage.file, () async {
              //=================================================================================
              String? data = await CredentialDataSourceImpl.readFromFile(
                  PersistenceResources.bankAccountDetail);
              if (await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.bankAccount)) {
                _deleteBADialog(context, data);
                return;
              } else {
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: 'The Account is not registered !',
                  message2: 'It can not be deleted.',
                );
              }
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_rtpOn && !_debitRegistered) ...[
            _buildListTile('Register Debit Card', ImageStorage.list, () async {
              if (await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.debitCard)) {
                String? data = await CredentialDataSourceImpl.readFromFile(
                    PersistenceResources.debitCardDetail);
                AppDialogImpl.showInfoDialogBankCard(context, () {
                  Navigator.pop(context);
                },
                    message1: 'Card already registered !',
                    message2: 'Delete it before registration. ',
                    data: data);
                return;
              }
              Route route = MaterialPageRoute(
                builder: (_) => const RegisterCardScreen(isDebit: true),
              );
              Navigator.push(context, route).then((_) => _loadCardState());
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          if (_rtpOn && _debitRegistered) ...[
            _buildListTile('Delete Debit Card', ImageStorage.file, () async {
              if (await CredentialDataSourceImpl.isCredentialsExist(
                  PersistenceResources.debitCardData)) {
                String data = await _cardDisplayData(true);
                _deleteCardDialog(context, data, isDebit: true);
              } else {
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: 'The Debit Card is not registered !',
                  message2: 'It can not be deleted.',
                );
              }
            }),
            SizedBox(
              height: 3.h,
            ),
          ],
          _buildListTile('List Transactions', ImageStorage.list, () async {
            setState(() {
              selectedItem = -1;
              _transactionListType = 2;
              _getWalletDetails();
            });
          }),
        ],
      ),
    );
  }

  _deleteBADialog(BuildContext context, data) {
    AppDialogImpl.showOptionDialogBankAccount(context, () async {
      Navigator.of(context).pop();
      AppDialogImpl.showLoadingDialog(context);
      try {
        final String senderEmail =
            (await AuthDataSourceImpl.readFromFile()).split(',')[0];
        final String stored = await CredentialDataSourceImpl.readFromFile(
            PersistenceResources.bankAccount);
        Map<String, dynamic>? reply = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().wallet.bankAccountsDeleteBankAccount,
            body: {
              'senderEmail': senderEmail,
              'bankAccountFriendlyName': stored.split(';')[0],
              'sender': 'mobile',
            },
            responseConverter: (_) => _);
        Navigator.of(context).pop();
        if (reply == null ||
            reply['status'] == 'Info' ||
            reply['status'] == 'Error') {
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.of(context).pop();
          },
              message1: reply?['messageLine1'] ?? 'Error',
              message2: reply?['messageLine2'] ?? 'Bank Account not deleted.');
          return;
        }
        for (final String file in [
          PersistenceResources.bankAccount,
          PersistenceResources.bankAccountDetail,
          PersistenceResources.bankAccountData
        ]) {
          try {
            await CredentialDataSourceImpl.deleteFile(file);
          } catch (_) {}
        }
        await _loadCardState();
        AppDialogImpl.showSuccessDialog(context, () {
          Navigator.of(context).pop();
        },
            message1: reply['messageLine1'] ?? 'Bank Account deleted !',
            message2: reply['messageLine2'] ?? '');
      } on AppError catch (e) {
        Navigator.of(context).pop();
        AppDialogImpl.showFailureDialog(context, () {
          Navigator.of(context).pop();
        }, message1: e.message1, message2: e.message2);
      }
    }, () {
      Navigator.pop(context);
    },
        message1: 'Delete Bank Account !',
        message2: 'Do you want to delete Bank Account ? ',
        data: data);
  }

  Future<String> _cardDisplayData(bool isDebit) async {
    final String detail = await CredentialDataSourceImpl.readFromFile(isDebit
        ? PersistenceResources.debitCardDetail
        : PersistenceResources.bankCardDetail);
    if (detail.split(';').length >= 5) return detail;
    try {
      final Map<String, dynamic> card = jsonDecode(
          await CredentialDataSourceImpl.readFromFile(isDebit
              ? PersistenceResources.debitCardData
              : PersistenceResources.creditCardData));
      final String number = (card['cardNumber'] ?? '').toString();
      final String masked = number.length > 8
          ? '${number.substring(0, 4)}${'*' * (number.length - 8)}${number.substring(number.length - 4)}'
          : number;
      return '${card['cardOwner'] ?? ''};$masked;${card['expirationMonth'] ?? ''};'
          '${card['expirationYear'] ?? ''};***';
    } catch (_) {
      return detail;
    }
  }

  Future<String> _storedCardFriendlyName(bool isDebit) async {
    try {
      final String? plain = await CredentialDataSourceImpl.readFromFile(
          isDebit
              ? PersistenceResources.debitCardData
              : PersistenceResources.creditCardData);
      final String name =
          (jsonDecode(plain ?? '{}')['cardFriendlyName'] ?? '').toString();
      if (name.isNotEmpty) return name;
    } catch (_) {}
    final String? stored = await CredentialDataSourceImpl.readFromFile(
        isDebit ? PersistenceResources.debitCard : PersistenceResources.bankCard);
    return (stored ?? '').split(';')[0].replaceAll('_', ' ');
  }

  _deleteCardDialog(BuildContext context, String? data,
      {required bool isDebit}) {
    final String cardName = isDebit ? 'Debit Card' : 'Credit Card';
    AppDialogImpl.showOptionDialogBankCard(context, () async {
      Navigator.of(context).pop();
      AppDialogImpl.showLoadingDialog(context);
      try {
        final String senderEmail =
            (await AuthDataSourceImpl.readFromFile()).split(',')[0];
        final String friendlyName = await _storedCardFriendlyName(isDebit);
        final Map<String, String> body = isDebit
            ? {
                'senderEmail': senderEmail,
                'debitCardFriendlyName': friendlyName,
                'sender': 'mobile',
              }
            : {
                'senderEmail': senderEmail,
                'bankCardCardFriendlyName': friendlyName,
                'sender': 'mobile',
              };
        Map<String, dynamic>? reply = await HttpClientImpl.handleRequest(
            apiEndpoint: isDebit
                ? ApiEndpointProvider().wallet.bankAccountsDeleteDebitCard
                : ApiEndpointProvider().wallet.bankCardsDeleteCreditCard,
            body: body,
            responseConverter: (_) => _);
        Navigator.of(context).pop();
        if (reply == null ||
            reply['status'] == 'Info' ||
            reply['status'] == 'Error') {
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.of(context).pop();
          },
              message1: reply?['messageLine1'] ?? 'Error',
              message2: reply?['messageLine2'] ?? '$cardName not deleted.');
          return;
        }
        for (final String file in isDebit
            ? [
                PersistenceResources.debitCard,
                PersistenceResources.debitCardDetail,
                PersistenceResources.debitCardData
              ]
            : [
                PersistenceResources.bankCard,
                PersistenceResources.bankCardDetail,
                PersistenceResources.creditCardData
              ]) {
          try {
            await CredentialDataSourceImpl.deleteFile(file);
          } catch (_) {}
        }
        await _loadCardState();
        AppDialogImpl.showSuccessDialog(context, () {
          Navigator.of(context).pop();
        },
            message1: reply['messageLine1'] ?? '$cardName deleted !',
            message2: reply['messageLine2'] ?? '');
      } on AppError catch (e) {
        Navigator.of(context).pop();
        AppDialogImpl.showFailureDialog(context, () {
          Navigator.of(context).pop();
        }, message1: e.message1, message2: e.message2);
      }
    }, () {
      Navigator.pop(context);
    },
        message1: 'Delete $cardName !',
        message2: 'Do you want to Delete $cardName ? ',
        data: data);
  }

  _buildListTile(String title, String iconPath, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: ((MediaQuery.sizeOf(context).width)) + 35,
        height: 47,
        decoration: BoxDecoration(
          color:
              ColorPalette.primaryColor100, // Background color of the container
          borderRadius: BorderRadius.circular(5), // Rounded corners
        ), // Closing BoxDecoration

        child: Row(
          mainAxisAlignment: MainAxisAlignment.start, // Centering the content
          children: [
            const SizedBox(width: 10), // Spacing between icon and text
            Image.asset(
              iconPath, // Your image URL here
              width: 25,
              height: 25,
            ), // Closing Image
            const SizedBox(width: 10), // Spacing between icon and text
            Text(title,
                style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 15)), // Closing Text
          ], // Closing children
        ), // Closing Row
      ),
    ); // Closing Center
  }

  /*_buildListTile(String title, IconData iconData, VoidCallback onTap) {
    int height = 40;
    return InkWell(
      onTap: onTap,
      child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 0.w),      
      child: SizedBox(
        height: height.h,
        width: ((MediaQuery.sizeOf(context).width) / 1.5) + 35,
        child: Row(
          children: [
            Container(
            width: 35,
            height: height.h,
            decoration: BoxDecoration(
              
              color: const Color.fromARGB(255, 0, 0, 255), // Background color with opacity
              image: const DecorationImage(
                image: AssetImage(ImageStorage.icontemp), // Path to your image asset
                fit: BoxFit.contain, // Controls how the image is fitted inside the container
                alignment: Alignment.center, // Aligns the image in the center
              
              ),
              
            ),
            
            ),
            Container(
            width: (MediaQuery.sizeOf(context).width) / 1.5,
            height: height.h,
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 0, 0, 255), // Background color with opacity
              borderRadius: BorderRadius.circular(0), // Optional: Adds rounded corners
            ),
            
            ),
          ],
        ),
      ),
    ),
);
  }*/
}
