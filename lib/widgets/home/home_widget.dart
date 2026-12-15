// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:crypton/crypton.dart';
import 'package:flutter/material.dart';
import 'package:wallet/utils/qr_scanner.dart';
import 'package:image_picker/image_picker.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/main.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/test-one.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/encryption/RSA_en.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/firebase_notifications.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/app/app.dart';
import 'package:wallet/widgets/auth/email_signin_screen.dart';
import 'package:wallet/widgets/auth/register_screen.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/home/dashboard_screen.dart';
import 'package:wallet/widgets/home/membership_screen.dart';
import 'package:wallet/widgets/home/server_login.dart';

import 'photo_screen.dart';
import 'settings_screen.dart';
import 'wallet_screen.dart';

class HomeWidget extends StatefulWidget {
  final int? currentPageIndex;
  final dashBoardData;
  const HomeWidget({super.key, this.currentPageIndex, this.dashBoardData});

  @override
  State<HomeWidget> createState() => _HomeWidgetState();
}

class _HomeWidgetState extends State<HomeWidget> {
  int currentPageIndex = 0;
  List<Widget> _widgets = [];
  bool isDashboard = true;
  BottomType _selecteBottomType = BottomType.dashboard;
  Widget _homeWidget = const SizedBox();
  @override
  void initState() {
    initializeTimer();
    initDashBoardData();
    if (widget.currentPageIndex != null) {
      currentPageIndex = widget.currentPageIndex!;
    }
    _homeWidget = DashBoardScreen(
      dashBoardData: widget.dashBoardData,
    );
    super.initState();
    NotificationInbox.homeShown();
  }

  @override
  void dispose() {
    NotificationInbox.homeClosed();
    super.dispose();
  }

