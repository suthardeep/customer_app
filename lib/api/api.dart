import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as get_;
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/services/storage_service/storage.dart';
import 'package:aavak_egs/services/auth_service.dart';
import 'package:aavak_egs/utils/extension.dart';
import 'package:aavak_egs/utils/functions.dart';
import 'package:aavak_egs/utils/logs_utils.dart';

import 'api_const.dart';
import 'api_res.dart';
import 'exception.dart';

class NetworkCheck {
  static Future<bool> isOffline() async {
    try {
      final result = await InternetAddress.lookup('example.com');
      return !(result.isNotEmpty && result[0].rawAddress.isNotEmpty);
    } on SocketException catch (_) {
      return true;
    }
  }
}

class Api {
  Api.__(Dio d) {
    dio = d;
    dio.interceptors.add(
      RetryInterceptor(
        dio: dio,
        logPrint: LogsUtils.error, // specify log function (optional)
        retries: 0, // retry count (optional)
        retryDelays: const [
          // set delays between retries (optional)
          // Duration(seconds: 1), // wait 1 sec before first retry
          // Duration(seconds: 2), // wait 2 sec before second retry
          // Duration(seconds: 3), // wait 3 sec before third retry
        ],
      ),
    );
  }

  static Api? _client;

  static Api get client {
    return _client ??= Api.__(
      Dio(
        BaseOptions(
          connectTimeout: const Duration(minutes: 1),
          receiveTimeout: const Duration(minutes: 1),
          // baseUrl: ApiConst.url,
          headers: {"Content-Type": "application/json"},
        ),
      )..interceptors.add(_MyInterceptor()),
    );
  }

  late Dio dio;

