class GiftStatus {
  String? status;
  String? id;
  String? qty;
  String? giftName;
  String? image;
  String? note;
  String? other;

  GiftStatus({
    this.status,
    this.id,
    this.qty,
    this.giftName,
    this.image,
    this.note,
    this.other,
  });

  factory GiftStatus.fromJson(Map<String, dynamic> json) => GiftStatus(
    status: json['status'],
    id: json['id'],
    qty: json['qty'],
    giftName: json['giftName'],
    image: json['image'],
    note: json['note'],
    other: json['other'],
  );

  Map<String, dynamic> toJson() => {
    'status': status,
    'id': id,
    'qty': qty,
    'giftName': giftName,
    'image': image,
    'note': note,
    'other': other,
  };
}