  initDashBoardData() {
    _widgets = [];
    if (isDashboard) {
      _widgets.addAll([
        DashBoardScreen(
          dashBoardData: widget.dashBoardData,
        ),
        const WalletScreen(),
        const MemberShipScreen(),
        const SettingsScreen()
      ]);
    } else {
      _widgets.addAll([
        PhotoScreen(
          onTap: () {
            isDashboard = !isDashboard;
            initDashBoardData();
            setState(() {});
          },
        ),
        const SizedBox(),
        const MemberShipScreen(),
        const SettingsScreen()
      ]);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
          child: Column(
        children: [
          AppBar(
            backgroundColor: Colors.transparent,
            flexibleSpace: Image.asset(
              SharedResourcesManager.sharedResources_.header(),
              fit: BoxFit.fill,
              width: MediaQuery.sizeOf(context).width,
            ),
          ),
          Expanded(
            child: _homeWidget ?? _widgets[currentPageIndex],
          )
        ],
      )),
      bottomNavigationBar: Theme(
        data: Theme.of(context)
            .copyWith(canvasColor: ColorPalette.primaryColor100),
        child: BottomNavigationBar(
          showSelectedLabels: true,
          showUnselectedLabels: true,
          fixedColor: Colors.white,
          unselectedItemColor: Colors.white,
          onTap: (_) async {
            _handleOnTap(_);
            return;
            if (_ == 0) {
              isDashboard = !isDashboard;
              initDashBoardData();
              setState(() {
                currentPageIndex = _;
              });
              return;
            }
            if (_ == 1 && !isDashboard) {
              AppDialogImpl.showWebLoginDialog(
                context,
                () {
                  Navigator.pop(context);
                  ImagePicker().pickImage(source: ImageSource.camera);
                },
                () {
                  Navigator.pop(context);
                },
                message1: "Login to remote Web Server",
                message2: "using QR code",
              );
              return;
            }
            if (_ == 3) {
              try {
                await HttpClientImpl.handleRequest(
                  apiEndpoint: ApiEndpointProvider().auth.logout,
                  body: {
                    "senderEmail":
                        (await AuthDataSourceImpl.readFromFile()).split(',')[0],
                    "sender": 'mobile'
                  },
                );

                // await AuthDataSourceImpl.deleteFile();
              } catch (e) {}
              UserStorage.clearUser();
              exit(0);
            } else {
              setState(() {
                currentPageIndex = _;
              });
            }
          },
          items: 1 == 1
              ? _getItems(_selecteBottomType)
              : isDashboard
                  ? [
                      const BottomNavigationBarItem(
                        icon: Icon(
                          Icons.wallet,
                        ),
                        label: 'Wallet',
                      ),
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.person), label: 'User ID'),
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.card_membership), label: 'Contacts'),
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.logout), label: 'Logout'),
                    ]
                  : [
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.dashboard), label: 'Dashboard'),
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.person_search), label: 'Log In'),
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.card_membership), label: 'Contacts'),
                      const BottomNavigationBarItem(
                          icon: Icon(Icons.logout), label: 'Logout'),
                    ],
        ),
      ),
    );
  }

  List<BottomNavigationBarItem> _getItems(BottomType type) {
    if (type == BottomType.dashboard) {
      return [
        const BottomNavigationBarItem(
          icon: Icon(
            Icons.wallet,
          ),
          label: 'Wallet',
        ),
        const BottomNavigationBarItem(
            icon: Icon(Icons.person), label: 'User ID'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.card_membership), label: 'Contacts'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.logout), label: 'Logout'),
      ];
    }
    if (type == BottomType.wallet) {
      return [
        const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard), label: 'Dashboard'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.person), label: 'User ID'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.card_membership), label: 'Contacts'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.logout), label: 'Logout'),
      ];
    }
    if (type == BottomType.userId) {
      return [
        const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard), label: 'Dashboard'),
        const BottomNavigationBarItem(
          icon: Icon(
            Icons.wallet,
          ),
          label: 'Wallet',
        ),
        const BottomNavigationBarItem(
            icon: Icon(Icons.person_search), label: 'Log In'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.card_membership), label: 'Contacts'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.logout), label: 'Logout'),
      ];
    }
    if (type == BottomType.contacts) {
      return [
        const BottomNavigationBarItem(
            icon: Icon(Icons.dashboard), label: 'Dashboard'),
        const BottomNavigationBarItem(
          icon: Icon(
            Icons.wallet,
          ),
          label: 'Wallet',
        ),
        const BottomNavigationBarItem(
            icon: Icon(Icons.person), label: 'User ID'),
        const BottomNavigationBarItem(
            icon: Icon(Icons.logout), label: 'Logout'),
      ];
    }
    return [];
  }

  _handleOnTap(int index) {
    if (_selecteBottomType == BottomType.dashboard) {
      if (index == 0) {
        _homeWidget = const WalletScreen();
        _selecteBottomType = BottomType.wallet;
      } else if (index == 1) {
        _homeWidget = PhotoScreen(
          onTap: () {
            _homeWidget = DashBoardScreen(
              dashBoardData: widget.dashBoardData,
            );
            _selecteBottomType = BottomType.dashboard;
            setState(() {});
          },
        );
        _selecteBottomType = BottomType.userId;
      } else if (index == 2) {
        _homeWidget = const MemberShipScreen();
        _selecteBottomType = BottomType.contacts;
      } else if (index == 3) {
        // perfromLogin
        _performLogOut();
        // _selecteBottomType == BottomType.logout;
      }
    } else if (_selecteBottomType == BottomType.wallet) {
      if (index == 0) {
        _homeWidget = DashBoardScreen(
          dashBoardData: widget.dashBoardData,
        );
        _selecteBottomType = BottomType.dashboard;
      } else if (index == 1) {
        _homeWidget = PhotoScreen(
          onTap: () {
            _homeWidget = DashBoardScreen(
              dashBoardData: widget.dashBoardData,
            );
            _selecteBottomType = BottomType.dashboard;
            setState(() {});
          },
        );
        _selecteBottomType = BottomType.userId;
      } else if (index == 2) {
        _homeWidget = const MemberShipScreen();
        _selecteBottomType = BottomType.contacts;
      } else if (index == 3) {
        // perfromLogin
        _performLogOut();
        // _selecteBottomType == BottomType.logout;
      }
    } else if (_selecteBottomType == BottomType.userId) {
      if (index == 0) {
        _homeWidget = DashBoardScreen(
          dashBoardData: widget.dashBoardData,
        );
        _selecteBottomType = BottomType.dashboard;
      } else if (index == 1) {
        _homeWidget = const WalletScreen();
        _selecteBottomType = BottomType.wallet;
      } else if (index == 2) {
        // _homeWidget = WebLogin();
        _performWebLogin();
        // _selecteBottomType == BottomType.wallet;
      } else if (index == 3) {
        _homeWidget = const MemberShipScreen();
        _selecteBottomType = BottomType.contacts;
      } else if (index == 4) {
        // perfromLogin
        _performLogOut();
        // _selecteBottomType == BottomType.logout;
      }
    } else if (_selecteBottomType == BottomType.contacts) {
      if (index == 0) {
        _homeWidget = DashBoardScreen(
          dashBoardData: widget.dashBoardData,
        );
        _selecteBottomType = BottomType.dashboard;
      } else if (index == 1) {
        _homeWidget = const WalletScreen();
        _selecteBottomType = BottomType.wallet;
      } else if (index == 2) {
        _homeWidget = PhotoScreen(
          onTap: () {
            _homeWidget = DashBoardScreen(
              dashBoardData: widget.dashBoardData,
            );
            _selecteBottomType = BottomType.dashboard;
            setState(() {});
          },
        );
        _selecteBottomType = BottomType.userId;
      } else if (index == 3) {
        // perfromLogin
        _performLogOut();
        // _selecteBottomType == BottomType.logout;
      }
    }
    setState(() {});
  }

  _performWebLogin() async {
    if (1 == 2) {
      // print("Data is ${_data} ${await AppEncryter.decryptUsingRSA(_data)}");
      return;
    }
    AppDialogImpl.showWebLoginDialog(
      context,
      () async {
        Navigator.pop(context);
        // ImagePicker().pickImage(source: ImageSource.camera);
        String barcodeScanRes = await QrScanner.scan(context);

        if (barcodeScanRes.isEmpty) {
          return;
        }
        _callWebLogin(barcodeScanRes);
      },
      () {
        Navigator.pop(context);
      },
      message1: "Login to remote Web Server",
      message2: "using QR code",
    );
  }

  String _leafCertificate(String chain) {
    const String end = '-----END CERTIFICATE-----';
    final int i = chain.indexOf(end);
    return i < 0 ? chain : chain.substring(0, i + end.length);
  }

  Future<String?> _askWebLoginPassword() {
    final TextEditingController controller = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Login to remote Web Server'),
        content: TextField(
          controller: controller,
          obscureText: true,
          autofocus: true,
          decoration: const InputDecoration(hintText: 'Password'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, controller.text),
              child: const Text('OK')),
        ],
      ),
    );
  }

  _callWebLogin(String barcodeScanRes) async {
    final String? password = await _askWebLoginPassword();
    if (password == null || password.isEmpty) return;
    AppDialogImpl.showLoadingDialog(context);
    try {
      String fileData = await AuthDataSourceImpl.readFromFile();
      String storedEmail = fileData.split(',')[0];
      String email = '';
      try {
        email = AppEncryter.decrypt(fileData.split(',')[1], password);
      } catch (_) {}
      if (email != storedEmail) {
        Navigator.pop(context);
        AppDialogImpl.showFailureDialog(context, () {
          Navigator.pop(context);
        }, message1: 'Password is not correct', message2: 'Please try again');
        return;
      }
      String webUrl = barcodeScanRes.trim();
      while (webUrl.endsWith('/')) {
        webUrl = webUrl.substring(0, webUrl.length - 1);
      }
      Map<String, dynamic> data = await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider().auth.webLogin(webUrl),
          body: {
            "senderEmail": storedEmail,
            "senderPIN": await AppEncryter.hash(password),
            "sender": "mobile",
            "firebase_token": (await FirebaseNotifications.getToken()) ?? "-"
          },
          responseConverter: (_) => _);
      Navigator.pop(context);
      if (data['status'] == "Info" ||
          data['status'] == "Error" ||
          data['status'] == 'Info-Local') {
        AppDialogImpl.showInfoDialog(context, () {
          Navigator.pop(context);
        }, message1: data['messageLine1'], message2: data['messageLine2']);
        return;
      }
      User user = UserStorage.getUser();
      final dynamic d = data['data'];
      user = user.copyWith(
          webLogin: d is List && d.length > 1 ? d[1].toString() : null,
          webLoginUrl: webUrl);
      UserStorage.setUser(user);
      AppDialogImpl.showSuccessDialog(
        context,
        () {
          Navigator.pop(context);
          _homeWidget = const DashBoardScreen();
          _selecteBottomType = BottomType.dashboard;
          setState(() {});
        },
        title: "OK",
        message1: (data['messageLine1'] ?? '') == ''
            ? "Logged in"
            : data['messageLine1'],
        message2: (data['messageLine2'] ?? '') == ''
            ? "to remote Web Server"
            : data['messageLine2'],
      );
    } on AppError catch (e) {
      Navigator.pop(context);
      AppDialogImpl.showFailureDialog(context, () {
        Navigator.pop(context);
      }, message1: e.message1, message2: e.message2);
    } catch (e) {
      Navigator.pop(context);
      AppDialogImpl.showFailureDialog(context, () {
        Navigator.pop(context);
      });
    }
  }

  // Challenge / Response Web Login, kept for the later protocol action
  _callWebLoginChallenge(String barcodeScanRes) async {
    AppDialogImpl.showLoadingDialog(context);

    try {
      String fileData = await AuthDataSourceImpl.readFromFile();
      String storedEmail = fileData.split(',')[0];
      String publicKey = _leafCertificate(
          await CredentialDataSourceImpl.readFromFile(
              PersistenceResources.certificatePem));
      Map<String, dynamic> data = await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider().auth.authRequest(barcodeScanRes),
          body: {
            "senderEmail": storedEmail,
            "sender": "mobile",
            "publicKey": publicKey
          },
          responseConverter: (_) => _);

      if (data['status'] == "Info" ||
          data['status'] == "Error" ||
          data['status'] == 'Info-Local') {
        Navigator.pop(context);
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
        // add the value in directory
        final String? pin = await _askWebLoginPassword();
        if (pin == null || pin.isEmpty) {
          Navigator.pop(context);
          return;
        }
        String pri = await FetchCredentials.readPrivateKey(pin);
        var d = data['data'][0];
        String challengeReply = await AppRSA.run(d, pri);
        data = await _performLogin(challengeReply, barcodeScanRes);
        User user = UserStorage.getUser();
        user = user.copyWith(
            webLogin: data['data'][0], webLoginUrl: barcodeScanRes);
        UserStorage.setUser(user);
        Navigator.pop(context);
        AppDialogImpl.showSuccessDialog(
          context,
          () {
            Navigator.pop(context);
            _homeWidget = const DashBoardScreen();
            _selecteBottomType = BottomType.dashboard;
            setState(() {});
          },
          title: "OK",
          message1:
              data['messageLine1'] == "" ? "QR scanned" : data['messageLine1'],
          message2: data['messageLine2'] == ""
              ? "click on login to continue"
              : data['messageLine2'],
        );
      }
    } on AppError catch (e) {
      Navigator.pop(context);
      AppDialogImpl.showFailureDialog(context, () {
        Navigator.pop(context);
      }, message1: e.message1, message2: e.message2);
    } catch (e) {
      Navigator.pop(context);
      AppDialogImpl.showFailureDialog(
        context,
        () {
          Navigator.pop(context);
        },
      );
    }
  }

  _performLogin(String challengeReply, String barcodeScanRes) async {
    try {
      String fileData = await AuthDataSourceImpl.readFromFile();
      String storedEmail = fileData.split(',')[0];

      Map<String, dynamic> data = await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider().auth.loginRequest(barcodeScanRes),
          body: {
            "senderEmail": storedEmail,
            "sender": "mobile",
            "challengeReply": challengeReply
          },
          responseConverter: (_) => _);
      return data;
    } catch (e) {}
  }

  _performLogOut() async {
    try {
      await HttpClientImpl.handleRequest(
        apiEndpoint: ApiEndpointProvider().auth.logout,
        body: {
          "senderEmail":
              (await AuthDataSourceImpl.readFromFile()).split(',')[0],
          "sender": 'mobile'
        },
      );

      if (UserStorage.getUser().webLogin != null) {
        await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider()
              .auth
              .webServerLogout(UserStorage.getUser().webLoginUrl!),
          body: {
            "senderEmail":
                (await AuthDataSourceImpl.readFromFile()).split(',')[0],
            "sender": 'mobile'
          },
        );
      }
      // await AuthDataSourceImpl.deleteFile();
    } catch (e) {}
    UserStorage.clearUser();
    exit(0);
  }
}

enum BottomType { dashboard, wallet, userId, contacts, logout, login }