  /// Attempt to refresh auth token using refresh-token endpoint.
  /// Returns true if refresh succeeded and saved tokens, false otherwise.
  Future<bool> refreshAuthToken() async {
    try {
      final refreshToken = await AuthService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) return false;

      final deviceId = await getDeviceId();

      // Use a fresh Dio instance to avoid interceptor recursion.
      final rawDio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
          headers: {"Content-Type": "application/json"},
        ),
      );

      final endpoint = ApiConst.baseUrl + ApiConst.refreshToken;
      final body = jsonEncode({
        'refreshToken': refreshToken,
        'deviceId': deviceId,
        'fcmToken': '',
      });

      final resp = await rawDio.post(endpoint, data: body);
      final status = resp.statusCode ?? 0;
      if (status >= 200 && status < 300) {
        final responseData = resp.data is String ? jsonDecode(resp.data) : resp.data;
        // responseData may be {statusCode:200, data:{...}}
        Map<String, dynamic>? payload;
        if (responseData is Map<String, dynamic>) {
          payload = responseData['data'] is Map<String, dynamic>
              ? responseData['data'] as Map<String, dynamic>
              : responseData;
        }

        if (payload != null) {
          final access = (payload['accessToken'] ?? payload['access_token']) as String?;
          final refresh =
              (payload['refreshToken'] ?? payload['refresh_token']) as String?;
          if (access != null && refresh != null) {
            final existingHashToken = await AuthService.getHashToken();
            await AuthService.saveTokens(
              accessToken: access,
              refreshToken: refresh,
              hashToken: existingHashToken ?? '',
            );
            LogsUtils.info('Auth token refreshed successfully', name: 'Api');
            return true;
          }
        }
      }
    } catch (e, s) {
      LogsUtils.error(
        'Error refreshing auth token: $e',
        error: e,
        stackTrace: s,
        name: 'Api',
      );
    }
    return false;
  }

  Future<ApiRes<T>> get<T>({
    Map<String, dynamic> queryParams = const {},
    required String endPoint,
    bool cacheRes = true,
    bool fromCache = false,
    bool fetchLatest = true,
    bool pagination = false,
    bool directAssign = false,
    bool disableRetry = true,
    ValueChanged<ApiRes<T>>? getCacheData,
    CancelToken? cancelToken,
  }) async {
    String? cacheData;
    fetchLatest = !(await NetworkCheck.isOffline());
    try {
      if (getCacheData != null) {
        cacheData = await Storage.instance.getApiRes(
          endpoint: endPoint,
          param: queryParams,
        );

        if (cacheData != null) {
          getCacheData(
            await ApiRes.parseJasonInDifferentThread<T>(
              jsonDecode(cacheData),
              directAssign: directAssign,
            ),
          );
          LogsUtils.debug("Cache data is available", name: endPoint);
        }
      }
    } catch (e) {
      LogsUtils.error("Error on get cache data ====> ${e.toString()}", name: "Api");
    }

    if (!fetchLatest && cacheData != null) {
      return await ApiRes.parseJasonInDifferentThread<T>(
        jsonDecode(cacheData),
        directAssign: directAssign,
        pagination: pagination,
        cacheAvailable: true,
      );
    } else {
      Response res;
      try {
        res = await dio.get(
          endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
          queryParameters: queryParams,
          options: Options()..disableRetry = disableRetry,
          cancelToken: cancelToken,
        );
      } catch (e) {
        // If server returned a response (like 400/401), try to parse and return it as ApiRes
        if (e is DioException && e.response != null) {
          try {
            final body = e.response!.data is String
                ? jsonDecode(e.response!.data)
                : e.response!.data;
            return await ApiRes.parseJasonInDifferentThread<T>(
              body,
              directAssign: directAssign,
              pagination: pagination,
            );
          } catch (_) {
            // fallthrough to wrap original error
          }
        }
        throw ApiException(e);
      }

      /// Cache response if status code is 200
      try {
        if (res.statusCode == 200 && cacheRes) {
          await Storage.instance.saveApiRes(
            endpoint: endPoint,
            value: res.data is String ? res.data : jsonEncode(res.data),
            param: queryParams,
          );
          LogsUtils.debug("Data is cached", name: endPoint);
        }
      } catch (e) {
        LogsUtils.error(
          "Error on cache data.\nError:${e.toString()}",
          name: "Api $endPoint",
        );
      }

      return ApiRes.parseJasonInDifferentThread<T>(
        res.data is String ? jsonDecode(res.data) : res.data,
        directAssign: directAssign,
        pagination: pagination,
      );
    }
  }

  Future<ApiRes<T>> post<T>({
    Map<String, dynamic> requestBody = const {},
    Map<String, dynamic> queryParam = const {},
    bool cacheRes = true,
    required String endPoint,
    bool pagination = false,
    bool fetchLatest = true,
    bool formData = true,
    bool encodeJsonData = true,
    bool directAssign = false,
    CancelToken? cancelToken,
    bool disableRetry = true,
    ValueChanged<ApiRes<T>>? getCacheData,
    bool onlyString = false,
  }) async {
    String? cacheData;
    fetchLatest = !(await NetworkCheck.isOffline());
    try {
      if (getCacheData != null) {
        cacheData = await Storage.instance.getApiRes(
          endpoint: endPoint,
          param: requestBody,
        );
        if (cacheData != null) {
          getCacheData(
            await ApiRes.parseJasonInDifferentThread<T>(
              jsonDecode(cacheData),
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
              cacheAvailable: true,
            ),
          );
          LogsUtils.debug("Cache data is available", name: endPoint);
        }
      }
    } catch (e) {
      LogsUtils.error("Error on get cache data ====> ${e.toString()}", name: "Api");
    }

    if (!fetchLatest && cacheData != null) {
      return await ApiRes.parseJasonInDifferentThread<T>(
        jsonDecode(cacheData),
        directAssign: directAssign,
        pagination: pagination,
        onlyString: onlyString,
        cacheAvailable: true,
      );
    } else {
      try {
        final res = await dio.post(
          cancelToken: cancelToken,
          endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
          data: encodeJsonData
              ? jsonEncode(requestBody)
              : formData
              ? FormData.fromMap(requestBody)
              : requestBody,
          queryParameters: queryParam,
          options: Options()..disableRetry = disableRetry,
        );

        /// Cache response if status code is 200
        try {
          if (res.statusCode == 200 && cacheRes) {
            await Storage.instance.saveApiRes(
              endpoint: endPoint,
              value: jsonEncode(res.data),
              param: requestBody,
            );
            LogsUtils.debug("Data is cached", name: endPoint);
          }
        } catch (e) {
          LogsUtils.error("Error on cache data.\nError:${e.toString()}", name: "Api");
        }

        return ApiRes.parseJasonInDifferentThread<T>(
          res.data,
          pagination: pagination,
          directAssign: directAssign,
          onlyString: onlyString,
          cacheAvailable: cacheData != null,
        );
      } catch (e) {
        if (e is DioException && e.response != null) {
          try {
            final body = e.response!.data is String
                ? jsonDecode(e.response!.data)
                : e.response!.data;
            return await ApiRes.parseJasonInDifferentThread<T>(
              body,
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
            );
          } catch (_) {
            // ignore parse error and continue
          }
        }

        if (cacheData != null) {
          return ApiRes.parseJasonInDifferentThread<T>(
            jsonDecode(cacheData),
            directAssign: directAssign,
            onlyString: onlyString,
            cacheAvailable: true,
          );
        } else {
          throw ApiException(e);
        }
      }
    }
  }

  Future<ApiRes<T>> put<T>({
    Map<String, dynamic> requestBody = const {},
    Map<String, dynamic> queryParam = const {},
    bool cacheRes = true,
    required String endPoint,
    bool pagination = false,
    bool fetchLatest = true,
    bool formData = true,
    bool encodeJsonData = true,
    bool directAssign = false,
    CancelToken? cancelToken,
    bool disableRetry = true,
    ValueChanged<ApiRes<T>>? getCacheData,
    bool onlyString = false,
  }) async {
    String? cacheData;
    fetchLatest = !(await NetworkCheck.isOffline());

    try {
      if (getCacheData != null) {
        cacheData = await Storage.instance.getApiRes(
          endpoint: endPoint,
          param: requestBody,
        );
        if (cacheData != null) {
          getCacheData(
            await ApiRes.parseJasonInDifferentThread<T>(
              jsonDecode(cacheData),
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
              cacheAvailable: true,
            ),
          );
          LogsUtils.debug("Cache data is available", name: endPoint);
        }
      }
    } catch (e) {
      LogsUtils.error("Error on get cache data ====> ${e.toString()}", name: "Api");
    }

    if (!fetchLatest && cacheData != null) {
      return await ApiRes.parseJasonInDifferentThread<T>(
        jsonDecode(cacheData),
        directAssign: directAssign,
        pagination: pagination,
        onlyString: onlyString,
        cacheAvailable: true,
      );
    } else {
      try {
        final res = await dio.put(
          cancelToken: cancelToken,
          endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
          data: encodeJsonData
              ? jsonEncode(requestBody)
              : formData
              ? FormData.fromMap(requestBody)
              : requestBody,
          queryParameters: queryParam,
          options: Options()..disableRetry = disableRetry,
        );

        /// Cache response if status code is 200
        try {
          if (res.statusCode == 200 && cacheRes) {
            await Storage.instance.saveApiRes(
              endpoint: endPoint,
              value: jsonEncode(res.data),
              param: requestBody,
            );
            LogsUtils.debug("Data is cached", name: endPoint);
          }
        } catch (e) {
          LogsUtils.error("Error on cache data.\nError:${e.toString()}", name: "Api");
        }

        return ApiRes.parseJasonInDifferentThread<T>(
          res.data,
          pagination: pagination,
          directAssign: directAssign,
          onlyString: onlyString,
          cacheAvailable: cacheData != null,
        );
      } catch (e) {
        if (e is DioException && e.response != null) {
          try {
            final body = e.response!.data is String
                ? jsonDecode(e.response!.data)
                : e.response!.data;
            return await ApiRes.parseJasonInDifferentThread<T>(
              body,
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
            );
          } catch (_) {}
        }

        if (cacheData != null) {
          return ApiRes.parseJasonInDifferentThread<T>(
            jsonDecode(cacheData),
            directAssign: directAssign,
            onlyString: onlyString,
            cacheAvailable: true,
          );
        } else {
          throw ApiException(e);
        }
      }
    }
  }

  Future<ApiRes<T>> patch<T>({
    Map<String, dynamic> requestBody = const {},
    Map<String, dynamic> queryParam = const {},
    bool cacheRes = true,
    required String endPoint,
    bool pagination = false,
    bool fetchLatest = true,
    bool formData = true,
    bool encodeJsonData = true,
    bool directAssign = false,
    CancelToken? cancelToken,
    bool disableRetry = true,
    ValueChanged<ApiRes<T>>? getCacheData,
    bool onlyString = false,
  }) async {
    String? cacheData;
    fetchLatest = !(await NetworkCheck.isOffline());

    try {
      if (getCacheData != null) {
        cacheData = await Storage.instance.getApiRes(
          endpoint: endPoint,
          param: requestBody,
        );
        if (cacheData != null) {
          getCacheData(
            await ApiRes.parseJasonInDifferentThread<T>(
              jsonDecode(cacheData),
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
              cacheAvailable: true,
            ),
          );
          LogsUtils.debug("Cache data is available", name: endPoint);
        }
      }
    } catch (e) {
      LogsUtils.error("Error on get cache data ====> ${e.toString()}", name: "Api");
    }

    if (!fetchLatest && cacheData != null) {
      return await ApiRes.parseJasonInDifferentThread<T>(
        jsonDecode(cacheData),
        directAssign: directAssign,
        pagination: pagination,
        onlyString: onlyString,
        cacheAvailable: true,
      );
    } else {
      try {
        final res = await dio.patch(
          cancelToken: cancelToken,
          endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
          data: encodeJsonData
              ? jsonEncode(requestBody)
              : formData
              ? FormData.fromMap(requestBody)
              : requestBody,
          queryParameters: queryParam,
          options: Options()..disableRetry = disableRetry,
        );

        /// Cache response if status code is 200
        try {
          if (res.statusCode == 200 && cacheRes) {
            await Storage.instance.saveApiRes(
              endpoint: endPoint,
              value: jsonEncode(res.data),
              param: requestBody,
            );
            LogsUtils.debug("Data is cached", name: endPoint);
          }
        } catch (e) {
          LogsUtils.error("Error on cache data.\nError:${e.toString()}", name: "Api");
        }

        return ApiRes.parseJasonInDifferentThread<T>(
          res.data,
          pagination: pagination,
          directAssign: directAssign,
          onlyString: onlyString,
          cacheAvailable: cacheData != null,
        );
      } catch (e) {
        if (e is DioException && e.response != null) {
          try {
            final body = e.response!.data is String
                ? jsonDecode(e.response!.data)
                : e.response!.data;
            return await ApiRes.parseJasonInDifferentThread<T>(
              body,
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
            );
          } catch (_) {}
        }

        if (cacheData != null) {
          return ApiRes.parseJasonInDifferentThread<T>(
            jsonDecode(cacheData),
            directAssign: directAssign,
            onlyString: onlyString,
            cacheAvailable: true,
          );
        } else {
          throw ApiException(e);
        }
      }
    }
  }

  Future<ApiRes<T>> delete<T>({
    Map<String, dynamic> requestBody = const {},
    Map<String, dynamic> queryParam = const {},
    bool cacheRes = true,
    required String endPoint,
    bool pagination = false,
    bool fetchLatest = true,
    bool formData = true,
    bool encodeJsonData = true,
    bool directAssign = false,
    CancelToken? cancelToken,
    bool disableRetry = true,
    ValueChanged<ApiRes<T>>? getCacheData,
    bool onlyString = false,
  }) async {
    String? cacheData;

    try {
      if (getCacheData != null) {
        cacheData = await Storage.instance.getApiRes(
          endpoint: endPoint,
          param: requestBody,
        );
        if (cacheData != null) {
          getCacheData(
            await ApiRes.parseJasonInDifferentThread<T>(
              jsonDecode(cacheData),
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
              cacheAvailable: true,
            ),
          );
          LogsUtils.debug("Cache data is available", name: endPoint);
        }
      }
    } catch (e) {
      LogsUtils.error("Error on get cache data ====> ${e.toString()}", name: "Api");
    }

    if (!fetchLatest && cacheData != null) {
      return await ApiRes.parseJasonInDifferentThread<T>(
        jsonDecode(cacheData),
        directAssign: directAssign,
        pagination: pagination,
        onlyString: onlyString,
        cacheAvailable: true,
      );
    } else {
      try {
        final res = await dio.delete(
          cancelToken: cancelToken,
          endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
          data: encodeJsonData
              ? jsonEncode(requestBody)
              : formData
              ? FormData.fromMap(requestBody)
              : requestBody,
          queryParameters: queryParam,
          options: Options()..disableRetry = disableRetry,
        );

        /// Cache response if status code is 200
        try {
          if (res.statusCode == 200 && cacheRes) {
            await Storage.instance.saveApiRes(
              endpoint: endPoint,
              value: jsonEncode(res.data),
              param: requestBody,
            );
            LogsUtils.debug("Data is cached", name: endPoint);
          }
        } catch (e) {
          LogsUtils.error("Error on cache data.\nError:${e.toString()}", name: "Api");
        }

        return ApiRes.parseJasonInDifferentThread<T>(
          res.data,
          pagination: pagination,
          directAssign: directAssign,
          onlyString: onlyString,
          cacheAvailable: cacheData != null,
        );
      } catch (e) {
        if (e is DioException && e.response != null) {
          try {
            final body = e.response!.data is String
                ? jsonDecode(e.response!.data)
                : e.response!.data;
            return await ApiRes.parseJasonInDifferentThread<T>(
              body,
              directAssign: directAssign,
              pagination: pagination,
              onlyString: onlyString,
            );
          } catch (_) {}
        }

        if (cacheData != null) {
          return ApiRes.parseJasonInDifferentThread<T>(
            jsonDecode(cacheData),
            directAssign: directAssign,
            onlyString: onlyString,
            cacheAvailable: true,
          );
        } else {
          throw ApiException(e);
        }
      }
    }
  }

  Future<ApiRes<T>> multipart<T>({
    required Map<String, dynamic> requestBody,
    Map<String, dynamic> files = const {},
    required String endPoint,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
    CancelToken? cancelToken,
    bool? onlyString,
  }) async {
    final FormData formData = FormData.fromMap(requestBody);

    if (files.isNotEmpty) {
      files.forEach((key, value) {
        if (value is List<File>) {
          formData.files.addAll(
            List.generate(value.length, (index) {
              final f = value[index];
              return MapEntry(
                "$key[$index]",
                MultipartFile.fromFileSync(f.path, filename: f.filename),
              );
            }).toList(),
          );
        } else if (value is File) {
          formData.files.add(
            MapEntry(
              key,
              MultipartFile.fromFileSync(value.path, filename: value.filename),
            ),
          );
        }
      });
    }

    final res = await dio
        .post(
          endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
          data: formData,
          options: Options(receiveTimeout: Duration(minutes: 1)),
          cancelToken: cancelToken,
          onSendProgress: onSendProgress,
          onReceiveProgress: onReceiveProgress,
        )
        .catchError((error) => throw ApiException(error));

    return ApiRes.parseJasonInDifferentThread<T>(res.data, onlyString: onlyString);
  }
}

