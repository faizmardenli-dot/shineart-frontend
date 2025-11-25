// ignore_for_file: empty_catches

import 'package:dio/dio.dart';
import 'package:shineart_user/common/models/error_response_model.dart';
import 'package:shineart_user/common/enums/app_mode.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/main.dart';
import 'package:shineart_user/utill/app_constants.dart';
import 'package:flutter/foundation.dart';

class ApiErrorHandler {
  static dynamic getMessage(error) {
    dynamic errorDescription = "";
    if (error is Exception) {
      try {
        if (error is DioException) {
          switch (error.type) {
            case DioExceptionType.cancel:
              errorDescription = "Request to API server was cancelled";
              break;

            case DioExceptionType.receiveTimeout:
              errorDescription =
                  "Receive timeout in connection with API server";
              break;
            case DioExceptionType.badResponse:
              switch (error.response!.statusCode) {
                case 500:
                case 503:
                  errorDescription = error.response!.statusMessage;
                  break;
                case 401:
                case 403:
                  try {
                    errorDescription =
                        ErrorResponseModel.fromJson(error.response?.data)
                            .errors![0]
                            .message!;
                    final errorResponse =
                        ErrorResponseModel.fromJson(error.response?.data);
                    // Safely access the message, providing a default if any part is null or empty
                    errorDescription = (errorResponse.errors != null &&
                            errorResponse.errors!.isNotEmpty)
                        ? (errorResponse.errors![0].message ??
                            "Unknown error from server")
                        : "Unknown error from server";
                  } catch (e) {
                    errorDescription = "Failed to parse error response: $e";
                  }
                  break;
                default:
                  ErrorResponseModel? errorResponse;
                  try {
                    errorResponse =
                        ErrorResponseModel.fromJson(error.response!.data);
                  } catch (e) {
                    if (kDebugMode) {
                      print('error is -> ${e.toString()}');
                    }
                  }

                  if (errorResponse != null &&
                      errorResponse.errors != null &&
                      errorResponse.errors!.isNotEmpty) {
                    if (kDebugMode) {
                      print(
                          'error----------------== ${errorResponse.errors![0].message} || error: ${error.response!.requestOptions.uri}');
                    }
                    errorDescription = errorResponse.toJson();
                  } else {
                    errorDescription =
                        "Failed to load data - status code: ${error.response!.statusCode}";
                  }
              }
              break;
            case DioExceptionType.sendTimeout:
              errorDescription =
                  getTranslated('send_timeout_with_server', Get.context!);
              break;
            case DioExceptionType.connectionTimeout:
              errorDescription =
                  getTranslated('send_timeout_with_server', Get.context!);
              break;
            case DioExceptionType.badCertificate:
              errorDescription =
                  getTranslated('incorrect_certificate', Get.context!);
              break;
            // case DioExceptionType.connectionError:
            //   errorDescription = '${getTranslated('unavailable_to_process_data', Get.context!)} ${ AppMode.demo == AppConstants.appMode
            //       ? error.response?.requestOptions.path  : error.response!.statusCode}' ;
            //   break;
            case DioExceptionType.connectionError:
              String path = 'unknown';
              int? statusCode;

              if (error.response != null) {
                path = error.response!.requestOptions.path;
                statusCode = error.response!.statusCode;
              } else if (error.requestOptions != null) {
                path = error.requestOptions!.path;
              }

              errorDescription =
                  getTranslated('unavailable_to_process_data', Get.context!) ??
                      'Unavailable to process data';

              if (AppMode.demo == AppConstants.appMode) {
                errorDescription += ' - Path: $path';
              } else if (statusCode != null) {
                errorDescription += ' - Status: $statusCode';
              }
              break;
            case DioExceptionType.unknown:
              debugPrint(
                  'error----------------== ${error.response?.requestOptions.path} || ${error.response?.statusCode} ${error.response?.data}');

              errorDescription =
                  getTranslated('unavailable_to_process_data', Get.context!);
              break;
          }
        } else {
          errorDescription = "Unexpected error occured";
        }
      } on FormatException catch (e) {
        errorDescription = e.toString();
      }
    } else {
      errorDescription = "is not a subtype of exception";
    }
    return errorDescription;
  }
}
