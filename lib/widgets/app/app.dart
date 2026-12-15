import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/utils/firebase_notifications.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/auth/email_signin_screen.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/home/photo_screen.dart';
import 'package:wallet/widgets/splash/splash_screen.dart';

Timer? _rootTimer;

class Application extends StatefulWidget {
  const Application({super.key});

  @override
  State<Application> createState() => _ApplicationState();
}

DateTime? _startingTime;
void initializeTimer() {
  if (_rootTimer != null) _rootTimer?.cancel();
  _startingTime = DateTime.now();
  var time = Duration(
      minutes:
          SharedResourcesManager.sharedResources_.isDeanEnvironment() ? 1 : 3);

  _rootTimer = Timer(time, () {
    if (!UserStorage.hasUser()) {
      return;
    }
    logOutUser();
  });
}

void logOutUser() async {
  try {
    HttpClientImpl.handleRequest(
      apiEndpoint: ApiEndpointProvider().auth.logout,
      body: {
        "senderEmail": (await AuthDataSourceImpl.readFromFile()).split(',')[0],
        "sender": 'mobile'
      },
    );

    // await AuthDataSourceImpl.deleteFile();

    // initializeTimer();
  } catch (e, s) {
    print('$e,$s');
  }
  UserStorage.clearUser();
  String fileData = await AuthDataSourceImpl.readFromFile();
  String storedEmail = fileData.split(',')[0];
  Route route = MaterialPageRoute(
      builder: (_) => PasswordSignInScreen(
          email: storedEmail, userType: UserType.verifieduser));
  _navigationKey.currentState!.pushAndRemoveUntil(route, (route) => false);
  _rootTimer?.cancel();
}

final _navigationKey = GlobalKey<NavigatorState>();

class _ApplicationState extends State<Application> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    NotificationInbox.navigatorKey = _navigationKey;
    SharedResourcesManager sharedResourcesManager = SharedResourcesManager();
    sharedResourcesManager.fillNew();
    // initializeTimer();
  }

// You'll probably want to wrap this function in a debounce
  void _handleUserInteraction([_]) {
    if (_rootTimer != null && !_rootTimer!.isActive) {
      // This means the user has been logged out
      return;
    }
    _rootTimer?.cancel();

    initializeTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {}

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      useInheritedMediaQuery: true,
      builder: (context, child) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _handleUserInteraction,
          onPointerMove: _handleUserInteraction,
          onPointerUp: _handleUserInteraction,
          child: MaterialApp(
            themeMode: ThemeMode.system,
            debugShowCheckedModeBanner: false,
            title: "BIX Wallet",
            navigatorKey: _navigationKey,
            theme: AppThemeData.appData(context),
            home: _buildHome(),
          ),
        );
      },
    );
  }

  Future<String>? _getData() async {
    await Future.delayed(const Duration(seconds: 5));
    return AuthDataSourceImpl.readFromFile();
  }

  _buildHome() {
    // return const EmailSignInScreen();
    return FutureBuilder<String>(
        future: _getData(),
        builder: (_, snapshot) {
          if (snapshot.hasData) {
            if (snapshot.data!.contains(',')) {
              return PasswordSignInScreen(
                email: snapshot.data!.split(',')[0],
                userType: UserType.verifieduser,
              );
            } else {
              //return const RegisterScreen();
              return const EmailSignInScreen();
            }
          } else {
            return const SplashScreen();
          }
        });
  }
}
