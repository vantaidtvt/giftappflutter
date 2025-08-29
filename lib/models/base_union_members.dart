class BaseUnionMembers {
  int id;
  String? userID;
  String? userName;
  String? sex;
  DateTime? birthDay;
  DateTime? getInDay;
  String? perID;
  String? cardNo;
  String? deptID;
  String? deptName;
  String? cardID;
  DateTime? createdTime;
  String? createdBy;
  DateTime? updatedTime;
  String? updatedBy;

  BaseUnionMembers({
    this.id = 0,
    this.userID,
    this.userName,
    this.sex,
    this.birthDay,
    this.getInDay,
    this.perID,
    this.cardNo,
    this.deptID,
    this.deptName,
    this.cardID,
    this.createdTime,
    this.createdBy,
    this.updatedTime,
    this.updatedBy,
  });

  /// ✅ Parse từ JSON sang object
  factory BaseUnionMembers.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      if (value is String && value.isNotEmpty) {
        try {
          return DateTime.parse(value).toLocal();
        } catch (_) {
          return null;
        }
      }
      return null;
    }

    return BaseUnionMembers(
      id: json['Id'] is int
          ? json['Id']
          : int.tryParse(json['Id']?.toString() ?? '0') ?? 0,
      userID: json['UserID'] as String?,
      userName: json['UserName'] as String?,
      sex: json['Sex'] as String?,
      birthDay: parseDate(json['BirthDay']),
      getInDay: parseDate(json['GetInDay']),
      perID: json['PerID'] as String?,
      cardNo: json['CardNo'] as String?,
      deptID: json['DeptID'] as String?,
      deptName: json['DeptName'] as String?,
      cardID: json['CardID'] as String?,
      createdTime: parseDate(json['CreatedTime']),
      createdBy: json['CreatedBy'] as String?,
      updatedTime: parseDate(json['UpdatedTime']),
      updatedBy: json['UpdatedBy'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'Id': id,
    'UserID': userID,
    'UserName': userName,
    'Sex': sex,
    'BirthDay': birthDay?.toIso8601String(),
    'GetInDay': getInDay?.toIso8601String(),
    'PerID': perID,
    'CardNo': cardNo,
    'DeptID': deptID,
    'DeptName': deptName,
    'CardID': cardID,
    'CreatedTime': createdTime?.toIso8601String(),
    'CreatedBy': createdBy,
    'UpdatedTime': updatedTime?.toIso8601String(),
    'UpdatedBy': updatedBy,
  };
}
