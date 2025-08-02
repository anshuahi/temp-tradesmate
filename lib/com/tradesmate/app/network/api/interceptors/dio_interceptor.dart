import 'package:dio/dio.dart';

import '../../../../../../main.dart';
import '../../../preference/preference_manager.dart';

class DioInterceptor implements Interceptor {
  final bool clearQueryParams;
  final bool forMediaUpload;
  final String? businessName;
  PreferenceManager preferenceManager = getItInstance<PreferenceManager>();
  final Map<String, dynamic>? externalHeaderParams;

  DioInterceptor({
    required this.clearQueryParams,
    required this.forMediaUpload,
    required this.businessName,
    this.externalHeaderParams,
  });

  @override
  void onError(DioError err, ErrorInterceptorHandler handler) {
    String response =
        '<<--METHOD-->>==${err.requestOptions.method}\n'
        '<<--ERROR-->>==${err.error}\n'
        '<<--BASE_URL-->>==${err.requestOptions.baseUrl}\n'
        '<<--END_POINT-->>==${err.requestOptions.path}\n'
        '<<--HEADERS-->>==${err.requestOptions.headers}\n'
        '<<--QUERY_PARAMETERS-->>==${err.requestOptions.queryParameters}\n'
        '<<--DATA_PARAMETERS-->>==${err.requestOptions.data}\n'
        '<<--RESPONSE_DATA-->>==${err.response?.data ?? ''}\n';

    var customKey = <String, dynamic>{"error_state": "api_failure"};
    var customError =
        '<<--ERROR-->>==${err.error}\n'
        '<<--BASE_URL-->>==${err.requestOptions.baseUrl}\n'
        '<<--END_POINT-->>==${err.requestOptions.path}\n';

    // if (!GlobalConfig.allowEnvChange) {
    //   // FirebaseCrashlyticsManager.recordCrashWithKeys(
    //   //   customKey,
    //   //   customError,
    //   //   StackTrace.current,
    //   );
    // } else {
    //
    // }
    // LogManager.appLog(response, logType: LogType.error);
    handler.next(err);
  }

  Map<String, dynamic> _appendData() {
    Map<String, dynamic> returnMap = {
      'token': preferenceManager.getAdminToken(),
      'jwt-token': "${preferenceManager.getApiToken()}",
      'business-name': businessName ?? "StudyIq",
      'authorization': "Bearer ${preferenceManager.getApiToken()}",
      'app-version-code': preferenceManager.getAppVersionCode(),
      'platform': 'android',
      'service-name':
          forMediaUpload
              ? "StudyIq-LCSService"
              : "StudyIq-AssessmentEvaluationService",
    };
    if (externalHeaderParams != null) {
      returnMap.addAll(externalHeaderParams!);
    }
    return returnMap;
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // LogManager.appLog(options.data, logType: LogType.INFO);
    options.headers.addAll(_appendData());
    if (clearQueryParams) {
      if (options.data is Map) {
        options.data.addAll(_appendData());
      } else if (options.data is FormData) {
        _appendData().forEach((key, value) {
          (options.data as FormData).fields.add(
            MapEntry(key, value.toString()),
          );
        });
      }
    } else {
      options.queryParameters.addAll(_appendData());
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    String responseData =
        '<<--METHOD-->>==${response.requestOptions.method}\n'
        '<<--STATUS_CODE-->>==${response.statusCode}\n'
        '<<--BASE_URL-->>==${response.requestOptions.baseUrl}\n'
        '<<--END_POINT-->>==${response.requestOptions.path}\n'
        '<<--HEADERS-->>==${response.requestOptions.headers}\n'
        '<<--QUERY_PARAMETERS-->>==${response.requestOptions.queryParameters}\n'
        '<<--DATA_PARAMETERS-->>==${response.requestOptions.data}\n'
        '<<--RESPONSE_DATA-->>==${response.data}\n';
    // LogManager.appLog(responseData, logType: LogType.info);
    handler.next(response);
  }
}