class _MyInterceptor extends Interceptor {
  // List of sensitive fields to redact from logs
  static const List<String> _sensitiveFields = [
    'fullName',
    'phone',
    'email',
    'access_token',
    'accessToken',
    'refresh_token',
    'refreshToken',
    'hashToken',
    'fcmToken',
    'authorization',
    'Authorization',
    'deviceid',
    'deviceId',
    'otp',
    'password',
    'token',
    'referralCode',
    'referredByCode',
  ];

  /// Redacts sensitive information from a map recursively
  static dynamic _redactSensitiveData(dynamic data) {
    if (data is Map) {
      final redacted = <String, dynamic>{};
      data.forEach((key, value) {
        final keyStr = key.toString().toLowerCase();
        final shouldRedact = _sensitiveFields.any(
          (field) => keyStr.contains(field.toLowerCase()),
        );

        if (shouldRedact) {
          if (value is String && value.isNotEmpty) {
            // Redact tokens and sensitive strings
            if (value.length > 20) {
              redacted[key] =
                  '${value.substring(0, 8)}...${value.substring(value.length - 4)} [REDACTED]';
            } else {
              redacted[key] = '[REDACTED]';
            }
          } else {
            redacted[key] = '[REDACTED]';
          }
        } else if (value is Map || value is List) {
          redacted[key] = _redactSensitiveData(value);
        } else {
          redacted[key] = value;
        }
      });
      return redacted;
    } else if (data is List) {
      return data.map((item) => _redactSensitiveData(item)).toList();
    }
    return data;
  }

