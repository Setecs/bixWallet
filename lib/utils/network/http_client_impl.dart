// ignore_for_file: constant_identifier_names

import 'dart:async';
import 'dart:convert';

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:http_parser/http_parser.dart';
import 'package:wallet/data_source/auth/auth_data_source.dart';
import 'package:wallet/models/error/app_error.dart';
import 'package:wallet/utils/logger/app_logger.dart';

enum RequestType { Post, Get, Patch, MultiPart, MultiPartPatch, Delete }

Duration _timeout = Duration(seconds: 10);
typedef JsonModelBuilder<TEntity> = TEntity Function(dynamic json);

class HttpClientImpl {
  final BuildContext context;
  HttpClientImpl(this.context);
  static void logRequest(url, body, bool auth) {
    AppLogger.logMessage('Url: $url ,Body: $body, Authorized: $auth');
  }

  static Future<Entity?> handleRequest<Entity>(
      {required ApiEndpoint apiEndpoint,
      Map<String, String>? body,
      Map<String, List<File?>>? imageArrayParts,
      Map<String, File?>? parts,
      Map<String, dynamic>? encodedBody,
      JsonModelBuilder<Entity>? responseConverter,
      bool? paginate}) async {
    late Uri url;
    final Duration requestTimeout = apiEndpoint.timeout ?? _timeout;

    Map<String, String> headers = {
      "Accept": "application/json",
    };

    // print(jsonEncode(encodedBody));

    body ??= {};
    Object body0;
    if (apiEndpoint.encodeBody) {
      body0 = jsonEncode(encodedBody);
      headers = {
        "Content-Type": "application/json",
      };
    } else {
      body0 = body;
    }

    RequestType request = apiEndpoint.method;
    bool needAuthorization = apiEndpoint.needsAuthorization;
    bool needServerAuthorization = apiEndpoint.needServerAuthorization;
    if (needServerAuthorization) {
      (body0 as Map<String, String>)
          .addAll({"authorizationKey": UserStorage.getUser().webLogin ?? ""});
    }

    if (needAuthorization) {
      (body0 as Map<String, String>)
          .addAll({"authorizationKey": UserStorage.getUser().key ?? ""});
    }
    String baseWithPath = (apiEndpoint.baseUrl ?? ApiEndpointProvider().baseUrl) +
        (apiEndpoint.path ?? '');
    String query = body.entries
        .map((e) =>
            '${Uri.encodeQueryComponent(e.key)}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');
    url = Uri.parse(query.isEmpty ? baseWithPath : '$baseWithPath?$query');
    // print(url);
    String urlWithCorrectEncoding = url.toString().replaceAll('+', '%20');
    url = Uri.parse(urlWithCorrectEncoding);
    //   url = Uri.parse(url.toFilePath());

    try {
      logRequest(url, body0, needAuthorization);

      late http.Response response;
      switch (request) {
        case RequestType.Get:
          {
            response = await http.Client()
                .get(url, headers: headers)
                .timeout(requestTimeout);
            break;
          }
        case RequestType.Post:
          {
            response = await http.Client()
                .post(url, body: body0, headers: headers)
                .timeout(requestTimeout);
            break;
          }
        case RequestType.Delete:
          {
            body.addAll({'_method': 'delete'});
            response = await http.Client()
                .post(url, body: body0, headers: headers)
                .timeout(requestTimeout);
            ;
            break;
          }
        case RequestType.Patch:
          {
            body.addAll({'_method': 'patch'});
            response = await http.Client()
                .post(url, body: body0, headers: headers)
                .timeout(requestTimeout);
            break;
          }
        case RequestType.MultiPart:
        case RequestType.MultiPartPatch:
          {
            if (request == RequestType.MultiPartPatch) {
              body.addAll({'_method': 'patch'});
            }
            var reguest = http.MultipartRequest('POST', url);

            if (encodedBody != null) {
              encodedBody.forEach((key, value) {
                if (value is String) {
                  reguest.fields[key] = value;
                } else if (value is int) {
                  reguest.fields[key] = value.toString();
                }
              });
            }

            reguest.fields.addAll(body);
            reguest.headers.addAll(headers);
            if (imageArrayParts != null) {
              for (int i = 0; i < imageArrayParts.length; i++) {
                for (int y = 0;
                    y < imageArrayParts.values.toList()[i].length;
                    y++) {
                  if (imageArrayParts.values.toList()[i][y] != null) {
                    reguest.files.add(await http.MultipartFile.fromPath(
                      '${imageArrayParts.keys.toList()[i]}[$y]',
                      imageArrayParts.values.toList()[i][y]!.path,
                    ));
                  }
                }
              }
            }

            if (parts != null) {
              for (int i = 0; i < parts.length; i++) {
                if (parts.values.toList()[i] != null) {
                  final partPath = parts.values.toList()[i]!.path;
                  final lower = partPath.toLowerCase();
                  MediaType? partType;
                  if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
                    partType = MediaType('image', 'jpeg');
                  } else if (lower.endsWith('.png')) {
                    partType = MediaType('image', 'png');
                  }
                  reguest.files.add(await http.MultipartFile.fromPath(
                    parts.keys.toList()[i],
                    partPath,
                    contentType: partType,
                  ));
                }
              }
            }
            http.StreamedResponse streamedResponse = await reguest.send().timeout(requestTimeout);;
            response = await Response.fromStream(streamedResponse);
            break;
          }
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        /// Since API has the default code for error response i.e 200,
        /// we need to handle error and success calls manually
        AppLogger.logMessage(response.body);
        if ((jsonDecode(response.body) as Map<String, dynamic>)
            .containsKey("error")) {
          _logError("${jsonDecode(response.body)['error']['message']}");
          throw AppError(
              message1: jsonDecode(response.body)['error']['message'],
              code: response.statusCode);
        } else {
          if (responseConverter != null) {
            // if (jsonDecode(response.body)['status'] == 'Info' || jsonDecode(response.body)['status'] =='Error') {
            //   throw AppError(
            //     message1: jsonDecode(response.body)['messageLine1'],
            //     message2: jsonDecode(response.body)['messageLine2'],
            //   );
            // } else {
            //   return responseConverter(jsonDecode(response.body)['data']);
            // }
            if (paginate ?? false) {
              return responseConverter(jsonDecode(response.body));
            }
            return responseConverter(jsonDecode(response.body));
          } else {
            return Future.value();
          }
        }
      } else if (response.statusCode == 201) {
        _logError("${jsonDecode(response.body)['data']}");
        throw AppError(
            message1: jsonDecode(response.body)['data'],
            code: response.statusCode);
      } else if (response.statusCode == 400) {
        _logError("${jsonDecode(response.body)['message']}");
        throw AppError(
            message1: jsonDecode(response.body)['message'],
            code: response.statusCode);
      } else if (response.statusCode == 401) {
        _logError("${jsonDecode(response.body)['message']}");
        throw AppError(
            message1: jsonDecode(response.body)['message'],
            code: response.statusCode);
      } else if (response.statusCode == 422) {
        _logError("${jsonDecode(response.body)['message']}");
        throw AppError(
            message1: jsonDecode(response.body)['message'],
            code: response.statusCode);
      } else {
        if (response.body.isEmpty) {
          return Future.value();
        }
        if ((jsonDecode(response.body) as Map<String, dynamic>)
            .containsKey("error")) {
          _logError("${jsonDecode(response.body)['error']['message']}");
          throw AppError(
              message1: jsonDecode(response.body)['error']['message'],
              code: response.statusCode);
        }
        if ((jsonDecode(response.body) as Map<String, dynamic>)
            .containsKey("errors")) {
          _logError("${jsonDecode(response.body)['error']['message']}");
          throw AppError(
              message1: jsonDecode(response.body)['errors']['message'],
              code: response.statusCode);
        } else if (response.body.contains('error')) {
          _logError("${jsonDecode(response.body)['error']}");
          throw AppError(
              message1: jsonDecode(response.body)['error'],
              code: response.statusCode);
        } else {
          _logError("Unexpected Server Response $json");
          throw AppError(message1: 'Unexpected Server Respons');
        }
      }
    } on SocketException catch (e, s) {
      AppLogger.logError("Error $e with trace $s");
      _logError(e.message.toString());
      throw AppError(message1: 'No Internet connection', code: 1);
    } on TimeoutException catch (e, s) {
      AppLogger.logError("Error $e with trace $s");
      _logError(e.message.toString());
      throw AppError(message1: 'Problems at the Wallet Portal !',
      message2: "Please try again later",
       code: 400);
    } on FormatException catch (e, s) {
      AppLogger.logError("Error $e with trace $s");
      _logError(e.message.toString());
      throw AppError.common();
      // throw AppError(message1: 'Server Error! Invalid Response', code: 3);
    } on AppError catch (e, s) {
      AppLogger.logError("Error $e with trace $s");
      _logError(e.message1.toString());
      throw AppError(message1: e.message1, code: e.code);
    } catch (e, s) {
      AppLogger.logError("Error $e with trace $s");
      _logError(e.toString());
      throw AppError(
          message1: 'Problems at the Portal',
          message2: "Please try again later",
          code: 400);
    }
  }

  static _logError(String s) {}
}

