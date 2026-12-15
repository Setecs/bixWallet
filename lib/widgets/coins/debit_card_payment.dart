// ignore_for_file: use_build_context_synchronously

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:wallet/data_source/SharedResourcesManager.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/app_validators.dart';
import 'package:wallet/utils/credentials/address_model.dart';
import 'package:wallet/utils/credentials/persistence_resources.dart';
import 'package:wallet/utils/encryption/app_encrypter.dart';
import 'package:wallet/utils/ionia/ionia_tokenizer.dart';
import 'package:wallet/utils/network/http_client_impl.dart';
import 'package:wallet/utils/themes/app_theme.dart';
import 'package:wallet/widgets/auth/passsword_signin_screen.dart';
import 'package:wallet/widgets/custom_widgets/app_textfields.dart';
import 'package:wallet/widgets/custom_widgets/dialogs/success_dialog.dart';
import 'package:wallet/widgets/custom_widgets/receipent_button.dart';
import 'package:wallet/widgets/home/home_widget.dart';

class DebitCardPaymentScreen extends StatefulWidget {
  const DebitCardPaymentScreen({super.key});

  @override
  State<DebitCardPaymentScreen> createState() => _DebitCardPaymentScreenState();
}

class _DebitCardPaymentScreenState extends State<DebitCardPaymentScreen> {
  TextEditingController _emailController = TextEditingController();
  final TextEditingController _invoiceRefController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _passWordController = TextEditingController();
  final TextEditingController _cardController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _showAmountKeypad = false;
  bool _showPinKeypad = false;
  bool _busy = false;
  bool _loading = false;

  Map<String, String>? _card;
  Address? _address;
  String? _mobileNumber;
  IoniaTokenizer? _tokenizer;

  String _sessionToken = '';
  String _correlationId = '';
  String _tokNumber = '';
  String _tokCVV = '';
  String _requestType = '';
  String _verifyStatus = '';
  String _tandcVersionId = '';
  String _termsAcceptedAt = '-';

  @override
  void initState() {
    super.initState();
    _loadStoredData();
  }

  Future<void> _loadStoredData() async {
    final Map<String, String>? card =
        await FinancialData.cardFields(isDebit: true);
    final Address? address = await DataExtractor.extractAddress();
    final String? mobile = await DataExtractor.extractMobile();
    if (!mounted) return;
    setState(() {
      _card = card;
      _address = address;
      _mobileNumber = mobile;
      _cardController.text = card == null ? '' : _cardSummary(card);
    });
  }

  String _cardSummary(Map<String, String> card) {
    final String number = card['cardNumber'] ?? '';
    final String last4 =
        number.length >= 4 ? number.substring(number.length - 4) : number;
    final String year = card['expirationYear'] ?? '';
    final String yy = year.length >= 2 ? year.substring(year.length - 2) : year;
    final String name = card['debitCardFriendlyName'] ?? '';
    return '$name  **** $last4  ${_twoDigits(card['expirationMonth'] ?? '')}/$yy';
  }

  String _twoDigits(String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 2 ? digits.substring(digits.length - 2) : digits.padLeft(2, '0');
  }

  String _fourDigitYear(String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length == 2 ? '20$digits' : digits;
  }

  String _isoNow() {
    final DateTime t = DateTime.now().toUtc();
    String p(int v, [int w = 2]) => v.toString().padLeft(w, '0');
    return '${p(t.year, 4)}-${p(t.month)}-${p(t.day)}T${p(t.hour)}:${p(t.minute)}:${p(t.second)}.${p(t.millisecond, 3)}Z';
  }

  void _resetProtocol() {
    _sessionToken = '';
    _correlationId = '';
    _tokNumber = '';
    _tokCVV = '';
    _requestType = '';
    _verifyStatus = '';
    _tandcVersionId = '';
    _termsAcceptedAt = '-';
  }

  void _showLoading() {
    if (_loading) return;
    _loading = true;
    AppDialogImpl.showLoadingDialog(context);
  }

  void _hideLoading() {
    if (!_loading) return;
    _loading = false;
    if (mounted) Navigator.pop(context);
  }