  /// Redacts sensitive headers (like Authorization token)
  static Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    final redacted = Map<String, dynamic>.from(headers);
    if (redacted.containsKey('Authorization')) {
      final authValue = redacted['Authorization']?.toString() ?? '';
      if (authValue.startsWith('Bearer ')) {
        final token = authValue.substring(7);
        if (token.length > 20) {
          redacted['Authorization'] =
              'Bearer ${token.substring(0, 8)}...${token.substring(token.length - 4)} [REDACTED]';
        } else {
          redacted['Authorization'] = 'Bearer [REDACTED]';
        }
      } else {
        redacted['Authorization'] = '[REDACTED]';
      }
    }
    return redacted;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      String token = "";
      String? deviceId = (await getDeviceId());
      try {
        final at = await AuthService.getAccessToken();
        if (at != null && at.isNotEmpty) token = at;
      } catch (_) {
        // fallback to reading user object if needed
        final user = await Storage.instance.getUser();
        if (user != null) token = user.authToken ?? "";
      }

      if (token.isNotEmpty) {
        options.headers.addAll({
          "Authorization": "Bearer $token",
          "deviceid": deviceId,
          "Accept": "*/*",
        });
      }

      // Redact sensitive data from request body and headers
      final redactedBody = options.data is FormData
          ? _convertFormDataToMap(options.data)
          : _redactSensitiveData(options.data);
      final redactedHeaders = _redactHeaders(options.headers);

