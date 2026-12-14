// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/audio/audio_service.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/firebase_notifications.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/auth/register_address_screen.dart';
import 'package:wallet/widgets/auth/register_screen.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/explaination/explaination_screen.dart';
import 'package:wallet/widgets/home/home_widget.dart';

enum UserType { newUser, verifieduser }

class PasswordSignInScreen extends StatefulWidget {
  final String email;
  final UserType userType;
  const PasswordSignInScreen(
      {super.key, required this.email, required this.userType});

  @override
  State<PasswordSignInScreen> createState() => _PasswordSignInScreenState();
}

class _PasswordSignInScreenState extends State<PasswordSignInScreen> {
  TextEditingController _passWordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String? _loginItem(dynamic value, int index) {
    final List<String> items = value.toString().split(",");
    if (index >= items.length) return null;
    final String item = items[index].trim();
    return item.isEmpty || item == "-" ? null : item;
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Stack(
          children: [
            Stack(
              fit: StackFit.loose,
              children: [
                Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                      image: AssetImage(
                          SharedResourcesManager.sharedResources_.background()),
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                AppBar(
                  leading: const SizedBox(),
                  backgroundColor: Colors.transparent,
                )
              ],
            ),
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 220.h,
                    ),
                    // Text(
                    //   'Enter PIN',
                    //   style: Theme.of(context)
                    //       .textTheme
                    //       .displaySmall!
                    //       .copyWith(color: Colors.white),
                    // ),
                    // SizedBox(
                    //   height: 5.h,
                    // ),
                    // AppTextField(
                    //   hint: 'PIN (8 digits)',
                    //   controller: _passWordController,
                    //   isObscure: true,
                    //   keyboardType: TextInputType.number,
                    //   // backgroundColor:Color.fromARGB(149, 8, 243, 67),
                    //   inputFormatters: [
                    //     FilteringTextInputFormatter.digitsOnly,
                    //     LengthLimitingTextInputFormatter(8)
                    //   ],

                    //   validator: (_) => Validators.passwordValidator(_!),
                    //   onTap: () {}, //handleFocuse(),
                    // ),
                    Text(
                      'Enter PIN (8 digits)',
                      style: Theme.of(context)
                          .textTheme
                          .displaySmall!
                          .copyWith(color: Colors.white, fontSize: 18.sp),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),

                    // InkWell(
                    //   onTap: () {
                    //     SystemSoundService.playSystemSound();
                    //   },
                    //   child: Text('Test'),
                    // ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(8, (index) {
                        List items = _passWordController.text.split('');
                        return Container(
                          height: 50,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(5.r)),
                          width:
                              (MediaQuery.sizeOf(context).width - 40.w - 42.w) /
                                  8,
                          child: Center(
                            child: Text(items.length - 1 >= index ? '*' : ''),
                          ),
                        );
                      }),
                    ),
                    if (1 == 2)
                      PinCodeTextField(
                        length: 8,
                        appContext: context,
                        obscureText: true,
                        animationType: AnimationType.fade,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          activeColor: Colors.white,
                          selectedColor: Colors.white,
                          inactiveColor: Colors.white,
                          selectedFillColor: Colors.white,
                          inactiveFillColor: Colors.white,
                          borderRadius: BorderRadius.circular(5.r),
                          fieldHeight: 50,
                          fieldWidth:
                              (MediaQuery.sizeOf(context).width - 40.w - 26.w) /
                                  8,
                          activeFillColor: Colors.white,
                        ),
                        animationDuration: const Duration(milliseconds: 300),
                        enableActiveFill: true,
                        controller: _passWordController,
                        onCompleted: (v) {
                          print("Completed $v");
                          _handleNext();
                        },
                        onChanged: (value) {
                          print(value);
                          setState(() {
                            // currentText = value;
                          });
                        },
                        beforeTextPaste: (text) {
                          return true;
                        },
                      ),
                    // SizedBox(
                    //   height: 20.h,
                    // ),
                    // AppFilledButton(
                    //   text: 'Login',
                    //   onTap: _handleNext,
                    // ),
                  ],
                ),
              ),
            ),
            Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  children: [
                    const Spacer(),
                    SafeArea(
                        child: NumericKeypad(
                      onNumberpress: (dynamic value) {
                        AppLogger.logMessage(value);
                        if (_passWordController.text.length < 8) {
                          _passWordController = TextEditingController(
                              text: '${_passWordController.text}$value');
                          setState(() {});
                          if (_passWordController.text.length == 8) {
                            _handleNext();
                          }
                        }
                      },
                      onBackPress: () {
                        if (_passWordController.text.isNotEmpty) {
                          _passWordController = TextEditingController(
                              text: _passWordController.text.substring(
                                  0, _passWordController.text.length - 1));
                        }
                        setState(() {});
                      },
                      closeLabel: 'Exit',
                      onClosePress: () {
                        exit(0);
                      },
                    )),
                  ],
                )),
          ],
        ),
      ),
    );
  }

  _handleNext() async {
    FocusScope.of(context).unfocus();

    if (_formKey.currentState!.validate()) {
      AppDialogImpl.showLoadingDialog(context);
      if (widget.userType == UserType.newUser) {
        AppLogger.logError(
            "=========================================== New User");
        String encryptedpassword =
            AppEncryter.encrypt(widget.email, _passWordController.text);
        // perform API CALL and if API is sucess , write to file

        // ToDo Add the Ifo case seperate from Error
        try {
          Map<String, dynamic> data = await HttpClientImpl.handleRequest(
              apiEndpoint: ApiEndpointProvider().auth.validateMobileAccount,
              body: {
                "senderEmail": widget.email,
                "senderPIN": await AppEncryter.hash(_passWordController.text),
                "sender": "mobile",
              },
              responseConverter: (_) => _);
          if (data['status'] == "Info" ||
              data['status'] == "Error" ||
              data['status'] == 'Info-Local') {
            AppLogger.logError(
                "=========================================== New User - Info");
            AppLogger.logError(data["data"][0]);
            Navigator.pop(context);
            if (data['messageLine1'] == "The account is not registered ! ") {
              AppDialogImpl.showRegisterLoginDialog(context, () {
                Navigator.pop(context);
                Navigator.pop(context);
              }, () {
                Navigator.pop(context);
                Route route = MaterialPageRoute(
                    builder: (_) => RegisterScreen(
                          email: widget.email,
                          pin: _passWordController.text,
                        ));
                Navigator.pushAndRemoveUntil(context, route, (route) => false);
              },
                  message1: "This Account is not registered",
                  message2: "Do you want to edit it or Register");
              return;
            }
            AppDialogImpl.showInfoDialog(
              context,
              () {
                AppLogger.logError(
                    "=========================================== New User - In IF ");
                Navigator.pop(context);
                // Account is not registered

                if (data["data"][0] == "1") {
                  AuthDataSourceImpl.deleteFile();
                  Route route = MaterialPageRoute(
                      builder: (_) => RegisterScreen(
                            email: widget.email,
                            pin: _passWordController.text,
                          ));
                  Navigator.pushAndRemoveUntil(
                      context, route, (route) => false);
                  //Account is not activated
                } else if (data["data"][0] == "2") {
                  AuthDataSourceImpl.deleteFile();
                  exit(0);
                  //Login was not performed, Address not completed
                } else if (data["data"][0] == "3") {
                  AuthDataSourceImpl.deleteFile();
                  Route route = MaterialPageRoute(
                      builder: (_) => RegisterAddressScreen(
                            email: widget.email,
                            password: _passWordController.text,
                          ));
                  Navigator.pushAndRemoveUntil(
                      context, route, (route) => false);
                } else {
                  AuthDataSourceImpl.deleteFile();
                  exit(0);
                }
                //
                //exit(0);
              },
              message1: data['messageLine1'],
              message2: data['messageLine2'],
            );
          } else {
            Navigator.pop(context);
            AppLogger.logError(data[0]);

            AppLogger.logError(
                "=========================================== 1   A");
            // User user = User(
            //   key: _data['data'][1],
            //   mobile: _data['data'][0].toString().split(",")[0],
            //   name: _data['data'][0].toString().split(",")[1],
            // );
            // UserStorage.setUser(user);

            await AuthDataSourceImpl.writeToFile(
                widget.email, encryptedpassword);
            // _launchHomeWidget();
            AppDialogImpl.showSuccessDialog(
              context,
              () {
                if (!SharedResourcesManager.sharedResources_
                    .isDeanEnvironment()) {
                  Route route = MaterialPageRoute(
                      builder: (_) => PasswordSignInScreen(
                            email: widget.email,
                            userType: UserType.verifieduser,
                          ));
                  Navigator.pushAndRemoveUntil(
                      context, route, (route) => false);
                } else {
                  Route route = MaterialPageRoute(
                      builder: (_) => ExplainationScreen(
                            email: widget.email,
                          ));
                  Navigator.pushAndRemoveUntil(
                      context, route, (route) => false);
                }
              },
              message1: data['messageLine1'],
              message2: data['messageLine2'],
            );
          }
        } on AppError catch (e) {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          }, message1: e.message1, message2: e.message2);
        } catch (e) {
          Navigator.pop(context);
          print("Error is $e");
          AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
            },
          );
        }
      } else {
        try {
          String fileData = await AuthDataSourceImpl.readFromFile();
          String storedEmail = fileData.split(',')[0];
          String encryptedPaassword = fileData.split(',')[1];
          String email =
              AppEncryter.decrypt(encryptedPaassword, _passWordController.text);
          if (email == storedEmail) {
            // AppDialogImpl.showSuccessDialog(context, () {
            //   _launchHomeWidget();
            // });
            try {
              Map<String, dynamic> data = await HttpClientImpl.handleRequest(
                  apiEndpoint: ApiEndpointProvider().auth.login,
                  body: {
                    "senderEmail": widget.email,
                    "senderPIN":
                        await AppEncryter.hash(_passWordController.text),
                    "sender": "mobile",
                    "firebase_token":
                        (await FirebaseNotifications.getToken()) ?? "-"
                  },
                  responseConverter: (_) => _);

              print(data['authKey']);
              if (data['status'] == "Info" ||
                  data['status'] == "Error" ||
                  data['status'] == 'Info-Local') {
                Navigator.pop(context);
                AppDialogImpl.showInfoDialog(
                  context,
                  () {
                    Navigator.pop(context);
                  },
                  message1: data['messageLine1'],
                  message2: data['messageLine2'],
                );
              } else {
                // String encryptedpassword =
                //   AppEncryter.encrypt(widget.email, _passWordController.text);
                //   await AuthDataSourceImpl.writeToFile(
                //       widget.email, encryptedpassword);

                if (data['requestedService'] == 'login') {
                  //TODO : Change the attributes name of the User object
                  //data[0] = bixID, 10 digit bixID
                  //data[0] = Person, Type of user (Person or Business)
                  //data[1] = authorizationKey
                  //data[2] = firstLogin - "Boolean (true/false)",
                  //data[3] = senderEmail // loged user
                  //
                  //============================================
                  // Manage authorization and identity data
                  List<dynamic> identityData = data['data'];
                  print(identityData[0]);
                  print("BIX ID : ${identityData[0]}");
                  print("Auth Ley : $identityData[1]");
                  print("First Login :$identityData[2]");
                  print("Sender Email : $identityData[3]");
                  //============================================
                  print(data['data'][3]+"Hello 3");
                  User user = User(
                    key: data['data'][1],
                    mobile: data['data'][0].toString().split(",")[0],
                    name: data['data'][0].toString().split(",")[1],
                    email: _loginItem(data['data'][3], 0),
                    cardProcessor: _loginItem(data['data'][3], 1),
                    achProcessor: _loginItem(data['data'][3], 2),
                    rtpProcessor: _loginItem(data['data'][3], 3),
                  );
                  print("=========================================");
                  print(data['data']);
                  print(user.key);
                  print(user.mobile);
                  print(user.name);
                  print("=========================================");
                  UserStorage.setUser(user);
                  String temp = (await AuthDataSourceImpl.readFromFile());
                  print(temp);

                  //-----------------Fetch Credentials START--------------------
                  String result = await FetchCredentials.fetch(
                      context, _passWordController.text);

                  if (result.isNotEmpty) {
                    AppDialogImpl.showFailureDialog(
                      context,
                      () {
                        Navigator.pop(context);
                      },
                      message1: 'Internal Error',
                      message2: 'Problems when downloading BIXID data ',
                    );
                  }
                  //-----------------Fetch Credentials END--------------------

                  // get wallet data here and then launch Home Widget
                  var dataTransactions;
                  try {
                    dataTransactions = await HttpClientImpl.handleRequest(
                      apiEndpoint:
                          ApiEndpointProvider().wallet.bixCoinsListTransactions,
                      body: {
                        "senderEmail": (await AuthDataSourceImpl.readFromFile())
                            .split(',')[0],
                        'sender': 'mobile'
                      },
                      responseConverter: (_) => _,
                    );
                  } catch (e) {
                    AppLogger.logMessage("Error $e");
                  }

                  Navigator.pop(context);

                  _launchHomeWidget(dataTransactions);
                } else {
                  Navigator.pop(context);
                  AppDialogImpl.showSuccessDialog(
                    context,
                    () {
                      exit(0);
                    },
                    message1: data['messageLine1'],
                    message2: data['messageLine2'],
                  );
                }
              }
            } on AppError catch (e) {
              Navigator.pop(context);
              AppDialogImpl.showFailureDialog(context, () {
                if (e.code == 10000) {
                  _passWordController.clear();
                  setState(() {});
                }
                Navigator.pop(context);
              }, message1: e.message1, message2: e.message2);
            } catch (e) {
              Navigator.pop(context);
              AppDialogImpl.showFailureDialog(context, () {
                Navigator.pop(context);
              },
                  message1: 'Error Logging In',
                  message2: 'Please enter correct PIN');
            }
          } else {
            Navigator.pop(context);
            AppDialogImpl.showFailureDialog(context, () {
              Navigator.pop(context);
            });
          }
        } on AppError catch (e) {
          Navigator.pop(context);
          AppDialogImpl.showFailureDialog(context, () {
            if (e.code == 10000) {
              _passWordController.clear();
              setState(() {});
            }
            Navigator.pop(context);
          }, message1: e.message1, message2: e.message2);
        }
      }
    }
  }

  _launchHomeWidget(var dashBoardData) {
    Route route = MaterialPageRoute(
        builder: (_) => HomeWidget(
              dashBoardData: dashBoardData,
            ));
    Navigator.pushAndRemoveUntil(
      context,
      route,
      (route) => false,
    );
  }
}

