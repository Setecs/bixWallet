import 'package:wallet/data_source/SharedResources.dart';

class SharedResourcesManager {
  static SharedResources sharedResources_ = SharedResources();
  fill() {
    sharedResources_.setBackground = "assets/images/bixwalletbg.png";
    sharedResources_.setHeader = "assets/images/BIXWallet_Header.png";
    sharedResources_.setMainIcon = "assets/app_logo.png";
    sharedResources_.setCoinName = "BIX";
    sharedResources_.setCoinType = "Point";
    sharedResources_.setWalletPortalURL = "https://demo.bixwallet.com/";
    sharedResources_.setEnvironment = true;
  }

  fillNew() {
    // sharedResources_.setBackground = "assets/images/bix_wallet_background.png";
    sharedResources_.setBackground = "assets/images/1.jpeg";
    
    sharedResources_.setHeader = "assets/images/BIXWallet_Header1.png";
    sharedResources_.setMainIcon = "assets/app_logo.png";
    sharedResources_.setCoinName = "BIX";
    sharedResources_.setCoinType = "Point";
    sharedResources_.setWalletPortalURL = "https://demo.bixwallet.com/";
    sharedResources_.setEnvironment = false;
  }

  static SharedResources get() {
    return sharedResources_;
  }
}
