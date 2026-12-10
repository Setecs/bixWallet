// ignore_for_file: use_build_context_synchronously
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/credentials/address_model.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/file_extension.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/ocr_scanner.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';

void startClient(String email, File file, BuildContext context) async {
  const String host =
      '40.142.54.110'; // IP address of the server you want to connect to
  const int port = 23650; // Port where the server is listening

  try {
    // Create a socket and connect to the server
    Socket socket = await Socket.connect(host, port);
    print('Connected to the server at $host:$port ${await file.length()}');

    // Send data to the server
    socket.write(
        "uploadphoto,$email,${await file.length()},${await file.toBase64()}<end>");

    // Listen for responses from the server
    socket.listen(
      (data) {
        Navigator.pop(context);
        AppDialogImpl.showSuccessDialog(context, () {
          Navigator.pop(context);
          // setState(() {});
        },
            message1: "Photo successfully captured",
            message2: "and stored with your Identity");
      },
      onDone: () {
        socket.close(); // Close the socket when done
      },
      onError: (error) {
        Navigator.pop(context);
        Navigator.pop(context);
        AppDialogImpl.showSuccessDialog(context, () {
          Navigator.pop(context);
          // setState(() {});
        },
            message1: "Error while storing",
            message2: "photo with your Identity");
        socket.close(); // Close the socket on error
      },
    );
  } catch (e) {
    print('Failed to connect: $e');
  }
}

class PhotoScreen extends StatefulWidget {
  final Function onTap;
  const PhotoScreen({super.key, required this.onTap});

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  final _formKey = GlobalKey<FormState>();
  File? file;
  User? user;
  //  = UserStorage.getUser();
  @override
  void initState() {
    super.initState();
    _setAddress();
  }

