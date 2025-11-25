class MoyasarConstants {
  // API Keys
 static const String publishableKey = 'pk_test_hHysa8cTWCNfNSogXFY1vUU3fs7GMHRA1ccKWAEZ';

//  static const String publishableKey ='pk_test_PnxCJxnhNNQr51pgkWcbgpJt8bPcXh9313A5CwUk';
  // Currency
  static const String currency = 'SAR';

  // Payment Methods
  static const String creditCard = 'creditcard';
  static const String stcPay = 'stcpay';

  // Status
  static const String statusPaid = 'paid';
  static const String statusFailed = 'failed';
  static const String statusCanceled = 'canceled';

  // Metadata Keys
  static const String orderIdKey = 'order_id';
  static const String customerIdKey = 'customer_id';
  static const String branchIdKey = 'branch_id';
  static const String deliveryAddressKey = 'delivery_address';
  static const String orderTypeKey = 'order_type';

  // Error Messages
  static const String paymentFailedError = 'payment_failed';
  static const String paymentCanceledError = 'payment_canceled';
  static const String networkError = 'network_error';
  static const String invalidCardError = 'invalid_card';
}
