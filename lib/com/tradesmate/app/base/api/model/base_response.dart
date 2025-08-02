import '../../../utils/utils.dart';

class BaseResponse<T> {
  final bool success;
  final String message;
  final dynamic data;
  final dynamic extraData;

  BaseResponse({
    required this.success,
    required this.message,
    required this.data,
    required this.extraData,
  });

  factory BaseResponse.fromJson(dynamic json) {
    if (json is Map) {
      if (json['success'] is bool) {
        bool status = getMapCheckedBool(json, 'success');
        return BaseResponse(
          success: status,
          message: getMapCheckedString(json, 'message'),
          data: json['data'] as dynamic,
          extraData: {
            "page": json['page'],
            "totalResult": json['total_result'],
            "totalPage": json['total_page'],
            "currentPageElementCount": json['current_page_element_count'],
            "pageSize": json['page_size'],
          },
        );
      } else if (json['success'] is int) {
        int status = getMapCheckedInt(json, 'success');
        return BaseResponse(
          success: status == 1,
          message: getMapCheckedString(json, 'message'),
          data: json['data'] as dynamic,
          extraData: null,
        );
      } else {
        return BaseResponse(
          success: false,
          message: '',
          data: null,
          extraData: null,
        );
      }
    } else {
      return BaseResponse(
        success: false,
        message: '',
        data: null,
        extraData: null,
      );
    }
  }
}