  TextEditingController _address1NameController = TextEditingController();
  TextEditingController _address2NameController = TextEditingController();
  TextEditingController _cityNameController = TextEditingController();
  TextEditingController _stateController = TextEditingController();
  TextEditingController _zipController = TextEditingController();
  Address? address;
  _setAddress() async {
    user = await DataExtractor.extractData();

    Address? address = await DataExtractor.extractAddress();
    this.address = address;
    _address1NameController = TextEditingController(text: address?.address1);
    _address2NameController = TextEditingController(text: address?.address2);
    _cityNameController = TextEditingController(text: address?.city);
    _stateController = TextEditingController(text: address?.state);
    _zipController = TextEditingController(text: address?.zipCode);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        child: Container(
          width: MediaQuery.sizeOf(context).width - 40.w,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 30.h,
                ),
                Text(
                  "User ID",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 5.h,
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        InkWell(
                          onTap: () => _pickImage(),
                          child: CircleAvatar(
                            backgroundColor: ColorPalette.primaryColor100,
                            radius: 25.h,
                            child: file != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(25.h),
                                    child: Image.file(
                                      file!,
                                      fit: BoxFit.cover,
                                      height: 25 * 2.h,
                                      width: 25 * 2.h,
                                    ))
                                : const Icon(
                                    Icons.person,
                                    color: Colors.white,
                                  ),
                          ),
                        ),
                        SizedBox(
                          height: 5.h,
                        ),
                        if (file == null)
                          InkWell(
                            onTap: () => _pickImage(),
                            child: Text(
                              "Capture\nPhoto",
                              textAlign: TextAlign.center,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(
                                      color: Colors.black,
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.bold),
                            ),
                          )
                        // _buildButtton('Capture Photo', () async {
                        //   _pickImage();
                        // }, (MediaQuery.sizeOf(context).width - 60.w) / 3, false)
                      ],
                    ),
                    SizedBox(
                      width: 15.w,
                    ),
                    
                    if (user != null)
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "${user!.name}",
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
                                text: "${user!.email}",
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
                                text: "${user!.mobile}",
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
                                text: "${user!.id}",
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
                      ),
                  ],
                ),
                SizedBox(
                  height: 10.h,
                ),
                Text(
                  "Address:",
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                SizedBox(
                  height: 20.h,
                ),
                AppTextField(
                  hint: "Address 1",
                  isSmall: true,
                  validator: (_) => Validators.emptyValidator(_!),
                  controller: _address1NameController,
                ),
                SizedBox(
                  height: 5.h,
                ),
                AppTextField(
                  hint: "Address 2",
                  isSmall: true,
                  controller: _address2NameController,
                ),
                SizedBox(
                  height: 5.h,
                ),
                AppTextField(
                  hint: "City",
                  isSmall: true,
                  validator: (_) => Validators.emptyValidator(_!),
                  controller: _cityNameController,
                ),
                SizedBox(
                  height: 5.h,
                ),
                AppTextField(
                  hint: "State",
                  isSmall: true,
                  validator: (_) => Validators.emptyValidator(_!),
                  controller: _stateController,
                ),
                SizedBox(
                  height: 5.h,
                ),
                AppTextField(
                  hint: "Zipcode",
                  isSmall: true,
                  validator: (_) => Validators.emptyValidator(_!),
                  controller: _zipController,
                ),
                SizedBox(
                  height: 15.h,
                ),
                _addActions(),
                SizedBox(
                  height: 30.h,
                )
              ],
            ),
          ),
        ));
  }

  _addActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildButtton1(
          'Update',
          () => _handleNext(),
        ),
        _buildButtton1(
          'Cancel',
          () => widget.onTap(),
        )
      ],
    );
  }

  _handleNext() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      // compare the values

      if (_address1NameController.text == address?.address1 &&
          _address2NameController.text == address?.address2 &&
          _cityNameController.text == address?.city &&
          _stateController.text == address?.state &&
          _zipController.text == address?.zipCode) {
        print("Values are same");
        widget.onTap();
        return;
      }
      AppDialogImpl.showLoadingDialog(context);

      try {
        String fileData = await AuthDataSourceImpl.readFromFile();
        String storedEmail = fileData.split(',')[0];
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().auth.updateAddress,
            body: {
              "sender": "mobile",
              "senderEmail": storedEmail,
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
        //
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
          }
          else{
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
          await DataExtractor.updateAddress(Address(
              address!.addressTag,
              _address1NameController.text,
              _address2NameController.text,
              _cityNameController.text,
              _stateController.text,
              _zipController.text,
              address!.country));
          AppDialogImpl.showSuccessDialog(
            context,
            () {
              Navigator.pop(context);
              // Route route =
              //     MaterialPageRoute(builder: (_) =>  PasswordSignInScreen(
              //       email: widget.email,
              //       userType: UserType.verifieduser,
              //     ));
              // Navigator.pushAndRemoveUntil(context, route, (_) => false);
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

  _pickImage() async {
    // Socket.connect();

    file = await AppImagePicker.pickSelfie();

    if (file != null) {
      User user = UserStorage.getUser();
      user = user.copyWith(image: await file!.toBase64());
      UserStorage.setUser(user);
      setState(() {});
      AppDialogImpl.showLoadingDialog(context);
      startClient(user.email.toString(), file!, context);

      return;

      try {
        Map<String, dynamic> data = await HttpClientImpl.handleRequest(
            apiEndpoint: ApiEndpointProvider().auth.uploadPhoto,
            body: {
              "sender": user.email.toString(),
              "photo": await file!.toBase64()
            },
            responseConverter: (_) => _);
        Navigator.pop(context);
        if (data['status'] == "Info" ||
            data['status'] == "Error" ||
            data['status'] == 'Info-Local') {
          AppDialogImpl.showInfoDialog(
            context,
            () {
              Navigator.pop(context);
            },
            message1: data['messageLine1'],
            message2: data['messageLine2'],
          );
        } else {
          AppDialogImpl.showSuccessDialog(context, () {
            Navigator.pop(context);
            setState(() {});
          },
              message1: "Photo successfully captured",
              message2: "and stored with your Identity");
        }
      } on AppError catch (e) {
        Navigator.pop(context);
        AppDialogImpl.showFailureDialog(context, () {
          Navigator.pop(context);
        }, message1: e.message1, message2: e.message2);
      }
    }
  }
}
