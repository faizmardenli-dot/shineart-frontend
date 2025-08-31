class MoyasarPaymentRequest {
  final int amount; // Amount in halalas (smallest currency unit)
  final String currency;
  final String description;
  final String publishableApiKey;
  final Map<String, dynamic>? metadata;
  final String? callbackUrl;

  MoyasarPaymentRequest({
    required this.amount,
    required this.currency,
    required this.description,
    required this.publishableApiKey,
    this.metadata,
    this.callbackUrl,
  });

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'currency': currency,
      'description': description,
      'publishable_api_key': publishableApiKey,
      if (metadata != null) 'metadata': metadata,
      if (callbackUrl != null) 'callback_url': callbackUrl,
    };
  }
}

class MoyasarPaymentResponse {
  final String id;
  final String status;
  final int amount;
  final String currency;
  final String? transactionUrl;
  final Map<String, dynamic>? source;
  final Map<String, dynamic>? metadata;
  final String? errorMessage;

  MoyasarPaymentResponse({
    required this.id,
    required this.status,
    required this.amount,
    required this.currency,
    this.transactionUrl,
    this.source,
    this.metadata,
    this.errorMessage,
  });

  factory MoyasarPaymentResponse.fromJson(Map<String, dynamic> json) {
    return MoyasarPaymentResponse(
      id: json['id'] ?? '',
      status: json['status'] ?? '',
      amount: json['amount'] ?? 0,
      currency: json['currency'] ?? '',
      transactionUrl: json['transaction_url'],
      source: json['source'],
      metadata: json['metadata'],
      errorMessage: json['error_message'],
    );
  }

  bool get isSuccessful => status == 'paid';
  bool get isFailed => status == 'failed';
  bool get isCanceled => status == 'canceled';
}

class MoyasarCardInfo {
  final String number;
  final String expiryMonth;
  final String expiryYear;
  final String cvc;
  final String name;

  MoyasarCardInfo({
    required this.number,
    required this.expiryMonth,
    required this.expiryYear,
    required this.cvc,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'month': expiryMonth,
      'year': expiryYear,
      'cvc': cvc,
      'name': name,
    };
  }

  bool get isValid {
    return number.isNotEmpty &&
        expiryMonth.isNotEmpty &&
        expiryYear.isNotEmpty &&
        cvc.isNotEmpty &&
        name.isNotEmpty &&
        _isValidCardNumber(number) &&
        _isValidExpiryDate(expiryMonth, expiryYear) &&
        _isValidCvc(cvc);
  }

  bool _isValidCardNumber(String cardNumber) {
    // Remove spaces and check if it's numeric
    String cleanNumber = cardNumber.replaceAll(' ', '');
    if (cleanNumber.length < 13 || cleanNumber.length > 19) return false;
    
    // Luhn algorithm check
    int sum = 0;
    bool alternate = false;
    
    for (int i = cleanNumber.length - 1; i >= 0; i--) {
      int digit = int.tryParse(cleanNumber[i]) ?? 0;
      
      if (alternate) {
        digit *= 2;
        if (digit > 9) digit -= 9;
      }
      
      sum += digit;
      alternate = !alternate;
    }
    
    return sum % 10 == 0;
  }

  bool _isValidExpiryDate(String month, String year) {
    int? monthInt = int.tryParse(month);
    int? yearInt = int.tryParse(year);
    
    if (monthInt == null || yearInt == null) return false;
    if (monthInt < 1 || monthInt > 12) return false;
    
    DateTime now = DateTime.now();
    int currentYear = now.year % 100; // Get last 2 digits
    int currentMonth = now.month;
    
    if (yearInt < currentYear) return false;
    if (yearInt == currentYear && monthInt < currentMonth) return false;
    
    return true;
  }

  bool _isValidCvc(String cvc) {
    return cvc.length >= 3 && cvc.length <= 4 && int.tryParse(cvc) != null;
  }
}

class MoyasarOrderData {
  final String orderId;
  final double totalAmount;
  final String customerName;
  final String customerEmail;
  final String customerPhone;
  final String deliveryAddress;
  final List<MoyasarOrderItem> items;

  MoyasarOrderData({
    required this.orderId,
    required this.totalAmount,
    required this.customerName,
    required this.customerEmail,
    required this.customerPhone,
    required this.deliveryAddress,
    required this.items,
  });

  Map<String, dynamic> toMetadata() {
    return {
      'order_id': orderId,
      'customer_name': customerName,
      'customer_email': customerEmail,
      'customer_phone': customerPhone,
      'delivery_address': deliveryAddress,
      'items_count': items.length.toString(),
      'items': items.map((item) => item.toJson()).toList(),
    };
  }
}

class MoyasarOrderItem {
  final String name;
  final int quantity;
  final double price;

  MoyasarOrderItem({
    required this.name,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'quantity': quantity,
      'price': price,
    };
  }
}
