// ignore_for_file: use_build_context_synchronously

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';

class RegisterAddressScreen extends StatefulWidget {
  final String email, password;
  const RegisterAddressScreen(
      {super.key, required this.email, required this.password});

  @override
  State<RegisterAddressScreen> createState() => _RegisterAddressScreenState();
}

class _RegisterAddressScreenState extends State<RegisterAddressScreen> {
  final TextEditingController _address1NameController = TextEditingController();
  final TextEditingController _address2NameController = TextEditingController();
  final TextEditingController _cityNameController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  TextEditingController _zipController = TextEditingController();
  bool showCustomKeyboard = false;
  final _formKey = GlobalKey<FormState>();
  final FocusNode _address1Focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _address1Focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _address1Focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // resizeToAvoidBottomInset: false,
      //backgroundColor: ColorPalette.secondaryColor100,

      body: Stack(
        children: [
          SafeArea(
            child: GestureDetector(
              onTap: () => FocusScope.of(context).unfocus(),
              child: Container(
                // decoration: BoxDecoration(
                //   image: DecorationImage(
                //     image: AssetImage(
                //         SharedResourcesManager.sharedResources_.background()),
                //     fit: BoxFit.cover,
                //   ),
                // ),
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
                                'Register Bankcard Address',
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
                                hint: 'Address 1',
                                controller: _address1NameController,
                                focusNode: _address1Focus,
                                keyboardType: TextInputType.text,
                                isSmall: true,
                                onTap: () => _clearTheValues(),
                                validator: (_) => Validators.emptyValidator(_!),
                              ),
                              SizedBox(
                                height: 10.h,
                              ),
                              AppTextField(
                                hint: 'Address 2',
                                controller: _address2NameController,
                                isSmall: true,
                                onTap: () => _clearTheValues(),
                                //validator: (_) => Validators.emptyValidator(_!),
                              ),
                              SizedBox(
                                height: 10.h,
                              ),
                              AppTextField(
                                hint: 'City',
                                controller: _cityNameController,
                                onTap: () => _clearTheValues(),
                                isSmall: true,
                                validator: (_) => Validators.emptyValidator(_!),
                              ),
                              SizedBox(
                                height: 10.h,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: AppTextField(
                                      hint: 'State',
                                      isSmall: true,
                                      controller: _stateController,
                                      validator: (_) =>
                                          Validators.emptyValidator(_!),
                                      onTap: () => _clearTheValues(),
                                    ),
                                  ),
                                  SizedBox(
                                    width: 10.w,
                                  ),
                                  Expanded(
                                    child: AppTextField(
                                      readOnly: true,
                                      hint: 'ZIP Code',
                                      controller: _zipController,
                                      isSmall: true,
                                      validator: (_) =>
                                          Validators.emptyValidator(
                                        _!,
                                      ),
                                      onTap: () {
                                        setState(() {
                                          showCustomKeyboard =
                                              !showCustomKeyboard;
                                        });
                                      },
                                    ),
                                  ),
                                ],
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
          ),
          if (showCustomKeyboard)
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
                        onNumberpress: (dynamic value) {
                          _zipController.text = '${_zipController.text}$value';
                          // = TextEditingController(
                          //     text: '${_zipController.text}$value');
                          setState(() {});
                        },
                        onBackPress: () {
                          if (_zipController.text.isNotEmpty) {
                            _zipController.text = _zipController.text
                                .substring(0, _zipController.text.length - 1);
                            // TextEditingController(
                            //     text: _zipController.text.substring(
                            //         0, _zipController.text.length - 1));
                          }
                          setState(() {});
                        },
                        onClosePress: () {
                          setState(() {
                            showCustomKeyboard = false;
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

  _handleNext() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      AppDialogImpl.showLoadingDialog(context);

      try {
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().auth.updateAddress,
            body: {
              "sender": "mobile",
              "senderEmail": widget.email,
              "address1": _address1NameController.text,
              "address2": (_address2NameController.text.isEmpty)
                  ? '-'
                  : _address2NameController.text,
              "city": _cityNameController.text,
              "state": _stateController.text,
              "zipCode": _zipController.text,
              "country": 'US',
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
                exit(0);
              },
              message1: data['messageLine1'],
              message2: data['messageLine2'],
            );
          } else {
            AppDialogImpl.showFailureDialog(
            context,
            () {
              Navigator.pop(context);
              AuthDataSourceImpl.deleteFile();
              exit(0);
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
          }
        } else {
          Navigator.pop(context);
          String encryptedpassword =
              AppEncryter.encrypt(widget.email, widget.password);
          await AuthDataSourceImpl.writeToFile(widget.email, encryptedpassword);
          AppDialogImpl.showSuccessDialog(
            context,
            () {
              Route route = MaterialPageRoute(
                  builder: (_) => PasswordSignInScreen(
                        email: widget.email,
                        userType: UserType.verifieduser,
                      ));
              Navigator.pushAndRemoveUntil(context, route, (_) => false);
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

  _clearTheValues() {
    showCustomKeyboard = false;
    setState(() {});
  }
}
