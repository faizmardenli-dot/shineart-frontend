import 'package:shineart_user/utill/app_constants.dart';

class CategoryModel {
  int? _id;
  String? _name;
  int? _parentId;
  int? _position;
  int? _status;
  String? _createdAt;
  String? _updatedAt;
  String? _image;
  String? _banner;
  String? _mobile_banner;
  String? _image_thumb;
  String? _color;
  int? _totalProductQuantity;
  List<CategoryModel>? _subCategories;

  CategoryModel(
      {int? id,
        String? name,
        String? color,
        int? parentId,
        int? position,
        int? status,
        String? createdAt,
        String? updatedAt,
        String? image,
        String? banner,
        String? mobile_banner,
        String? image_thumb,
        int? totalProductQuantity,
        List<CategoryModel>? subCategories,
      }) {
    _id = id;
    _name = name;
    _parentId = parentId;
    _position = position;
    _status = status;
    _createdAt = createdAt;
    _updatedAt = updatedAt;
    _image = image;
    _subCategories = subCategories;
    _banner = banner;
    _mobile_banner = mobile_banner;
    _image_thumb = image_thumb;
    _color = color;
    _totalProductQuantity = totalProductQuantity;
  }

  int? get id => _id;
  String? get name => _name;
  int? get parentId => _parentId;
  int? get position => _position;
  int? get status => _status;
  String? get createdAt => _createdAt;
  String? get updatedAt => _updatedAt;
  String? get image => _image;
  String? get banner => _banner;
  String? get mobile_banner => _mobile_banner;
  String? get image_thumb => _image_thumb;
  String? get color => _color;
  int? get totalProductQuantity => _totalProductQuantity;
  List<CategoryModel>? get subCategories => _subCategories;

  CategoryModel.fromJson(Map<String, dynamic> json) {
    _id = json['id'];
    _name = json['name'];
    _color = json['color'];
    _parentId = json['parent_id'];
    _position = json['position'];
    _status = json['status'];
    _createdAt = json['created_at'];
    _subCategories = (json['childes'] as List<dynamic>?)
        ?.map((e) => CategoryModel.fromJson(e))
        .toList();
    _updatedAt = json['updated_at'];
    _image = json['image_fullpath'];
    _image_thumb = json['image_thumb_fullpath'];
    _banner = _normalizeImageUrl(_readFirstString(json, const [
      'banner_image_fullpath',
      'banner_image',
      'banner',
    ]));

    _mobile_banner = _normalizeImageUrl(_readFirstString(json, const [
      'banner_mobile_image_fullpath',
      'banner_mobile_image',
      'mobile_banner',
    ]));

    // Ensure at least one banner URL is available for rendering on all platforms.
    _mobile_banner ??= _banner;
    _totalProductQuantity = int.tryParse('${json['products_count']}');

  }

  String? _readFirstString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final dynamic value = json[key];
      if (value != null) {
        final String text = value.toString().trim();
        if (text.isNotEmpty) {
          return text;
        }
      }
    }
    return null;
  }

  String? _normalizeImageUrl(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }

    if (value.startsWith('http://') || value.startsWith('https://')) {
      return value;
    }

    if (value.startsWith('/')) {
      return '${AppConstants.baseUrl}$value';
    }

    return '${AppConstants.baseUrl}/$value';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = _id;
    data['name'] = _name;
    data['parent_id'] = _parentId;
    data['position'] = _position;
    data['status'] = _status;
    data['created_at'] = _createdAt;
    data['updated_at'] = _updatedAt;
    data['image'] = _image;
    data['banner_image'] = _banner;
    data['banner_mobile_image'] = _mobile_banner;
    data['image_thumb'] = _image_thumb;
    data['color'] = _color;
    data['products_count'] = _totalProductQuantity;
    return data;
  }
}
