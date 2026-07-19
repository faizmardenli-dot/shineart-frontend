

class UserInfoModel {
  int? id;
  String? fName;
  String? lName;
  String? email;
  String? image;
  int? isPhoneVerified;
  String? emailVerifiedAt;
  String? createdAt;
  String? updatedAt;
  String? emailVerificationToken;
  String? phone;
  String? cmFirebaseToken;
  String? loginMedium;
  double? walletBalance;
  bool? isFeatured;


  UserInfoModel(
      {this.id,
        this.fName,
        this.lName,
        this.email,
        this.image,
        this.isPhoneVerified,
        this.emailVerifiedAt,
        this.createdAt,
        this.updatedAt,
        this.emailVerificationToken,
        this.phone,
        this.cmFirebaseToken,
        this.loginMedium,
        this.walletBalance,
        this.isFeatured
      });

  UserInfoModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fName = json['f_name'];
    lName = json['l_name'];
    email = json['email'];
    image = json['image'];
    isPhoneVerified = json['is_phone_verified'];
    emailVerifiedAt = json['email_verified_at'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    emailVerificationToken = json['email_verification_token'];
    phone = json['phone'];
    isFeatured = json['is_featured'] == null ? false : json['is_featured'] == true ? true : false;
    cmFirebaseToken = json['cm_firebase_token'];
    // The sub-account payload on the order list / pending-approval
    // endpoint can omit `login_medium`. `json['x']` returns null when
    // missing, and '${null}' is the string 'null' which is fine, but
    // we keep it explicit for clarity.
    loginMedium = json['login_medium']?.toString() ?? '';
    // Sub-account payloads often have `wallet_balance: null`. Calling
    // `.toString()` directly on null throws NoSuchMethodError, which
    // previously took down OrderModel.fromJson for the whole order and
    // (after the per-row try/catch was added) silently hid the order
    // from the parent's order list. Use `?.toString()` to make this
    // bulletproof.
    final dynamic rawBalance = json['wallet_balance'];
    if (rawBalance == null) {
      walletBalance = 0;
    } else if (rawBalance is num) {
      walletBalance = rawBalance.toDouble();
    } else {
      walletBalance = double.tryParse(rawBalance.toString()) ?? 0;
    }

  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['f_name'] = fName;
    data['l_name'] = lName;
    data['email'] = email;
    data['image'] = image;
    data['is_phone_verified'] = isPhoneVerified;
    data['email_verified_at'] = emailVerifiedAt;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['email_verification_token'] = emailVerificationToken;
    data['phone'] = phone;
    data['is_featured'] = isFeatured;
    data['cm_firebase_token'] = phone;
    data['cm_firebase_token'] = cmFirebaseToken;
    data['login_medium'] = loginMedium;
    data['wallet_balance'] = walletBalance;

    return data;
  }
}
