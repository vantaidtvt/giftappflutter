import 'error_code.dart';

class ApiResult {
  String? action;
  ErrorCode? result;
  String? message;
  dynamic json1;
  dynamic json2;
  dynamic json3;
  dynamic json4;

  ApiResult({
    this.action,
    this.result,
    this.message,
    this.json1,
    this.json2,
    this.json3,
    this.json4,
  });

  factory ApiResult.fromJson(Map<String, dynamic> json) => ApiResult(
    action: json['action'],
    result: parseErrorCodeFromString(json['result']),
    message: json['message'],
    json1: json['json1'],
    json2: json['json2'],
    json3: json['json3'],
    json4: json['json4'],
  );
}
