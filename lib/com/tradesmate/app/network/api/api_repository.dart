import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/api_constants.dart';
import 'interceptors/curl_logger_dio_interceptor.dart';
import 'interceptors/dio_interceptor.dart';

class ApiRepository {
  static final ApiRepository _instance = ApiRepository._internal();

  factory ApiRepository() => _instance;

  String? businessName;

  ApiRepository._internal();

  getDioClient({
    required bool clearQueryParams,
    required bool forMediaUpload,
    required String? businessName,
    required Map<String, dynamic>? extraHeaderParams,
  }) {
    Dio dio = Dio();
    dio.options = BaseOptions(
      receiveTimeout: const Duration(milliseconds: 10000),
      connectTimeout: const Duration(milliseconds: 10000),
      followRedirects: true,
      contentType: ApiConstants.contentTypeValue,
    );
    dio.interceptors.clear();
    dio.interceptors.add(
      DioInterceptor(
        businessName: businessName,
        clearQueryParams: clearQueryParams,
        forMediaUpload: forMediaUpload,
        externalHeaderParams: extraHeaderParams,
      ),
    );
    if (kDebugMode) {
      dio.interceptors.add(
        CurlLoggerDioInterceptor(printOnSuccess: true, convertFormData: true),
      );
    }
    return dio;
  }
}
