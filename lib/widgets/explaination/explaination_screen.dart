import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/utils/image_storage.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_filled_button.dart';

class ExplainationScreen extends StatefulWidget {
  final String email;
  const ExplainationScreen({super.key, required this.email});

  @override
  State<ExplainationScreen> createState() => _ExplainationScreenState();
}

class _ExplainationScreenState extends State<ExplainationScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorPalette.secondaryColor100,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: MediaQuery.sizeOf(context).width,
                height: MediaQuery.sizeOf(context).height * 0.25,
                // color: ColorPalette.primaryColor100,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      ImageStorage.sky,
                      height: MediaQuery.sizeOf(context).height * 0.18,
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome to your wallet',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    SizedBox(
                      height: 10.h,
                    ),
                    Text(
                      "By activating this wallet you are allowing it to fetch and securely store:",
                      style: Theme.of(context)
                          .textTheme
                          .bodyMedium!
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    _buildBulletPointTitle('Account balance'),
                    _buildBulletPointTitle('Transactions'),
                    _buildBulletPointTitle('Account details'),
                  ],
                ),
              ),
              SizedBox(
                height: 20.h,
              ),
              Align(
                alignment: Alignment.center,
                child: AppFilledButton(
                  text: 'Log In',
                  onTap: _handleLoginScreen,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  _buildBulletPointTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5.h),
      child: Row(
        children: [
          Container(
            height: 6.h,
            width: 6.h,
            decoration:
                const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          ),
          SizedBox(
            width: 5.w,
          ),
          Text(title)
        ],
      ),
    );
  }

  _handleLoginScreen() {
    Route route = MaterialPageRoute(
        builder: (_) => PasswordSignInScreen(
              userType: UserType.verifieduser,
              email: widget.email,
            ));
    Navigator.pushAndRemoveUntil(context, route, (route) => false);
  }
}