class ApiEndpointProvider {
  String baseUrl = 'https://bixportal.com/';

  ApiEndpointProvider({this.baseUrl = 'https://bixportal.com/'});
  final auth = _ApiAuthEndpoints();
  final wallet = _ApiWalletEndpoints();
}

class _ApiAuthEndpoints {
  final ApiEndpoint validateMobileAccount = ApiEndpoint(
      path: 'validateMobileAccount',
      method: RequestType.Get,
      needsAuthorization: false);
  final ApiEndpoint registerUser = ApiEndpoint(
      path: 'registerUser', method: RequestType.Get, needsAuthorization: false);
  final ApiEndpoint updateAddress = ApiEndpoint(
      path: 'updateAddress',
      method: RequestType.Get,
      needsAuthorization: false);
  final ApiEndpoint fetchPartner = ApiEndpoint(
      path: 'fetchPartner', method: RequestType.Get, needsAuthorization: true);

  final ApiEndpoint login = ApiEndpoint(
      path: 'login', method: RequestType.Get, needsAuthorization: false);
  ApiEndpoint authRequest(String url) => ApiEndpoint(
      path: '/authRequest',
      method: RequestType.Get,
      needsAuthorization: false,
      baseUrl: url);
  ApiEndpoint webLogin(String url) => ApiEndpoint(
      path: '/login',
      method: RequestType.Get,
      needsAuthorization: false,
      baseUrl: url);
  ApiEndpoint loginRequest(String url) => ApiEndpoint(
      path: '/loginRequest',
      method: RequestType.Get,
      needsAuthorization: false,
      baseUrl: url);

