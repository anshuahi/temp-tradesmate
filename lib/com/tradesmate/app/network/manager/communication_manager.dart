import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../base/api/model/base_response.dart';
import '../../base/api/model/result_state.dart';
import '../../preference/preference_manager.dart';
import '../../utils/utils.dart';
import '../api/api_helper.dart';
import '../api/api_repository.dart';
import '../api/api_service_type.dart';
import '../constants/api_constants.dart';
import '../constants/error_code_constants.dart';

enum RequestType { get, post, delete, put }

class CommunicationManager {
  final PreferenceManager _preferenceManager;

  CommunicationManager({required PreferenceManager preferenceManager})
    : _preferenceManager = preferenceManager;

  Future<ResultState> callApiInterface(
    String apiEndPoint, {
    bool isEpubData = false,
    bool isEbookPdf = false,
    bool isQuiz = false,
    bool isQuizSubmit = false,
    ApiServiceType serviceType = ApiServiceType.base,
    RequestType requestType = RequestType.get,
    Map<String, dynamic>? queryParams,
    params,
    bool? isFormEncoded,
    bool isFormData = false,
    CancelToken? cancelToken,
    bool clearQueryParams = false,
    Map<String, dynamic>? extraHeaderParams,
  }) async {
    try {
      bool connected = await isConnected();

      if (connected) {
        // LogManager.appLog(
        //     'CommunicationManager>> Internet is Connected>> $connected');
        return _callInterface(
          apiEndPoint,
          serviceType: serviceType,
          requestType: requestType,
          queryParams: queryParams,
          params: params,
          isFormEncoded: isFormEncoded ?? false,
          isFormData: isFormData,
          cancelToken: cancelToken,
          clearQueryParams: clearQueryParams,
          extraHeaderParams: extraHeaderParams,
        );
      } else {
        // LogManager.appLog(
        //   'CommunicationManager>> Internet connection failed>>',
        // );
        return ErrorResultState(
          errorCode: ErrorCodeConstants.statusNoInternet,
          message: ApiConstants.noInternetMessage,
        );
      }
    } catch (exception) {
      // LogManager.appLog(
      //   'CommunicationManager>> Internet connection Exception>> $exception',
      // );
      return ErrorResultState(
        errorCode: ErrorCodeConstants.statusNoInternet,
        message: ApiConstants.noInternetMessage,
      );
    }
  }

  Future<ResultState> _callInterface(
    String apiEndPoint, {
    ApiServiceType serviceType = ApiServiceType.base,
    RequestType requestType = RequestType.get,
    Map<String, dynamic>? queryParams,
    params,
    bool isFormEncoded = false,
    bool isFormData = false,
    CancelToken? cancelToken,
    bool clearQueryParams = false,
    Map<String, dynamic>? extraHeaderParams,
  }) async {
    Response? response;
    BaseResponse? baseResponse;
    try {
      Dio dioClient = ApiRepository().getDioClient(
        clearQueryParams: clearQueryParams,
        forMediaUpload: false,
        businessName: null,
        extraHeaderParams: extraHeaderParams,
      );
      if (clearQueryParams) {
        dioClient.options.queryParameters.clear();
      }

      dioClient.options.baseUrl = ApiHelper.getBaseUrl(serviceType);
      dioClient.options.connectTimeout = const Duration(milliseconds: 120000);
      dioClient.options.receiveTimeout = const Duration(milliseconds: 120000);
      if (isFormEncoded) {
        dioClient.options.contentType = ApiConstants.contentEncodedTypeValue;
      } else if (isFormData) {
        dioClient.options.connectTimeout = const Duration(milliseconds: 60000);
        dioClient.options.receiveTimeout = const Duration(milliseconds: 60000);
        dioClient.options.contentType = ApiConstants.multipartTypeValue;
      } else {
        dioClient.options.responseType = ResponseType.json;
        dioClient.options.contentType = ApiConstants.contentTypeValue;
      }

      switch (requestType) {
        case RequestType.get:
          response = await dioClient.get(
            apiEndPoint,
            queryParameters: queryParams,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.post:
          response = await dioClient.post(
            apiEndPoint,
            queryParameters: clearQueryParams ? null : queryParams,
            // queryParameters: queryParams,
            data: params,
            cancelToken: cancelToken,
          );
          break;
        case RequestType.put:
          response = await dioClient.put(
            apiEndPoint,
            queryParameters: queryParams,
            data: jsonEncode(params),
            cancelToken: cancelToken,
          );
          break;
        case RequestType.delete:
          response = await dioClient.delete(
            apiEndPoint,
            queryParameters: queryParams,
            data: params,
            cancelToken: cancelToken,
          );
          break;
      }

      if (response.statusCode == ErrorCodeConstants.statusSuccess ||
          response.statusCode == ErrorCodeConstants.statusUpdated ||
          response.statusCode == ErrorCodeConstants.statusCreated) {
        // LogManager.appLog('CommunicationManager>> success');

        baseResponse = BaseResponse.fromJson(response.data);
        if (baseResponse.success == true) {
          return SuccessResultState(
            data: baseResponse.data,
            message: baseResponse.message,
            extraData: baseResponse.extraData,
          );
        } else {
          return ErrorResultState(
            message: baseResponse.message,
            errorCode: response.statusCode ?? ErrorCodeConstants.defaultError,
          );
        }
      } else {
        baseResponse = BaseResponse.fromJson(response.data);
        if (_preferenceManager.isLoggedIn() &&
            response.statusCode == ErrorCodeConstants.statusUnauthorised) {
          //checkIfUnauthorizedAndShowDialog();
          return ErrorResultState(
            message: '',
            errorCode: ErrorCodeConstants.defaultError,
          );
        } else {
          return ErrorResultState(
            message: baseResponse.message,
            errorCode: response.statusCode ?? ErrorCodeConstants.defaultError,
          );
        }
      }
    } catch (exception) {
      return ErrorResultState(
        message: ApiConstants.failedMessage,
        errorCode: ErrorCodeConstants.defaultError,
      );
    }
  }
}
