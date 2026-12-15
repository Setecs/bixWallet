import 'dart:async';
import 'dart:convert';

import 'package:webview_flutter/webview_flutter.dart';
import 'package:wallet/utils/network/http_client_impl.dart';

class IoniaTokens {
  final String cardNumber;
  final String cardCVV;
  const IoniaTokens(this.cardNumber, this.cardCVV);
}

class IoniaTokenizerException implements Exception {
  final String message;
  const IoniaTokenizerException(this.message);
  @override
  String toString() => message;
}

class IoniaTokenizer {
  static const String pageName = 'mobileDebitCardPayment.html';

  final WebViewController controller = WebViewController();
  final Completer<void> _ready = Completer<void>();
  Completer<IoniaTokens>? _tokens;

  IoniaTokenizer() {
    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel('BixWallet', onMessageReceived: _onMessage)
      ..setNavigationDelegate(NavigationDelegate(
        onWebResourceError: (WebResourceError error) {
          if (error.isForMainFrame ?? true) {
            _fail('Tokenization page could not be loaded');
          }
        },
      ));
  }

  Future<void> load() {
    return controller
        .loadRequest(Uri.parse(ApiEndpointProvider().baseUrl + pageName));
  }

  void _onMessage(JavaScriptMessage message) {
    Map<String, dynamic> data;
    try {
      data = jsonDecode(message.message) as Map<String, dynamic>;
    } catch (_) {
      return;
    }
    switch (data['type']) {
      case 'ready':
        if (!_ready.isCompleted) _ready.complete();
        break;
      case 'tokens':
        final String number = (data['cardNumber'] ?? '').toString();
        final String cvv = (data['cardCVV'] ?? '').toString();
        if (_tokens != null && !_tokens!.isCompleted) {
          if (number.isEmpty || cvv.isEmpty) {
            _tokens!.completeError(
                const IoniaTokenizerException('Tokenization returned no token'));
          } else {
            _tokens!.complete(IoniaTokens(number, cvv));
          }
        }
        break;
      case 'error':
        _fail((data['message'] ?? 'Tokenization failed').toString());
        break;
    }
  }

  void _fail(String message) {
    final IoniaTokenizerException error = IoniaTokenizerException(message);
    if (!_ready.isCompleted) {
      _ready.completeError(error);
    } else if (_tokens != null && !_tokens!.isCompleted) {
      _tokens!.completeError(error);
    }
  }

  Future<void> waitUntilReady() => _ready.future.timeout(
        const Duration(seconds: 20),
        onTimeout: () =>
            throw const IoniaTokenizerException('Tokenization page timed out'),
      );

  Future<IoniaTokens> tokenize({
    required String sessionToken,
    required String correlationId,
    required String amount,
    required String cardOwner,
    required String cardNumber,
    required String expirationMonth,
    required String expirationYear,
    required String cardCVV,
  }) async {
    await waitUntilReady();
    _tokens = Completer<IoniaTokens>();
    final String params = jsonEncode({
      'sessionToken': sessionToken,
      'correlationId': correlationId,
      'amount': amount,
      'cardOwner': cardOwner,
      'cardNumber': cardNumber,
      'expirationMonth': expirationMonth,
      'expirationYear': expirationYear,
      'cardCVV': cardCVV,
    });
    await controller.runJavaScript('window.bixTokenize($params);');
    return _tokens!.future.timeout(
      const Duration(seconds: 40),
      onTimeout: () =>
          throw const IoniaTokenizerException('Tokenization timed out'),
    );
  }
}
