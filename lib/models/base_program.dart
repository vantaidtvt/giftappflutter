class BaseProgram {
  int? id;
  String? programName;
  String? password;
  DateTime? startDate;
  DateTime? createdTime;
  String? createdBy;
  DateTime? updatedTime;
  String? updatedBy;

  BaseProgram({
    this.id = 0,
    this.programName,
    this.password,
    this.startDate,
    this.createdTime,
    this.createdBy,
    this.updatedTime,
    this.updatedBy,
  });

  Map<String, dynamic> toJson() => {
    'Id': id,
    'ProgramName': programName,
    'Password': password,
    'StartDate': startDate?.toIso8601String(),
    'CreatedTime': createdTime?.toIso8601String(),
    'CreatedBy': createdBy,
    'UpdatedTime': updatedTime?.toIso8601String(),
    'UpdatedBy': updatedBy,
  };

  factory BaseProgram.fromJson(Map<String, dynamic> json) => BaseProgram(
    id: json['Id'],
    programName: json['ProgramName'],
    password: json['Password'],
    startDate: json['StartDate'] != null
        ? DateTime.parse(json['StartDate'])
        : null,
    createdTime: json['CreatedTime'] != null
        ? DateTime.parse(json['CreatedTime'])
        : null,
    createdBy: json['CreatedBy'],
    updatedTime: json['UpdatedTime'] != null
        ? DateTime.parse(json['UpdatedTime'])
        : null,
    updatedBy: json['UpdatedBy'],
  );
}
