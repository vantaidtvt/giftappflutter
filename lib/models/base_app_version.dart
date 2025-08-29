class BaseAppVersion {
  int id;
  String? version;
  int active;
  DateTime? startDate;
  DateTime? endDate;
  String? system;

  BaseAppVersion({
    this.id = 0,
    this.version,
    this.active = 0,
    this.startDate,
    this.endDate,
    this.system,
  });

  Map<String, dynamic> toJson() => {
    'Id': id,
    'Version': version,
    'Active': active,
    'StartDate': startDate?.toIso8601String(),
    'EndDate': endDate?.toIso8601String(),
    'System': system,
  };
}