class NumericKeypad extends StatefulWidget {
  final ValueChanged<dynamic> onNumberpress;
  final Function onBackPress;
  final Function onClosePress;
  final bool isSmall;
  final bool isDecimal;
  final String? closeLabel;
  const NumericKeypad(
      {super.key,
      this.isSmall = false,
      this.isDecimal = false,
      this.closeLabel,
      required this.onNumberpress,
      required this.onBackPress,
      required this.onClosePress});

  @override
  State<NumericKeypad> createState() => _NumericKeypadState();
}

class _NumericKeypadState extends State<NumericKeypad> {
  final List<int> _value = [1, 2, 3, 4, 5, 6, 7, 8, 9, 100, 0, 1000];
  bool isSmall = false, isDecimal = false;
  @override
  void initState() {
    super.initState();
    isSmall = widget.isSmall;
    isDecimal = widget.isDecimal;
  }

  @override
  Widget build(BuildContext context) {
    isDecimal = widget.isDecimal;
    return Column(
      children: [
        if (widget.isDecimal)
          Row(
            children: [
              Spacer(),
              InkWell(
                onTap: () => widget.onClosePress(),
                child: Text(
                  'Done',
                  style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                      color: ColorPalette.primaryColor100,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.bold),
                ),
              ),
              SizedBox(
                width: 20.w,
              )
            ],
          ),
        if (isDecimal)
          SizedBox(
            height: 5.h,
          ),
        SizedBox(
          width: (MediaQuery.sizeOf(context).width - 40.w),
          // color: Colors.pink,
          child: Wrap(
            runSpacing: isSmall ? 7.h : 10.h,
            alignment: WrapAlignment.spaceBetween,
            children: List.generate(12, (index) {
              return _buildKeyPad(index);
            }),
          ),
        )
      ],
    );
  }

  _buildKeyPad(int index) {
    return Container(
      width: (MediaQuery.sizeOf(context).width - 60.w) / 3,
      height: isSmall ? 30.h : 45.h,
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6.r),
          color: ColorPalette.primaryColor100,
          border: Border.all(color: Colors.black)),
      child: index == 9
          ? InkWell(
              onTap: isDecimal
                  ? () {
                      SystemSoundService.playSystemSound();
                      widget.onNumberpress(".");
                    }
                  : () {
                      SystemSoundService.playSystemSound();
                      widget.onClosePress();
                    },
              child: isDecimal
                  ? Center(
                      child: Text(
                        '.',
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: isSmall ? 16.sp : 18.sp,
                            color: Colors.white),
                      ),
                    )
                  : widget.closeLabel != null
                  ? Center(
                      child: Text(
                        widget.closeLabel!,
                        style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                            fontSize: isSmall ? 16.sp : 18.sp,
                            color: Colors.white),
                      ),
                    )
                  : Icon(
                      !isSmall
                          ? Icons.cancel
                          : Icons.keyboard_arrow_down_outlined,
                      size: isSmall ? 20 : 25,
                      color: Colors.white,
                    ),
            )
          : index == 11
              ? InkWell(
                  onTap: () {
                    SystemSoundService.playSystemSound();
                    widget.onBackPress();
                  },
                  child: Icon(
                    Icons.backspace,
                    size: isSmall ? 20 : 25,
                    color: Colors.white,
                  ),
                )
              : InkWell(
                  onTap: () {
                    SystemSoundService.playSystemSound();
                    widget.onNumberpress(_value[index]);
                  },
                  child: Center(
                    child: Text(
                      '${_value[index]}',
                      style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                          fontSize: isSmall ? 16.sp : 18.sp,
                          color: Colors.white),
                    ),
                  ),
                ),
    );
  }
}

class NumKeypadHelper {
  static String parseDecimal(dynamic value, enteredDigit) {
    if (enteredDigit == '.') {
      if (value.toString().contains('.')) {
        return value;
      } else {
        return '$value.';
      }
    }
    if (value.toString().contains('.')) {
      var afterDigits = value.toString().split('.')[1];
      if (afterDigits.length <= 1) {
        return '$value$enteredDigit';
      } else {
        return value;
      }
    }
    return '$value$enteredDigit';
  }
}
