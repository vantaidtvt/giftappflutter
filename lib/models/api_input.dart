import '../utils/shared_prefs.dart';

class ApiInput {
  String? site;
  String? action; // ✅ thêm thuộc tính này
  dynamic json1;
  dynamic json2;
  dynamic baseUnionMember;

  ApiInput({
    this.site,
    this.action,
    this.json1,
    this.json2,
    this.baseUnionMember,
  });

  static Future<ApiInput> create({
    String? action,
    dynamic json1,
    dynamic json2,
    dynamic baseUnionMember,
  }) async {
    final domain = await SharedPrefs.getDomain();
    return ApiInput(
      site: domain,
      action: action, // ✅ gán action vào đây
      json1: json1,
      json2: json2,
      baseUnionMember: baseUnionMember,
    );
  }

  Map<String, dynamic> toJson() => {
    'Site': site,
    'Action': action, // ✅ đảm bảo action được gửi đi
    'Json1': json1,
    'Json2': json2,
    'BaseUnionMember': baseUnionMember,
  };
}