  final ApiEndpoint logout = ApiEndpoint(
      path: 'logout', method: RequestType.Get, needsAuthorization: true);
  ApiEndpoint webServerLogout(String url) => ApiEndpoint(
      path: '/logout',
      method: RequestType.Get,
      needServerAuthorization: true,
      baseUrl: url);
  final ApiEndpoint uploadPhoto = ApiEndpoint(
      path: 'uploadPhoto', method: RequestType.Get, needsAuthorization: true);
  final ApiEndpoint uploadImage = ApiEndpoint(
      path: 'uploadImage',
      method: RequestType.MultiPart,
      needsAuthorization: true);
}

class _ApiWalletEndpoints {
  final ApiEndpoint bixCoinsListTransactions = ApiEndpoint(
      path: 'bixCoinsListTransactions',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bankCardsListTransactions = ApiEndpoint(
      path: 'bankCardsListTransactions',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bankAccountsListTransactions = ApiEndpoint(
      path: 'bankAccountsListTransactions',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bixCoinsMakePayment = ApiEndpoint(
      path: 'bixCoinsMakePayment',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bixCoinsRequestPayment = ApiEndpoint(
      path: 'bixCoinsRequestPayment',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bixCoinsBuyUsingCreditCard = ApiEndpoint(
      path: 'bixCoinsBuyUsingCreditCard',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bixCoinsBuyUsingBankAccount = ApiEndpoint(
      path: 'bixCoinsBuyUsingBankAccount',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bankCardsRegisterCreditCard = ApiEndpoint(
      path: 'bankCardsRegisterCreditCard',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankAccountsRegisterDebitCard = ApiEndpoint(
      path: 'bankAccountsRegisterDebitCard',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankCardsDeleteCreditCard = ApiEndpoint(
      path: 'bankCardsDeleteCreditCard',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankAccountsDeleteBankAccount = ApiEndpoint(
      path: 'bankAccountsDeleteBankAccount',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bankAccountsDeleteDebitCard = ApiEndpoint(
      path: 'bankAccountsDeleteDebitCard',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankCardsCardPayment = ApiEndpoint(
      path: 'bankCardsCardPayment',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankAccountsRegisterBankAccount = ApiEndpoint(
      path: 'bankAccountsRegisterBankAccount',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankCardsMakePayment = ApiEndpoint(
      path: 'bankCardsMakePayment',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint bankAccountsMakePayment = ApiEndpoint(
      path: 'bankAccountsMakePayment',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankAccountsRequestPayment = ApiEndpoint(
      path: 'bankAccountsRequestPayment',
      method: RequestType.Get,
      needsAuthorization: true);

  final ApiEndpoint fetchSessionToken = ApiEndpoint(
      path: 'fetchSessionToken',
      method: RequestType.Get,
      needsAuthorization: true);
  final ApiEndpoint bankAccountsDebitCardPayment = ApiEndpoint(
      path: 'bankAccountsDebitCardPayment',
      method: RequestType.Get,
      needsAuthorization: true,
      timeout: const Duration(seconds: 150));

  // Data Security Endpoints
  final ApiEndpoint fetchCredentials = ApiEndpoint(
      path: 'fetchCredentials',
      method: RequestType.Get,
      needsAuthorization: true);
}

class ApiEndpoint {
  final String? path;
  final RequestType method;
  final bool needsAuthorization, needServerAuthorization;
  final bool encodeBody;
  final String? baseUrl;
  final Duration? timeout;

  ApiEndpoint(
      {this.path,
      required this.method,
      this.needsAuthorization = false,
      this.needServerAuthorization = false,
      this.encodeBody = false,
      this.baseUrl,
      this.timeout});
}
