// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/data_source/contacts_storage.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/logger/app_logger.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';

class MemberShipScreen extends StatefulWidget {
  final bool isReadOnly;
  final ValueChanged? onTap;

  /// [isReadOnly] will be true for pick the contact
  const MemberShipScreen({
    super.key,
    this.isReadOnly = false,
    this.onTap,
  });

  @override
  State<MemberShipScreen> createState() => _MemberShipScreenState();
}

class _MemberShipScreenState extends State<MemberShipScreen> {
  TextEditingController _emailController = TextEditingController();
  TextEditingController _mobileController = TextEditingController();

  int selectedItem = -1;

  final _formKey = GlobalKey<FormState>();
  Map? _selectedpartner;
  List contacts = [];
  _getContacts() {
    contacts = ContactStorage.getContacts();
  }

  @override
  void initState() {
    super.initState();
    _getContacts();
  }

  bool showCustomKeyboard = false;
  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            if (showCustomKeyboard) {
              setState(() {
                showCustomKeyboard = !showCustomKeyboard;
              });
            }
          },
          child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 20.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 30.h,
                  ),
                  Text(
                    "Contacts",
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium!
                        .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(
                    height: 20.h,
                  ),
                  widget.isReadOnly
                      ? _buildButtton(
                          'Return to Payment Form',
                          () => Navigator.pop(context),
                          (MediaQuery.sizeOf(context).width - 60.w) / 1.4,
                          true)
                      : _buildThreeButton(),
                  if (contacts.isEmpty)
                    SizedBox(
                      height: 20.h,
                    ),
                  if (contacts.isEmpty)
                    Align(
                        alignment: Alignment.center,
                        child: Text(
                          'No Contacts registered in the Wallet',
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(fontWeight: FontWeight.bold),
                        )),
                  SizedBox(
                    height: 20.h,
                  ),
                  _getWidget(),
                ],
              )),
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
                      isSmall: true,
                      onNumberpress: (dynamic value) {
                        AppLogger.logMessage(value);

                        _mobileController = TextEditingController(
                            text: '${_mobileController.text}$value');
                        setState(() {});
                      },
                      onBackPress: () {
                        if (_mobileController.text.isNotEmpty) {
                          _mobileController = TextEditingController(
                              text: _mobileController.text.substring(
                                  0, _mobileController.text.length - 1));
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
    );
  }

  _getWidget() {
    if (selectedItem == -1) {
      return Column(
        children: [
          for (int i = 0; i < contacts.length; i++)
            _buildMembershipCard(contacts[i], i),
        ],
      );
    }
    if (selectedItem == 0) {
      return _buildAddMemberCard();
    }
    if (selectedItem == 1) {
      // if (_selectedpartner != null) {
      //   return _buildAddMemberCard();
      // }
      return Column(
        children: [
          for (int i = 0; i < contacts.length; i++)
            _buildMembershipCard(contacts[i], i),
        ],
      );
    }
    if (selectedItem == 2) {
      return Column(
        children: [
          for (int i = 0; i < contacts.length; i++)
            _buildMembershipCard(contacts[i], i),
        ],
      );
    }
    return SizedBox();
  }

  _buildAddMemberCard() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(
          _selectedpartner == null ? "Fetch Contact" : "Refresh Contact",
          style: Theme.of(context)
              .textTheme
              .bodyMedium!
              .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        SizedBox(
          height: 10.h,
        ),
        AppTextField(
          hint: 'Enter Partner\'s Email',
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          validator: (_) => Validators.optionalEmailValidator(_!),
          onTap: () {
            setState(() {
              showCustomKeyboard = false;
            });
          },
        ),
        SizedBox(
          height: 30.h,
          child: Center(
            child: Text(
              "or",
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium!
                  .copyWith(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        AppTextField(
          readOnly: true,
          hint: 'Enter Partner\'s Mobile Phone',
          controller: _mobileController,
          keyboardType: TextInputType.number,
          // keyboardType: TextInputType.numberWithOptions(signed: true, ),
          // textInputAction: TextInputAction.done,

          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(10)
          ],

          validator: (_) => Validators.mobileValidator(_!),
          onTap: () {
            setState(() {
              showCustomKeyboard = !showCustomKeyboard;
            });
          },
        ),
        SizedBox(
          height: 20.h,
        ),
        _addActions()
      ]),
    );
  }

  _buildMembershipCard(Map<String, dynamic> user, int index) {
    return GestureDetector(
      onTap: widget.isReadOnly
          ? () {
              widget.onTap!(user['partnerEmail']);
              Navigator.pop(context);
            }
          : selectedItem == 0
              ? null
              : () {
                  if (selectedItem == 1) {
                    // Edit
                    _selectedpartner = user;
                    _emailController =
                        TextEditingController(text: user["partnerEmail"]);
                    _mobileController = TextEditingController(
                        text: user["partnerMobileNumber"]);
                    _handleNext();
                    // setState(() {});
                  }
                  if (selectedItem == 2) {
                    // Delete
                    ContactStorage.deleteContact(index);
                    _getContacts();
                    setState(() {});
                  }
                },
      child: Container(
        width: MediaQuery.sizeOf(context).width - 40.w,
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 0.w),
        margin: EdgeInsets.only(bottom: 10.h),
        decoration: BoxDecoration(
            // color: ColorPalette.primaryColor100,
            borderRadius: BorderRadius.circular(5.r)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 25.h,
              backgroundColor: ColorPalette.secondaryColor100,
              child: user["photo"] != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(25.h),
                      child: Image.memory(
                        base64Decode(user["photo"]),
                        fit: BoxFit.cover,
                        height: 25 * 2.h,
                        width: 25 * 2.h,
                      ),
                    )
                  : const Icon(
                      Icons.person,
                      color: Colors.white,
                    ),
            ),
            SizedBox(
              width: 15.w,
            ),
            1 == 1
                ? Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${user["partnerName"]}",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold),
                        ),
                        RichText(
                            text: TextSpan(children: [
                          TextSpan(
                            text: "E: ",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: "${user["partnerEmail"]}",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Colors.black,
                                  // fontWeight: FontWeight.bold
                                ),
                          )
                        ])),
                        RichText(
                            text: TextSpan(children: [
                          TextSpan(
                            text: "M: ",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: "${user["partnerMobileNumber"]}",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Colors.black,
                                  // fontWeight: FontWeight.bold
                                ),
                          )
                        ])),
                        RichText(
                            text: TextSpan(children: [
                          TextSpan(
                            text: "BIX ID: ",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                    color: Colors.black,
                                    fontWeight: FontWeight.bold),
                          ),
                          TextSpan(
                            text: "${user["partnerBIXID"]}",
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(
                                  color: Colors.black,
                                  // fontWeight: FontWeight.bold
                                ),
                          )
                        ])),
                      ],
                    ),
                  )
                : Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "${user["partnerEmail"]}",
                          style:
                              Theme.of(context).textTheme.bodyMedium!.copyWith(
                                    color: Colors.white,
                                  ),
                        ),
                        Text(
                          "${user["partnerMo"]}",
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium!
                              .copyWith(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  _addActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildButtton1(
          _selectedpartner == null ? 'Fetch Contact' : 'Refresh Contact',
          () => _handleNext(),
        ),
        _buildButtton1(
          'Cancel',
          () => setState(() {
            showCustomKeyboard = false;
            _selectedpartner = null;
            _emailController.clear();
            _mobileController.clear();
            selectedItem = -1;
          }),
        )
      ],
    );
  }

  _handleNext() async {
    FocusScope.of(context).unfocus();

    if (_selectedpartner != null || _formKey.currentState!.validate()) {
      if (_emailController.text.isEmpty && _mobileController.text.isEmpty) {
        AppDialogImpl.showFailureDialog(context, () {
          Navigator.pop(context);
        },
            message1: "Information required",
            message2: "atleast email or mobile number is required");
        return;
      }
      if (_emailController.text.isNotEmpty) {
        String fileData = await AuthDataSourceImpl.readFromFile();
        String storedEmail = fileData.split(',')[0];

        if (_emailController.text == storedEmail) {
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          },
              message1: "Incorrect email",
              message2: "partner's email should be different from your email");
          return;
        }
      }

      // val;idate API

      if (_selectedpartner == null) {
        if (ContactStorage.validateEntry(
            _emailController.text, _mobileController.text)) {
          AppDialogImpl.showFailureDialog(context, () {
            Navigator.pop(context);
          },
              message1: "Incorrect entry",
              message2: "Partner already exist with given email or mobile");
          return;
        }
      }

      setState(() {
        showCustomKeyboard = false;
      });
      AppDialogImpl.showLoadingDialog(context);

      try {
        String fileData = await AuthDataSourceImpl.readFromFile();
        String storedEmail = fileData.split(',')[0];
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().auth.fetchPartner,
            body: {
              "sender": "mobile",
              "senderEmail": storedEmail,
              "partnerEmail":
                  _emailController.text.isEmpty ? "-" : _emailController.text,
              "partnerPhone":
                  _mobileController.text.isEmpty ? "-" : _mobileController.text,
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
          Navigator.pop(context);
          // add the value in directory
          AppDialogImpl.showSuccessDialog(
            context,
            () {
              Navigator.pop(context);
              if (_selectedpartner == null) {
                ContactStorage.createContact({
                  "partnerEmail": data["data"][0],
                  "partnerName": "",
                  "partnerMobileNumber": data["data"][1],
                  "partnerBIXID": data["data"][2],
                  "photo": data["data"][3],
                });
              } else {
                ContactStorage.updateContact({
                  "partnerEmail": data["data"][0],
                  "partnerName": "",
                  "partnerMobileNumber": data["data"][1],
                  "partnerBIXID": data["data"][2],
                  "photo": data["data"][3],
                }, _selectedpartner!);
              }
              _clearAll();
              _getContacts();

              setState(() {});
            },
            message1: data['messageLine1'] ?? "Partner fetched",
            message2: data['messageLine2'] ?? "and added in your contact list",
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
    } else {
      AppLogger.logMessage("value");
    }
  }

  _buildButtton1(String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 80) / 2,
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

  _buildThreeButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildButtton(
            'Add',
            () => setState(() {
                  _selectedpartner = null;
                  _emailController.clear();
                  _mobileController.clear();
                  selectedItem = 0;
                }),
            (MediaQuery.sizeOf(context).width - 60.w) / 3,
            selectedItem == 0),
        _buildButtton(
            'Refresh',
            () => setState(() {
                  _selectedpartner = null;
                  selectedItem = 1;
                }),
            (MediaQuery.sizeOf(context).width - 60.w) / 3,
            selectedItem == 1),
        _buildButtton(
            'Delete',
            () => setState(() {
                  _selectedpartner = null;
                  selectedItem = 2;
                }),
            (MediaQuery.sizeOf(context).width - 60.w) / 3,
            selectedItem == 2)
      ],
    );
  }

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

  _clearAll() {
    _selectedpartner = null;
    _emailController.clear();
    _mobileController.clear();
    selectedItem = -1;
  }
}
