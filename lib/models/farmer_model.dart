class Farmer {
  final int? id;
  final String name;
  final String mobile;
  final String village;
  final String district;
  final String type;

  Farmer({
    this.id,
    required this.name,
    required this.mobile,
    required this.village,
    required this.district,
    required this.type, required String phone, required String address, required String farmingType,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'mobile': mobile,
      'village': village,
      'district': district,
      'type': type,
    };
  }

  factory Farmer.fromMap(Map<String, dynamic> map) {
    return Farmer(
      id: map['id'],
      name: map['name'],
      mobile: map['mobile'],
      village: map['village'],
      district: map['district'],
      type: map['type'], phone: '', address: '', farmingType: '',
    );
  }
}
