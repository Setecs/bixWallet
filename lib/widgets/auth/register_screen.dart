// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/auth/register_address_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';

import 'passsword_signin_screen.dart';

class RegisterScreen extends StatefulWidget {
  final String email;
  final String pin;
  const RegisterScreen({super.key, required this.email, required this.pin});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool showCustomKeyboardMobile = false, showCustomKeyboardConfirmPin = true;
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lasttName = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  TextEditingController _passWorConfirmdController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();
  TextEditingController _mobileController = TextEditingController();
  final FocusNode _focusNodeConfirmPin = FocusNode();
  final FocusNode _focusNodeMobile = FocusNode();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _emailController.text = widget.email;
    _passWordController.text = widget.pin;
    _focusNodeConfirmPin.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: GestureDetector(
              onTap: () {
                FocusScope.of(context).unfocus();
                showCustomKeyboardConfirmPin = false;
                showCustomKeyboardMobile = false;
                setState(() {});
              },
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
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SizedBox(
                              height: 30.h,
                            ),
                            Text(
                              'BIX Wallet : Register User',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.bold),
                            ),
                            SizedBox(
                              height: 15.h,
                            ),
                            AppTextField(
                              isSmall: true,
                              hint: 'Email',
                              controller: _emailController,
                              onTap: () => _clearTheValues(),
                              keyboardType: TextInputType.emailAddress,
                              validator: (_) => Validators.emailValidator(_!),
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    isSmall: true,
                                    hint: 'PIN (8 digits)',
                                    controller: _passWordController,
                                    onTap: () => _clearTheValues(),
                                    isObscure: true,
                                    keyboardType: TextInputType.number,
                                    // backgroundColor:Color.fromARGB(149, 8, 243, 67),
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(8)
                                    ],

                                    validator: (_) =>
                                        Validators.passwordValidator(_!),
                                    // onTap: () {}, //handleFocuse(),
                                  ),
                                ),
                                SizedBox(
                                  width: 10.w,
                                ),
                                Expanded(
                                  child: AppTextField(
                                    isSmall: true,
                                    readOnly: true,
                                    hint: 'Confirm PIN',
                                    focusNode: _focusNodeConfirmPin,
                                    controller: _passWorConfirmdController,
                                    isObscure: true,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(8)
                                    ],

                                    validator: (_) =>
                                        Validators.passwordConfirmValidator(
                                            _!, _passWordController.text),
                                    onTap: () {
                                      setState(() {
                                        showCustomKeyboardMobile = false;
                                        showCustomKeyboardConfirmPin =
                                            !showCustomKeyboardConfirmPin;
                                        if (showCustomKeyboardConfirmPin) {
                                          _focusNodeConfirmPin.requestFocus();
                                        }
                                      });
                                    }, //handleFocuse(),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            Row(
                              children: [
                                Expanded(
                                  child: AppTextField(
                                    isSmall: true,
                                    hint: 'First Name',
                                    onTap: () => _clearTheValues(),
                                    controller: _firstName,
                                    validator: (_) =>
                                        Validators.emptyValidator(_!),
                                  ),
                                ),
                                SizedBox(
                                  width: 10.w,
                                ),
                                Expanded(
                                  child: AppTextField(
                                    isSmall: true,
                                    hint: 'Last Name',
                                    onTap: () => _clearTheValues(),
                                    controller: _lasttName,
                                    validator: (_) =>
                                        Validators.emptyValidator(_!),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(
                              height: 10.h,
                            ),
                            AppTextField(
                              isSmall: true,
                              readOnly: true,
                              hint: 'Mobile Number',

                              controller: _mobileController,
                              keyboardType: TextInputType.number,
                              focusNode: _focusNodeMobile,
                              // backgroundColor:Color.fromARGB(149, 8, 243, 67),
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(15)
                              ],

                              validator: (_) => Validators.emptyValidator(_!),
                              onTap: () {
                                setState(() {
                                  showCustomKeyboardConfirmPin = false;
                                  showCustomKeyboardMobile =
                                      !showCustomKeyboardMobile;
                                });
                              }, //handleFocuse(),
                            ),
                            SizedBox(
                              height: 20.h,
                            ),
                            AppFilledButton(
                              text: 'Register',
                              onTap: _handleNext,
                            ),
                            SizedBox(
                              height: 30.h,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showCustomKeyboardMobile || showCustomKeyboardConfirmPin)
            Align(
                alignment: Alignment.bottomCenter,
                child: Column(
                  children: [
                    const Spacer(),
                    SafeArea(
                        child: Container(
                      color: Colors.grey.shade300,
                      padding: EdgeInsets.symmetric(vertical: 10.h),
                      width: MediaQuery.sizeOf(context).width,
                      child: NumericKeypad(
                        isSmall: false,
                        // showCustomKeyboardMobile==true?true:
                        onNumberpress: (dynamic value) {
                          if (showCustomKeyboardConfirmPin) {
                            // _passWorConfirmdController = TextEditingController(
                            //     text:
                            //         '${_passWorConfirmdController.text}$value');
                            _passWorConfirmdController.text =
                                '${_passWorConfirmdController.text}$value';
                          } else {
                            _mobileController.text =
                                '${_mobileController.text}$value';
                          }

                          setState(() {});
                        },
                        onBackPress: () {
                          if (showCustomKeyboardConfirmPin) {
                            if (_passWorConfirmdController.text.isNotEmpty) {
                              _passWorConfirmdController.text =
                                  _passWorConfirmdController.text.substring(
                                      0,
                                      _passWorConfirmdController.text.length -
                                          1);
                              // TextEditingController(
                              //     text: );
                            }
                          } else {
                            if (_mobileController.text.isNotEmpty) {
                              _mobileController.text = _mobileController.text
                                  .substring(
                                      0, _mobileController.text.length - 1);
                              // _mobileController = TextEditingController(
                              //     text: _mobileController.text.substring(
                              //         0, _mobileController.text.length - 1));
                            }
                          }

                          setState(() {});
                        },
                        onClosePress: () {
                          setState(() {
                            showCustomKeyboardMobile = false;
                            showCustomKeyboardConfirmPin = false;
                          });
                        },
                      ),
                    )),
                  ],
                )),
        ],
      ),
    );
  }

  _clearTheValues() {
    showCustomKeyboardConfirmPin = false;
    showCustomKeyboardMobile = false;
    setState(() {});
  }

  _handleNext() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      AppDialogImpl.showLoadingDialog(context);

      try {
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().auth.registerUser,
            body: {
              "senderName": "${_firstName.text} ${_lasttName.text}",
              "senderEmail": _emailController.text,
              "senderPIN": await AppEncryter.hash(_passWordController.text),
              "sender": "mobile",
              "senderMobileNo": _mobileController.text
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
              AuthDataSourceImpl.deleteFile();
              // exit(0);
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
          }
          else{
            AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
              AuthDataSourceImpl.deleteFile();
              // exit(0);
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
          }
          
        } else {
          Navigator.pop(context);
          User user = User(
            key: data['data'][1],
          );
          UserStorage.setUser(user);

          AppDialogImpl.showSuccessDialog(
            context,
            () {
              Route route = MaterialPageRoute(
                  builder: (_) => RegisterAddressScreen(
                        email: _emailController.text,
                        password: _passWordController.text,
                      ));
              Navigator.push(context, route);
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
    }
  }
}
