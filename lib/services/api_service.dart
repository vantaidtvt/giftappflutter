import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_input.dart';
import '../models/api_result.dart';
import '../models/login_base_infor.dart';

LoginBaseInfor loginBaseInfor = LoginBaseInfor();

class ApiService {
  static Future<ApiResult> postAsJsonAsync(
    ApiInput apiInput,
    String action,
  ) async {
    apiInput.action = action;

    // Chọn apiUrl: nếu người dùng nhập tay thì dùng apiUrl, nếu không thì dùng default
    final apiUrl = loginBaseInfor.apiUrl.isNotEmpty
        ? loginBaseInfor.apiUrl
        : loginBaseInfor.defaultApiUrl;

    final uri = Uri.parse('$apiUrl$action');
    final headers = {'Content-Type': 'application/json'};

    final body = jsonEncode(apiInput);

    // final prettyJson = const JsonEncoder.withIndent('  ').convert(apiInput);
    // print(prettyJson);

    final response = await http
        .post(uri, headers: headers, body: body)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return ApiResult.fromJson(json);
    } else {
      throw Exception('API lỗi: ${response.statusCode}');
    }
  }
}
