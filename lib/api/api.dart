import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio_smart_retry/dio_smart_retry.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart' as get_;
import 'package:aavak_egs/utils/router_utils.dart';
import 'package:aavak_egs/models/user_model.dart';
import 'package:aavak_egs/services/storage_service/storage.dart';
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
      final res = await dio
          .get(
            endPoint.contains("https") ? endPoint : ApiConst.baseUrl + endPoint,
            queryParameters: queryParams,
            options: Options()..disableRetry = disableRetry,
            cancelToken: cancelToken,
          )
          .catchError((error) => throw ApiException(error));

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
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    try {
      String token = "";
      String? deviceId = (await getDeviceId());

      UserModel? user = await Storage.instance.getUser();
      if (user != null) {
        token = user.authToken ?? "";
      }

      if (token.isNotEmpty) {
        options.headers.addAll({
          "authorization": "Bearer $token",
          "deviceid": deviceId,
          "Accept": "*/*",
        });
      }

      LogsUtils.info(
        "Api Request \n"
        "Method : ${options.method}\n"
        "Url : ${options.baseUrl + options.path}\n"
        "Query Param : ${const JsonEncoder.withIndent(' ').convert(options.queryParameters)}\n"
        "body : ${const JsonEncoder.withIndent(' ').convert(options.data is FormData ? _convertFormDataToMap(options.data) : options.data)}\n"
        "Header : ${const JsonEncoder.withIndent(' ').convert(options.headers)}\n",
        name: "Api",
      );
    } catch (e) {
      LogsUtils.error(
        "Api Error \n"
        "url : ${options.path}\n"
        "request : ${options.data is FormData ? ((options.data as FormData).fields.toList().map((e) => {e.key, e.value}).toString()) : options.data}\n"
        "error : $e\n",
        name: "Api",
      );
    }
    super.onRequest(options, handler);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    LogsUtils.info(
      "Api Response \n"
      "Url : ${response.requestOptions.baseUrl + response.requestOptions.path}\n"
      "data : ${const JsonEncoder.withIndent(' ').convert(response.data)}",
      name: "Api",
    );

    super.onResponse(response, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401) {
      await Storage.instance.deleteAll();
      get_.Get.offAllNamed(RouterUtils.login);
    }

    LogsUtils.error(
      "Api Error \n"
      "url : ${err.requestOptions.path}\n"
      "request : ${err.requestOptions.data is FormData ? ((err.requestOptions.data as FormData).fields.toList().map((e) => {e.key, e.value}).toString()) : err.requestOptions.data}\n"
      "error type : ${err.type.name}\n"
      "error message : ${err.message}\n"
      "error response : ${err.response}\n"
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