      LogsUtils.info(
        "Api Request \n"
        "Method : ${options.method}\n"
        "Url : ${options.baseUrl + options.path}\n"
        "Query Param : ${const JsonEncoder.withIndent(' ').convert(options.queryParameters)}\n"
        "body : ${const JsonEncoder.withIndent(' ').convert(redactedBody)}\n"
        "Header : ${const JsonEncoder.withIndent(' ').convert(redactedHeaders)}\n",
        name: "Api",
      );
    } catch (e) {
      // Redact sensitive data from error request
      final redactedErrorData = options.data is FormData
          ? _convertFormDataToMap(options.data)
          : _redactSensitiveData(options.data);

      LogsUtils.error(
        "Api Error \n"
        "url : ${options.path}\n"
        "request : ${const JsonEncoder.withIndent(' ').convert(redactedErrorData)}\n"
        "error : $e\n",
        name: "Api",
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    LogsUtils.debug("_MyInterceptor.onResponse - entered", name: "Api");

    // Redact sensitive data from response
    final redactedData = _redactSensitiveData(response.data);

    LogsUtils.info(
      "Api Response \n"
      "Url : ${response.requestOptions.baseUrl + response.requestOptions.path}\n"
      "statusCode : ${response.statusCode}\n"
      "data : ${const JsonEncoder.withIndent(' ').convert(redactedData)}",
      name: "Api",
    );

    // If response status is not successful, forward as an error to trigger onError
    final status = response.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      LogsUtils.debug("Non-2xx response, rejecting to trigger onError", name: "Api");
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          error: 'HTTP ${response.statusCode}',
          type: DioExceptionType.badResponse,
        ),
      );
      return;
    }

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    LogsUtils.debug("_MyInterceptor.onError - entered", name: "Api");
    final status = err.response?.statusCode ?? 0;
    if (status == 401) {
      // If this request has already been retried, do not loop — force logout
      final alreadyRetried = err.requestOptions.extra['retry'] == true;
      if (!alreadyRetried) {
        LogsUtils.info('401 received — attempting token refresh', name: 'Api');
        final refreshed = await Api.client.refreshAuthToken();
        if (refreshed) {
          try {
            // mark as retried to avoid infinite loops
            err.requestOptions.extra['retry'] = true;
            final response = await Api.client.dio.fetch(err.requestOptions);
            handler.resolve(response);
            return;
          } catch (e) {
            LogsUtils.error('Retry after refresh failed: $e', name: 'Api');
            // fall through to logout
          }
        }
      }

      await AuthService.logout();
      get_.Get.offAllNamed(RouterUtils.login);
    }

    // Redact sensitive data from error request
    final redactedErrorData = err.requestOptions.data is FormData
        ? _convertFormDataToMap(err.requestOptions.data)
        : _redactSensitiveData(err.requestOptions.data);

    // Redact sensitive data from error response if present
    dynamic redactedErrorResponse;
    if (err.response?.data != null) {
      redactedErrorResponse = _redactSensitiveData(err.response!.data);
    } else {
      redactedErrorResponse = err.response;
    }

    LogsUtils.error(
      "Api Error \n"
      "url : ${err.requestOptions.path}\n"
      "request : ${const JsonEncoder.withIndent(' ').convert(redactedErrorData)}\n"
      "error type : ${err.type.name}\n"
      "error message : ${err.message}\n"
      "error response : ${redactedErrorResponse}\n"
      "error : ${err.error}\n",
      name: "Api",
    );

    super.onError(err, handler);
  }

  Map<String, dynamic> _convertFormDataToMap(FormData formData) {
    final map = <String, dynamic>{};
    for (var e in formData.fields) {
      map.addAll({e.key: e.value});
    }
    for (var e in formData.files) {
      map.addAll({e.key: e.value.filename ?? ""});
    }
    return map;
  }
}
