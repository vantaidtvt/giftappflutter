import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/base_union_members.dart';
import '../models/base_app_version.dart';
import '../models/api_input.dart';
import '../models/api_result.dart';
import '../models/base_program.dart';
import '../models/error_code.dart';
import '../utils/shared_prefs.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final domainController = TextEditingController();
  final userIDController = TextEditingController();
  final passwordController = TextEditingController();
  final apiController = TextEditingController();

  bool savePass = false;
  bool manualApiInput = false;
  bool queryByUserID = true; // true: nhập mã NV, false: quét thẻ

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _loadSaved() async {
    final saved = await SharedPrefs.loadLoginInfo();
    setState(() {
      domainController.text = saved['domain'] ?? '';
      userIDController.text = saved['userID'] ?? '';
      passwordController.text = saved['password'] ?? '';
    });

    final prefs = await SharedPrefs.loadLoginPreferences();
    setState(() {
      savePass = prefs['savePass'];
      manualApiInput = prefs['manualApiInput'];
      queryByUserID = prefs['queryByUserID'];
      apiController.text = prefs['manualApi'];
    });
  }

  Future<void> login() async {
    final domain = domainController.text.trim().toUpperCase();
    final userID = userIDController.text.trim().toUpperCase();
    final password = passwordController.text.trim();
    final apiUrl = manualApiInput
        ? '${apiController.text.trim()}/api/api/'
        : loginBaseInfor.defaultApiUrl;

    if (userID.isEmpty || password.isEmpty) {
      _showError('Tài khoản và mật khẩu không được để trống');
      return;
    }

    // Lưu chế độ nhập để dùng ở màn phát quà
    loginBaseInfor.queryByUserID = queryByUserID;
    await SharedPrefs.saveLoginPreferences(
      savePass: savePass,
      manualApiInput: manualApiInput,
      queryByUserID: queryByUserID,
      manualApi: apiController.text.trim(),
    );

    final baseUnionMembers = BaseUnionMembers(
      userID: userID.toUpperCase().replaceAll(' ', ''),
      perID: password.replaceAll(' ', ''),
    );

    final baseAppVersion = BaseAppVersion(
      version: loginBaseInfor.version,
      system: 'Android',
    );

    final apiInput = ApiInput(
      site: domain,
      baseUnionMember: baseUnionMembers,
      json1: baseAppVersion,
    );

    ApiResult apiResult;
    try {
      loginBaseInfor.apiUrl = apiUrl;
      apiResult = await ApiService.postAsJsonAsync(apiInput, 'LoginValidate');
    } catch (e) {
      _showError('Lỗi kết nối: $e');
      return;
    }

    if (apiResult.result == null) {
      _showError('Không có dữ liệu trả về từ API');
      return;
    }

    switch (apiResult.result!) {
      case ErrorCode.Success:
        loginBaseInfor.agency = baseUnionMembers;
        loginBaseInfor.userID = userID;
        loginBaseInfor.permission = 1;

        // ✅ Gọi hàm lưu toàn bộ trạng thái
        await SharedPrefs.saveLoginPreferences(
          savePass: savePass,
          manualApiInput: manualApiInput,
          queryByUserID: queryByUserID,
          manualApi: apiController.text.trim(),
        );

        if (savePass) {
          await SharedPrefs.saveLoginInfo(domain, userID, password);
        } else {
          await SharedPrefs.clearLoginInfo();
        }

        // Lấy danh sách chương trình
        final apiResultProgram = await ApiService.postAsJsonAsync(
          apiInput,
          'GetBaseProgram',
        );

        if (apiResultProgram.result == ErrorCode.Success &&
            apiResultProgram.json1 is List) {
          loginBaseInfor.pList = (apiResultProgram.json1 as List)
              .map((e) => BaseProgram.fromJson(e as Map<String, dynamic>))
              .toList();
        } else {
          _showError('Không lấy được danh sách chương trình');
          return;
        }

        // Chuyển sang màn phát quà
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.pushReplacementNamed(context, '/gift');
        });

        break;

      case ErrorCode.PasswordWrong:
        _showError('Mật khẩu không đúng');
        break;
      case ErrorCode.AccountNotExist:
        _showError('Tài khoản không tồn tại');
        break;
      case ErrorCode.NoPermission:
        _showError('Tài khoản không có quyền sử dụng');
        break;
      case ErrorCode.StopVersion:
        _showError('Phiên bản phần mềm ngừng sử dụng');
        break;
      case ErrorCode.WrongDomain:
        _showError('Domain sai, vui lòng kiểm tra lại');
        break;
      default:
        _showError('Lỗi không xác định: ${apiResult.message}');
        break;
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          TextField(
            controller: domainController,
            decoration: InputDecoration(labelText: 'Domain'),
          ),
          TextField(
            controller: userIDController,
            decoration: InputDecoration(labelText: 'Tài khoản'),
          ),
          TextField(
            controller: passwordController,
            decoration: InputDecoration(labelText: 'Mật khẩu'),
            obscureText: true,
          ),
          SwitchListTile(
            title: Text('Lưu tài khoản/mật khẩu'),
            value: savePass,
            onChanged: (val) => setState(() => savePass = val),
          ),
          SwitchListTile(
            title: Text('Nhập thủ công API'),
            value: manualApiInput,
            onChanged: (val) => setState(() => manualApiInput = val),
          ),
          if (manualApiInput)
            TextField(
              controller: apiController,
              decoration: InputDecoration(labelText: 'Link API'),
            ),
          // NEW: Chế độ nhập mã nhân viên / thẻ từ
          SwitchListTile(
            title: Text('Chế độ nhập mã nhân viên / thẻ từ'),
            subtitle: Text(
              queryByUserID ? 'Đang dùng: Mã nhân viên' : 'Đang dùng: Quẹt thẻ',
            ),
            value: queryByUserID,
            onChanged: (val) => setState(() {
              queryByUserID = val;
              // cập nhật tạm thời vào global để màn tiếp theo đọc được ngay
              loginBaseInfor.queryByUserID = val;
            }),
          ),
          SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: login,
            icon: Icon(Icons.login),
            label: Text('Đăng nhập'),
          ),
        ],
      ),
    );
  }
}
