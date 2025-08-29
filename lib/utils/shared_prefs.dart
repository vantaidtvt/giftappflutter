import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefs {
  static Future<void> saveLoginInfo(
    String domain,
    String userID,
    String password,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('domain', domain);
    await prefs.setString('userID', userID);
    await prefs.setString('password', password);
  }

  static Future<Map<String, String>> loadLoginInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'domain': prefs.getString('domain') ?? '',
      'userID': prefs.getString('userID') ?? '',
      'password': prefs.getString('password') ?? '',
    };
  }

  static Future<String> getDomain() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('domain') ?? '';
  }

  static Future<void> clearLoginInfo() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('domain');
    await prefs.remove('userID');
    await prefs.remove('password');
  }

  static Future<bool> hasSavedLogin() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('userID') &&
        (prefs.getString('userID') ?? '').isNotEmpty;
  }

  // NEW: lưu/đọc chế độ nhập (true = nhập mã nhân viên; false = quét thẻ)
  static Future<void> saveLoginPreferences({
    required bool savePass,
    required bool manualApiInput,
    required bool queryByUserID,
    required String manualApi,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('savePass', savePass);
    await prefs.setBool('manualApiInput', manualApiInput);
    await prefs.setBool('queryByUserID', queryByUserID);
    await prefs.setString('manualApi', manualApi);
  }

  static Future<Map<String, dynamic>> loadLoginPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'savePass': prefs.getBool('savePass') ?? false,
      'manualApiInput': prefs.getBool('manualApiInput') ?? false,
      'queryByUserID': prefs.getBool('queryByUserID') ?? true,
      'manualApi': prefs.getString('manualApi') ?? '',
    };
  }
}
