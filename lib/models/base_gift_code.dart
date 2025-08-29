class BaseGiftCode {
  int? id;
  String? giftName;
  String? giftCode;
  int? quantity;
  DateTime? createdTime;
  String? createdBy;
  DateTime? updatedTime;
  String? updatedBy;

  BaseGiftCode({
    this.id = 0,
    this.giftName,
    this.giftCode,
    this.quantity,
    this.createdTime,
    this.createdBy,
    this.updatedTime,
    this.updatedBy,
  });

  Map<String, dynamic> toJson() => {
    'Id': id,
    'GiftName': giftName,
    'GiftCode': giftCode,
    'Quantity': quantity,
    'CreatedTime': createdTime?.toIso8601String(),
    'CreatedBy': createdBy,
    'UpdatedTime': updatedTime?.toIso8601String(),
    'UpdatedBy': updatedBy,
  };

  factory BaseGiftCode.fromJson(Map<String, dynamic> json) => BaseGiftCode(
    id: json['Id'],
    giftName: json['GiftName'],
    giftCode: json['GiftCode'],
    quantity: json['Quantity'],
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
