import 'dart:io';

import 'package:dio/dio.dart';

import 'api_error.dart';
//ignore_for_file:type_literal_in_constant_pattern

class ApiException implements Exception {
  final dynamic _exception;
  late ApiError apiError;

  ApiException(this._exception, {ApiError? apiError}) {
    _manageException(apiError ?? ApiError.unknown());
  }

  void _manageException(ApiError defaultError) {
    switch (_exception.runtimeType) {
      case SocketException:
        apiError = ApiError.noInternet();
        break;
      case const (DioException):
        final error = _exception as DioException;
        switch (error.type) {
          case DioExceptionType.connectionError:
            apiError = ApiError.noInternet();
            break;
          case DioExceptionType.sendTimeout:
          case DioExceptionType.receiveTimeout:
          case DioExceptionType.connectionTimeout:
            apiError = ApiError.connectionError();
            break;
          case DioExceptionType.badResponse:
            if (error.response!.data != null) {
              try {
                // Handle different error message formats
                String errorMessage = "";
                if (error.response!.data is Map) {
                  // Try to get message from response data
                  final data = error.response!.data as Map;
                  if (data.containsKey("message")) {
                    final message = data["message"];
                    if (message is String) {
                      errorMessage = message;
                    } else if (message is List) {
                      // Handle array of error messages
                      errorMessage = message.join(", ");
                    }
                  } else if (data.containsKey("errors")) {
                    // Handle errors field
                    final errors = data["errors"];
                    if (errors is List) {
                      errorMessage = errors.join(", ");
                    } else if (errors is String) {
                      errorMessage = errors;
                    }
                  }
                } else if (error.response!.data is List) {
                  // Handle direct array response
                  final data = error.response!.data as List;
                  errorMessage = data.join(", ");
                } else if (error.response!.data is String) {
                  // Handle direct string response
                  errorMessage = error.response!.data as String;
                }

                if (errorMessage.isNotEmpty) {
                  apiError = ApiError.unknown(title: "Error", message: errorMessage);
                } else {
                  throw Exception("No message found");
                }
              } catch (e) {
                if (error.response!.statusCode == 404) {
                  apiError = ApiError.notFound();
                } else if (error.response!.statusCode == 500) {
                  apiError = ApiError.serverError();
                } else if (error.response!.statusCode == 401) {
                  apiError = ApiError.unauthorized();
                } else if (error.response!.statusCode == 502) {
                  apiError = ApiError.serverError();
                } else {
                  apiError = defaultError;
                }
              }
            } else if (error.response!.statusCode == 404) {
              apiError = ApiError.notFound();
            } else if (error.response!.statusCode == 500) {
              apiError = ApiError.serverError();
            } else if (error.response!.statusCode == 401) {
              apiError = ApiError.unauthorized();
            } else if (error.response!.statusCode == 502) {
              apiError = ApiError.serverError();
            } else {
              apiError = defaultError;
            }
            break;
          case DioExceptionType.unknown:
            if (error.error is SocketException) {
              apiError = ApiError.noInternet();
            } else if (error.error is FormatException) {
              apiError = ApiError.formatError();
            } else {
              apiError = ApiError.unknown();
            }
            break;
          case DioExceptionType.cancel:
            apiError = ApiError.cancel();
          default:
            apiError = defaultError;
            break;
        }
        break;
      case FormatException:
        apiError = ApiError.formatError();
        break;
      case String:
        apiError = ApiError.unknown(
          title: defaultError.title,
          message: _exception as String,
        );
        break;
      default:
        apiError = defaultError;
    }
  }

  @override
  String toString() =>
      "Exception Type : ${_exception.runtimeType}\nError : ${_exception.toString()}";
}