  void _removeTokenizer() {
    if (_tokenizer != null && mounted) {
      setState(() => _tokenizer = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              children: [
                AppBar(
                  leading: const SizedBox(),
                  flexibleSpace: Image.asset(
                    SharedResourcesManager.sharedResources_.header(),
                    fit: BoxFit.fill,
                    width: MediaQuery.sizeOf(context).width,
                  ),
                ),
                SizedBox(height: 30.h),
                Text(
                  'Pay with Debit Card',
                  style: Theme.of(context)
                      .textTheme
                      .bodyMedium!
                      .copyWith(fontSize: 16.sp, fontWeight: FontWeight.bold),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: SizedBox(
                        width: MediaQuery.sizeOf(context).width,
                        child: _buildForm()),
                  ),
                ),
              ],
            ),
          ),
          if (_tokenizer != null)
            Positioned(
              left: 0,
              bottom: 0,
              width: 1,
              height: 1,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.01,
                  child: WebViewWidget(controller: _tokenizer!.controller),
                ),
              ),
            ),
          if (_showAmountKeypad || _showPinKeypad) _buildKeypad(),
        ],
      ),
    );
  }

  Widget _buildKeypad() {
    return Align(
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
                isDecimal: _showAmountKeypad,
                onNumberpress: (dynamic value) {
                  if (_showPinKeypad) {
                    if (_passWordController.text.length <= 7) {
                      _passWordController.text =
                          '${_passWordController.text}$value';
                    }
                  } else {
                    _amountController.text = NumKeypadHelper.parseDecimal(
                        _amountController.text, value);
                  }
                  setState(() {});
                },
                onBackPress: () {
                  final TextEditingController c =
                      _showPinKeypad ? _passWordController : _amountController;
                  if (c.text.isNotEmpty) {
                    c.text = c.text.substring(0, c.text.length - 1);
                  }
                  setState(() {});
                },
                onClosePress: () {
                  setState(() {
                    _showAmountKeypad = false;
                    _showPinKeypad = false;
                  });
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _closeKeypads() {
    if (_showAmountKeypad || _showPinKeypad) {
      setState(() {
        _showAmountKeypad = false;
        _showPinKeypad = false;
      });
    }
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 15.h),
        AppTextField(
          hint: 'Debit Card',
          maxLines: 1,
          readOnly: true,
          controller: _cardController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(height: 5.h),
        AppTextField(
            hint: 'Receiver’s E-mail',
            onTap: _closeKeypads,
            maxLines: 1,
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            validator: (_) => Validators.emailValidator(_!),
            suffix: ReceipeintButton(onTap: (_) {
              if (_ != null) {
                _emailController = TextEditingController(text: _);
                setState(() {});
              }
            })),
        SizedBox(height: 5.h),
        AppTextField(
          hint: 'Invoice Reference (Optional)',
          maxLines: 1,
          onTap: _closeKeypads,
          controller: _invoiceRefController,
          keyboardType: TextInputType.text,
        ),
        SizedBox(height: 5.h),
        AppTextField(
          hint: 'Amount to pay',
          maxLines: 1,
          readOnly: true,
          showCursor: true,
          controller: _amountController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (_) => Validators.emptyAmountValidator(_!),
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() {
              _showPinKeypad = false;
              _showAmountKeypad = !_showAmountKeypad;
            });
          },
        ),
        SizedBox(height: 5.h),
        AppTextField(
          hint: 'PIN (8 digits)',
          showCursor: true,
          controller: _passWordController,
          isObscure: true,
          readOnly: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(8)
          ],
          validator: (_) => Validators.passwordValidator(_!),
          onTap: () {
            FocusScope.of(context).unfocus();
            setState(() {
              _showAmountKeypad = false;
              _showPinKeypad = !_showPinKeypad;
            });
          },
        ),
        SizedBox(height: 20.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildButton('Make Payment', _processTransaction),
            _buildButton('Cancel', () => Navigator.pop(context)),
          ],
        ),
      ]),
    );
  }

  Widget _buildButton(String title, GestureTapCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30.h,
        width: (MediaQuery.sizeOf(context).width - 100) / 2,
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

  void _showFailure(String line1, String line2) {
    AppDialogImpl.showFailureDialog(context, () {
      Navigator.pop(context);
    }, message1: line1, message2: line2);
  }

  void _showInfo(String line1, String line2) {
    AppDialogImpl.showInfoDialog(context, () {
      Navigator.pop(context);
    }, message1: line1, message2: line2);
  }

  Future<void> _processTransaction() async {
    FocusScope.of(context).unfocus();
    _closeKeypads();
    if (_busy || !_formKey.currentState!.validate()) return;

    if (_card == null) {
      _showFailure('Debit Card data not found !',
          'Delete Debit Card and register it again.');
      return;
    }
    if (_address == null) {
      _showFailure('Not found ',
          'Please login on https://bixportal.com and register address !');
      return;
    }

    final String fileData = await AuthDataSourceImpl.readFromFile();
    final String storedEmail = fileData.split(',')[0];
    final String email =
        AppEncryter.decrypt(fileData.split(',')[1], _passWordController.text);
    if (email != storedEmail) {
      _showFailure('Error', 'Please enter correct PIN');
      return;
    }

    _busy = true;
    _resetProtocol();
    _showLoading();
    final IoniaTokenizer tokenizer = IoniaTokenizer();
    setState(() => _tokenizer = tokenizer);
    final Future<void> pageLoad = tokenizer.load();

    try {
      final Map<String, dynamic> session = await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider().wallet.fetchSessionToken,
          body: {'rtpProcessorName': 'ioniapay', 'sender': 'mobile'},
          responseConverter: (_) => _);
      final List<dynamic> data =
          session['data'] is List ? session['data'] as List<dynamic> : [];
      if (session['status'] != 'Success' ||
          data.length < 2 ||
          (data[0] ?? '').toString().isEmpty ||
          (data[1] ?? '').toString().isEmpty) {
        throw AppError(
            message1: 'Problems with the Processor to make payment',
            message2: 'Please try again later');
      }
      _sessionToken = data[0].toString();
      _correlationId = data[1].toString();

      await pageLoad;
      final IoniaTokens tokens = await tokenizer.tokenize(
        sessionToken: _sessionToken,
        correlationId: _correlationId,
        amount: double.parse(_amountController.text).toStringAsFixed(2),
        cardOwner: _card!['cardOwner'] ?? '',
        cardNumber: _card!['cardNumber'] ?? '',
        expirationMonth: _twoDigits(_card!['expirationMonth'] ?? ''),
        expirationYear: _fourDigitYear(_card!['expirationYear'] ?? ''),
        cardCVV: _card!['cardCVV'] ?? '',
      );
      _removeTokenizer();
      _tokNumber = tokens.cardNumber;
      _tokCVV = tokens.cardCVV;
      _requestType = 'verify';
      await _sendPayRequest();
    } on IoniaTokenizerException {
      _removeTokenizer();
      _resetProtocol();
      _hideLoading();
      _showFailure('Card data could not be verified !',
          'Please check card data or try again later');
    } on AppError catch (e) {
      _removeTokenizer();
      _resetProtocol();
      _hideLoading();
      _showFailure(e.message1, e.message2 ?? '');
    } catch (_) {
      _removeTokenizer();
      _resetProtocol();
      _hideLoading();
      _showFailure('Problems with the Processor to make payment',
          'Please try again later');
    } finally {
      _busy = false;
    }
  }

  Map<String, String> _payBody() {
    final List<String> owner = (_card!['cardOwner'] ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((w) => w.isNotEmpty)
        .toList();
    final String lastName = owner.isEmpty ? '' : owner.removeLast();
    final String firstName = owner.join(' ');
    final Map<String, String> body = {
      'receiverEmail': _emailController.text.trim(),
      'sender': 'mobile',
      'senderEmail': '',
      'cardOwnerFirstName': firstName.isEmpty ? '-' : firstName,
      'cardOwnerLastName': lastName.isEmpty ? '-' : lastName,
      'txType': 'achCredit',
      'invoiceRef': _invoiceRefController.text.trim(),
      'sendAmount': double.parse(_amountController.text).toStringAsFixed(2),
      'cardNumber': _tokNumber,
      'cardCVV': _tokCVV,
      'expirationMonth': _twoDigits(_card!['expirationMonth'] ?? ''),
      'expirationYear': _fourDigitYear(_card!['expirationYear'] ?? ''),
      'sessionToken': _sessionToken,
      'xCorrelationId': _correlationId,
      'termsAcceptedAt': _termsAcceptedAt,
      'requestType': _requestType,
      ...FinancialData.addressFields(_address!, _mobileNumber),
    };
    if (_tandcVersionId.isNotEmpty) {
      body['termsAndConditionsVersionId'] = _tandcVersionId;
    }
    return body;
  }

  Future<void> _sendPayRequest() async {
    _showLoading();
    Map<String, dynamic> reply;
    try {
      final Map<String, String> body = _payBody();
      body['senderEmail'] =
          (await AuthDataSourceImpl.readFromFile()).split(',')[0];
      reply = await HttpClientImpl.handleRequest(
          apiEndpoint: ApiEndpointProvider().wallet.bankAccountsDebitCardPayment,
          body: body,
          responseConverter: (_) => _);
    } on AppError catch (e) {
      _resetProtocol();
      _hideLoading();
      _showFailure(e.message1, e.message2 ?? '');
      return;
    }
    _hideLoading();
    if (!mounted) return;

    if (reply['replyType'] == 'tandcReply' && reply['status'] == 'Success') {
      await _handleVerifyReply(reply);
      return;
    }
    if (reply['replyType'] == 'userVerifyReply' &&
        reply['status'] == 'Success') {
      await _handleUserVerifyReply(
          (reply['messageLine1'] ?? '').toString(),
          (reply['messageLine2'] ?? '').toString());
      return;
    }

    _resetProtocol();
    final String line1 = (reply['messageLine1'] ?? '').toString();
    final String line2 = (reply['messageLine2'] ?? '').toString();
    if (reply['status'] == 'Success') {
      AppDialogImpl.showSuccessDialog(context, _launchHomeWidget,
          message1: line1, message2: line2);
    } else if (reply['status'] == 'Error' || reply['status'] == 'Failed') {
      _showFailure(line1.isEmpty ? 'Error' : line1, line2);
    } else {
      _showInfo(line1, line2);
    }
  }

  String _dataAt(Map<String, dynamic> reply, int index) {
    final dynamic data = reply['data'];
    if (data is List && data.length > index && data[index] != null) {
      return data[index].toString();
    }
    return '';
  }

  Future<void> _handleVerifyReply(Map<String, dynamic> reply) async {
    final String version = _dataAt(reply, 4);
    final String status = _dataAt(reply, 2);
    if (version.isNotEmpty && version != '-') _tandcVersionId = version;
    if (status.isNotEmpty && status != '-') _verifyStatus = status;

    final bool accepted = await _showTandcDialog(_dataAt(reply, 0).trim());
    if (!mounted) return;
    if (!accepted) {
      _resetProtocol();
      _showInfo('Since you did not accept T&C', 'the transaction is terminated');
      return;
    }
    _termsAcceptedAt = _isoNow();
    if (_verifyStatus == '200') {
      await _handleUserVerifyReply('Click on the SMS Link sent to your phone !',
          'then click OK to approve and perform payment');
    } else {
      _requestType = 'userVerify';
      await _sendPayRequest();
    }
  }

  Future<void> _handleUserVerifyReply(String line1, String line2) async {
    await _showSmsDialog(
        line1.isEmpty ? 'Click on the SMS Link sent to your phone !' : line1,
        line2.isEmpty ? 'then click OK to approve and perform payment' : line2);
    if (!mounted) return;
    _requestType = 'makePayment';
    await _sendPayRequest();
  }

  Future<void> _showSmsDialog(String line1, String line2) {
    return showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Info'),
          content: Text('$line1\n$line2'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('OK'),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool> _showTandcDialog(String html) async {
    final String text = TandcText.fromHtml(html);
    bool? choice;
    final bool? result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (context, setDialogState) {
            void pick(bool accepted) {
              if (choice != null) return;
              setDialogState(() => choice = accepted);
              Future.delayed(const Duration(milliseconds: 250), () {
                if (Navigator.of(dialogContext).canPop()) {
                  Navigator.pop(dialogContext, accepted);
                }
              });
            }

            return AlertDialog(
              title: const Text('Terms and Conditions'),
              content: SizedBox(
                width: double.maxFinite,
                height: MediaQuery.sizeOf(context).height * 0.5,
                child: SingleChildScrollView(child: Text(text)),
              ),
              actions: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _tandcCheckbox('Accept T&C', choice == true, choice != null,
                        () => pick(true)),
                    _tandcCheckbox('Reject T&C', choice == false,
                        choice != null, () => pick(false)),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
    return result ?? false;
  }

  Widget _tandcCheckbox(
      String label, bool checked, bool disabled, VoidCallback onTick) {
    return InkWell(
      onTap: disabled ? null : onTick,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(value: checked, onChanged: disabled ? null : (_) => onTick()),
          Text(label),
        ],
      ),
    );
  }

  void _launchHomeWidget() {
    Route route = MaterialPageRoute(
        builder: (_) => const HomeWidget(
              currentPageIndex: 1,
            ));
    Navigator.pushAndRemoveUntil(context, route, (route) => false);
  }
}

class TandcText {
  static String fromHtml(String html) {
    String s = html;
    s = s.replaceAllMapped(
        RegExp(r'''<a\s[^>]*href\s*=\s*["']([^"']*)["'][^>]*>(.*?)</a>''',
            caseSensitive: false, dotAll: true), (m) {
      final String label = (m.group(2) ?? '').replaceAll(RegExp(r'<[^>]*>'), '').trim();
      final String url = (m.group(1) ?? '').trim();
      if (label.isEmpty) return url;
      if (url.isEmpty || label == url) return label;
      return '$label ($url)';
    });
    s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    s = s.replaceAll(RegExp(r'<p(\s[^>]*)?>', caseSensitive: false), '\n');
    s = s.replaceAll(RegExp(r'</p\s*>', caseSensitive: false), '\n\n');
    s = s.replaceAll(RegExp(r'</li\s*>', caseSensitive: false), '\n');
    s = s.replaceAll(RegExp(r'<li[^>]*>', caseSensitive: false), '• ');
    s = s.replaceAll(RegExp(r'<[^>]*>'), '');
    s = s
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&');
    s = s.replaceAll(RegExp(r'[ \t]+\n'), '\n').replaceAll(RegExp(r'\n{3,}'), '\n\n');
    return s.trim();
  }
}
