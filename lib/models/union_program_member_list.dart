class UnionProgramMemberList {
  int? id = 0;
  int? programId;
  String? userID;
  String? userName;
  String? deptID;
  String? deptName;

  DateTime? usedTime;
  String? usedAt;
  String? usedAtAgency;

  int? giftId;
  int giftQty = 1;
  String? giftName;
  String? supportGetBy;
  String? note;
  DateTime? createdTime;
  String? createdBy;
  DateTime? updatedTime;
  String? updatedBy;

  UnionProgramMemberList();

  factory UnionProgramMemberList.fromJson(Map<String, dynamic> json) {
    return UnionProgramMemberList()
      ..id = json['Id']
      ..programId = json['ProgramId']
      ..userID = json['UserID']
      ..userName = json['UserName']
      ..deptID = json['DeptID']
      ..deptName = json['DeptName']
      ..usedTime = json['UsedTime'] != null
          ? DateTime.tryParse(json['UsedTime'])
          : null
      ..usedAt = json['UsedAt']
      ..usedAtAgency = json['UsedAtAgency']
      ..giftId = json['GiftId']
      ..giftQty = json['GiftQty'] ?? 1
      ..giftName = json['GiftName']
      ..supportGetBy = json['SupportGetBy']
      ..note = json['Note']
      ..createdTime = json['CreatedTime'] != null
          ? DateTime.tryParse(json['CreatedTime'])
          : null
      ..createdBy = json['CreatedBy']
      ..updatedTime = json['UpdatedTime'] != null
          ? DateTime.tryParse(json['UpdatedTime'])
          : null
      ..updatedBy = json['UpdatedBy'];
  }

  Map<String, dynamic> toJson() => {
    'Id': id,
    'ProgramId': programId,
    'UserID': userID,
    'UserName': userName,
    'DeptID': deptID,
    'DeptName': deptName,
    'UsedTime': usedTime?.toIso8601String(),
    'UsedAt': usedAt,
    'UsedAtAgency': usedAtAgency,
    'GiftId': giftId,
    'GiftQty': giftQty,
    'GiftName': giftName,
    'SupportGetBy': supportGetBy,
    'Note': note,
    'CreatedTime': createdTime?.toIso8601String(),
    'CreatedBy': createdBy,
    'UpdatedTime': updatedTime?.toIso8601String(),
    'UpdatedBy': updatedBy,
  };
}
