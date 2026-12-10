import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'passsword_signin_screen.dart';

class EmailSignInScreen extends StatefulWidget {
  const EmailSignInScreen({super.key});

  @override
  State<EmailSignInScreen> createState() => _EmailSignInScreenState();
}

class _EmailSignInScreenState extends State<EmailSignInScreen> {
  final TextEditingController _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  
  @override
  void initState() {
    super.initState();
   
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      //backgroundColor: ColorPalette.secondaryColor100,
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Container(
          
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(
                  SharedResourcesManager.sharedResources_.background()),
              fit: BoxFit.cover,
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 220.h,
                      ),
                      Text(
                        'Enter Email (BIX Account):',
                        style: Theme.of(context).textTheme.displaySmall!.copyWith(
                          color: Colors.white,
                          fontSize: 18.sp
                        ),
                      ),
                      SizedBox(
                        height: 5.h,
                      ),
                      AppTextField(
                        hint: 'Email',
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        validator: (_) => Validators.emailValidator(_!),
                      ),
                      SizedBox(
                        height: 20.h,
                      ),
                      AppFilledButton(
                        text: 'Next',
                        onTap: _handleNext,
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  _handleNext() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      Route route = MaterialPageRoute(
          builder: (_) => PasswordSignInScreen(
                email: _emailController.text,
                userType: UserType.newUser,
              ));
      Navigator.push(context, route);
    }
  }
}
