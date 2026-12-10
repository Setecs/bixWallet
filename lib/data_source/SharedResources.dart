
enum PayRequestScreenType { pay, request }
class SharedResources {
  String _mainIcon = "";
  String _background = "";
  String _header = "";
  String _coinName = "";
  String _coinType = "Point";
  String _walletPortalURL = "";
  bool isDean = false;

  String mainIcon() {
    return _mainIcon; 
  }

  String background() {
    return _background;
  }

  String header() {
    return _header;
  }

  String coinName() {
    return _coinName;
  }

  String coinType() {
    return _coinType;
  }

  String walletPortalURL() {
    return _walletPortalURL;
  }

  bool isDeanEnvironment() {
    return isDean;
  }

  set setMainIcon(String value) {
    _mainIcon = value;
  }

  set setBackground(String value) {
    _background = value;
  }

  set setHeader(String value) {
    _header = value;
  }

  set setCoinName(String value) {
    _coinName = value;
  }

  set setCoinType(String value) {
    _coinType = value;
  }

  set setWalletPortalURL(String value) {
    _walletPortalURL = value;
  }

  set setEnvironment(bool value) {
    isDean = value;
  }
}
