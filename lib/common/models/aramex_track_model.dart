class AramexTrackModel {
  String? waybill;
  String? status;
  String? datetime;
  String? location;
  String? comments;
  double? cost;
  String? shipmentCurrency;
  String? url;

  AramexTrackModel({
    this.waybill,
    this.status,
    this.datetime,
    this.location,
    this.comments,
    this.cost,
    this.shipmentCurrency,
    this.url,
  });

  factory AramexTrackModel.fromJson(Map<String, dynamic> json) {
    return AramexTrackModel(
      waybill: json['waybill'],
      status: json['status'],
      datetime: json['datetime'],
      location: json['location'],
      comments: json['comments'],
      cost: json['cost']?.toDouble(),
      shipmentCurrency: json['shipmentCurency'],
      url: json['url'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['waybill'] = waybill;
    data['status'] = status;
    data['datetime'] = datetime;
    data['location'] = location;
    data['comments'] = comments;
    data['cost'] = cost;
    data['shipmentCurency'] = shipmentCurrency;
    data['url'] = url;
    return data;
  }
}