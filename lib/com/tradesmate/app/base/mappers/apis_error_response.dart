class ApiErrorResponse {
  String? time;
  String? url;
  int? status;
  Null response;
  String? error;

  ApiErrorResponse({
    this.time,
    this.url,
    this.status,
    this.response,
    this.error,
  });

  ApiErrorResponse.fromJson(Map<String, dynamic> json) {
    time = json['time'];
    url = json['url'];
    status = json['status'];
    response = json['response'];
    error = json['error'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['time'] = this.time;
    data['url'] = this.url;
    data['status'] = this.status;
    data['response'] = this.response;
    data['error'] = this.error;
    return data;
  }
}
