class AddressModel {
  int? id;
  String? addressType;
  String? contactPersonNumber;
  
  String? address;
  String? countryCode;
  String? line1;
  String? line2;
  String? latitude;
  String? longitude;
  String? createdAt;
  String? updatedAt;
  int? userId;
  String? method;
  String? cellPhone;
  String? contactPersonName;
  String? streetNumber;
  String? postCode;
  String? houseNumber;
  String? city;

  AddressModel({this.id,
    this.addressType,
    this.contactPersonNumber,
    this.cellPhone,
    this.address,
    this.latitude,
    this.longitude,
    this.createdAt,
    this.updatedAt,
    this.userId,
    this.method,
    this.contactPersonName,
    this.houseNumber,
    this.postCode,
    this.streetNumber,
    this.city,
  });

  AddressModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    addressType = json['address_type'];
    contactPersonNumber = json['contact_person_number'];
    cellPhone = contactPersonNumber;
    address = json['address'];
    line1 = json['line1'];
    line2 = json['line2'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    userId = json['user_id'];
    method = json['_method'];
    contactPersonName = json['contact_person_name'];
    streetNumber = json['road'];
    postCode = json['postal_code'];
    houseNumber = json['house'];
    city = json['city'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['address_type'] = addressType;
    data['contact_person_number'] = contactPersonNumber;
    data['cell_phone'] = contactPersonNumber;
    data['address'] = address;
    data['line1'] = address;
    data['line2'] = streetNumber;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['user_id'] = userId;
    data['_method'] = method;
    data['contact_person_name'] = contactPersonName;
    data['road'] = address;
    data['country_code'] = 'SA';
    data['postal_code'] = postCode;
    data['house'] = houseNumber;
    data['city'] = city;
    return data;
  }
}
