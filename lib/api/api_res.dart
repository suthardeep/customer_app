import 'dart:isolate';

import 'package:get/get.dart';

import '../utils/logs_utils.dart';
import 'api_const.dart';
import 'api_error.dart';
import 'enums.dart';
import 'exception.dart';

/// Pagination metadata class
class PaginationMeta {
  final int currentPage;
  final int pageSize;
  final int currentRows;
  final int totalRows;
  final int totalPages;
  final bool hasPrevPage;
  final bool hasNextPage;

  PaginationMeta({
    required this.currentPage,
    required this.pageSize,
    required this.currentRows,
    required this.totalRows,
    required this.totalPages,
    required this.hasPrevPage,
    required this.hasNextPage,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      currentPage: json['currentPage'] ?? 1,
      pageSize: json['pageSize'] ?? 10,
      currentRows: json['currentRows'] ?? 0,
      totalRows: json['totalRows'] ?? 0,
      totalPages: json['totalPages'] ?? 1,
      hasPrevPage: json['hasPrevPage'] ?? false,
      hasNextPage: json['hasNextPage'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentPage': currentPage,
      'pageSize': pageSize,
      'currentRows': currentRows,
      'totalRows': totalRows,
      'totalPages': totalPages,
      'hasPrevPage': hasPrevPage,
      'hasNextPage': hasNextPage,
    };
  }
}

class ApiRes<T> {
  ApiStatus status = ApiStatus.loading;
  String message = "";
  late T data;
  ApiError error = ApiError.unknown();

  int currentPage = 0;
  int lastPage = 1;
  int totalCount = 5;
  String imageUrl = "";

  PaginationMeta? paginationMeta;

  /// 0 -> 1;
  RxDouble progress = RxDouble(0);

  /// External use
  bool cacheAvailable = false;

  ApiRes.copy({
    this.status = ApiStatus.none,
    this.message = "",
    dynamic d,
    this.cacheAvailable = false,
    ApiError? error,
    PaginationMeta? paginationMeta,
  }) {
    this.error = error ?? ApiError.unknown();
    try {
      if (d != null) this.data = d;
      if (paginationMeta != null) this.paginationMeta = paginationMeta;
    } catch (e) {
      LogsUtils.error(
        "Error on set Type data\nType : ${T.runtimeType}\nError : ${e.toString()}",
        name: "ApiRes Copy",
      );
    }
  }

  static Future<ApiRes<T>> parseJasonInDifferentThread<T>(dynamic json,
      {bool pagination = false,
      directAssign = false,
      onlyString = false,
      bool cacheAvailable = false}) async {
    final bool success = (json["statusCode"] == 201 || json["statusCode"] == 200);
    final message = json["message"] ?? "";
    var responseData = json["data"];
    if (responseData is Map && responseData.containsKey("data") && !directAssign) {
      responseData = responseData["data"];
    } else {
      responseData = responseData;
    }
    final paginationMeta =
        json["meta"] != null || (json['data'] is Map && json['data']['meta'] != null)
            ? PaginationMeta.fromJson(json["meta"] ?? json['data']['meta'])
            : null;

    if (success) {
      if (T == dynamic) {
        return ApiRes<T>.copy(
            status: ApiStatus.success,
            message: message,
            cacheAvailable: cacheAvailable,
            paginationMeta: paginationMeta,
            d: responseData ?? json ?? {});
      } else if ((responseData is List<dynamic>) && responseData.isEmpty && !pagination) {
        return ApiRes<T>.empty();
      } else {
        return ApiRes<T>.copy(
          status: ApiStatus.success,
          message: message,
          cacheAvailable: cacheAvailable,
          d: await _parseJson<T>(
            responseData: responseData ?? json,
            message: message,
          ),
          paginationMeta: paginationMeta,
        );
      }
    } else if (message.isNotEmpty) {
      return ApiRes<T>.copy(
        status: ApiStatus.error,
        message: message,
        d: await _parseJson<T>(
          responseData: responseData ?? json,
          message: message,
        ),
        cacheAvailable: cacheAvailable,
        error: ApiError.unknown(
          title: "Error",
          message: message,
        ),
        paginationMeta: paginationMeta,
      );
    } else {
      return ApiRes.error(ApiError.unknown());
    }
  }

  static Future<T> _parseJson<T>({
    required dynamic responseData,
    required String message,
  }) async {
    try {
      final res = await Isolate.run<T>(() => _parsingModelInDifferentThread(
          {"data": responseData, "type": T.runtimeType, "decoders": ApiConst.decoders}));
      return res;
    } catch (e, stack) {
      LogsUtils.error(
          "Error on parsing \n Error : ${e.toString()}\n Stack : ${stack.toString()}");
      throw ApiException("Data Parsing Error", apiError: ApiError.unknown());
    }
  }

  static Future<T> _parsingModelInDifferentThread<T>(Map<String, dynamic> param) async {
    if (param["decoders"].containsKey(T)) {
      return param["decoders"][T]!(param["data"]);
    } else {
      return Future.error(
          "Your mention type ${T.toString()} is not in our decoders. Please add model object in api client decoders list");
    }
  }

  /// Screens status management
  ApiRes.loading() {
    status = ApiStatus.loading;
  }

  ApiRes.error(this.error) {
    status = ApiStatus.error;
  }

  ApiRes.data(T d) {
    status = ApiStatus.success;
    data = d;
  }

  ApiRes.empty() {
    status = ApiStatus.empty;
    data = ApiConst.decoders[T]!([]);
  }

  ApiRes.none() {
    status = ApiStatus.none;
  }
}

