import 'dart:async';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:moyasar/moyasar.dart';
import 'package:shineart_user/utill/app_constants.dart';
import '../../../utill/moyasar_constants.dart';
import 'models/moyasar_payment_model.dart';

class MoyasarPaymentService {
  static final MoyasarPaymentService _instance =
      MoyasarPaymentService._internal();
  factory MoyasarPaymentService() => _instance;
  MoyasarPaymentService._internal();

  /// Create a payment request for Moyasar
  MoyasarPaymentRequest createPaymentRequest({
    required double amount,
    required String orderId,
    required MoyasarOrderData orderData,
    String? callbackUrl,
    String? publishableKey,
  }) {
    // Convert amount to halalas (smallest currency unit)

    int amountInHalalas = (amount * 100).round();
    
    return MoyasarPaymentRequest(
      amount: amountInHalalas,
      currency: MoyasarConstants.currency,
      description: 'Order #$orderId - ${orderData.items.length} items',
      publishableApiKey: publishableKey ?? MoyasarConstants.publishableKey,
      metadata: orderData.toMetadata(),
      callbackUrl: callbackUrl,
    );
  }

  /// Create PaymentConfig
  PaymentConfig createPaymentConfig(MoyasarPaymentRequest paymentRequest) {
    return PaymentConfig(
      publishableApiKey: paymentRequest.publishableApiKey,
      amount: paymentRequest.amount,
      currency: paymentRequest.currency,
      description: paymentRequest.description,
      metadata: paymentRequest.metadata,
      applePay: ApplePayConfig(
        merchantId: 'merchant.raqeemimprints.shineart',
        label: 'ShineArt',
        manual: false,
        saveCard: false,
      ),
    );
  }

  /// Process payment using Moyasar Credit Card
  Future<MoyasarPaymentResponse> processCardPayment({
    required MoyasarPaymentRequest paymentRequest,
    required MoyasarCardInfo cardInfo,
  }) async {

    try {
      final cardData = CardFormModel(
        name: cardInfo.name,
        number: cardInfo.number.replaceAll(' ', ''),
        month: cardInfo.expiryMonth,
        year: cardInfo.expiryYear,
        cvc: cardInfo.cvc,
      );

      final source = CardPaymentRequestSource(
        creditCardData: cardData,
        tokenizeCard: false,
        manualPayment: false,
      );
	
      final paymentConfig = createPaymentConfig(paymentRequest);

      final moyasarRequest = PaymentRequest(
        paymentConfig,
        source,
      );

      if (paymentRequest.callbackUrl != null) {
        moyasarRequest.callbackUrl = paymentRequest.callbackUrl!;
      }

      print('🔹 Payment started');

      final result = await Moyasar.pay(
        apiKey: paymentRequest.publishableApiKey,
        paymentRequest: moyasarRequest,
      );
      print('🔹 Payment completed: ${result.status}');
      print('🔹 Result details: ${result.toJson()}');

      return handlePaymentResult(result);
    } catch (e) {
      return MoyasarPaymentResponse(
        id: '',
        status: MoyasarConstants.statusFailed,
        amount: paymentRequest.amount,
        currency: paymentRequest.currency,
        errorMessage: e.toString(),
      );
    }
  }

  /// Handle payment result from Moyasar
  MoyasarPaymentResponse handlePaymentResult(dynamic result) {
    if (result is PaymentResponse) {
      String? transactionUrl;
      if (result.status == PaymentStatus.initiated) {
        if (result.source is CardPaymentResponseSource) {
          transactionUrl =
              (result.source as CardPaymentResponseSource).transactionUrl;
        }
        return MoyasarPaymentResponse(
          id: result.id,
          status: result.status.name,
          amount: result.amount,
          currency: result.currency,
          transactionUrl: transactionUrl,
          source: result.source.toJson(),
          metadata: result.metadata,
        );
      } else {
        return MoyasarPaymentResponse(
          id: result.id,
          status: result.status.name,
          amount: result.amount,
          currency: result.currency,
          source: result.source.toJson(),
          metadata: result.metadata,
        );
      }
    }

    String errorMessage = 'Unknown error';
    if (result is AuthError) {
      errorMessage = result.message;
    } else if (result is ApiError) {
      errorMessage = result.message;
    } else if (result is NetworkError) {
      errorMessage = 'Network error';
    } else if (result is TimeoutError) {
      errorMessage = 'Request timed out';
    } else if (result is ValidationError) {
      errorMessage = result.message;
    } else if (result is UnspecifiedError) {
      errorMessage = result.message;
    }

    return MoyasarPaymentResponse(
      id: '',
      status: MoyasarConstants.statusFailed,
      amount: 0,
      currency: MoyasarConstants.currency,
      errorMessage: errorMessage,
    );
  }

  /// Validate card information
  bool validateCardInfo(MoyasarCardInfo cardInfo) {
    return cardInfo.isValid;
  }

  /// Format card number with spaces
  String formatCardNumber(String cardNumber) {
    String cleanNumber = cardNumber.replaceAll(' ', '');
    String formatted = '';

    for (int i = 0; i < cleanNumber.length; i++) {
      if (i > 0 && i % 4 == 0) {
        formatted += ' ';
      }
      formatted += cleanNumber[i];
    }

    return formatted;
  }

  /// Get card type from card number
  String getCardType(String cardNumber) {
    String cleanNumber = cardNumber.replaceAll(' ', '');

    if (cleanNumber.startsWith('4')) {
      return 'Visa';
    } else if (cleanNumber.startsWith('5') || cleanNumber.startsWith('2')) {
      return 'Mastercard';
    } else if (cleanNumber.startsWith('3')) {
      return 'American Express';
    } else {
      return 'Unknown';
    }
  }

  /// Convert order data from app models to Moyasar format
  MoyasarOrderData convertOrderData({
    required String orderId,
    required double totalAmount,
    required String customerName,
    required String customerEmail,
    required String customerPhone,
    required String deliveryAddress,
    required List<dynamic> cartItems,
  }) {
    List<MoyasarOrderItem> items = cartItems.map((item) {
      // Convert item price to halalas
      int itemPriceInHalalas = ((item.product?.price ?? 0.0) * 100).round();
      return MoyasarOrderItem(
        name: item.product?.name ?? 'Unknown Product',
        quantity: item.quantity ?? 1,
        price: itemPriceInHalalas.toDouble(), // Price should be in halalas
      );
    }).toList();

    return MoyasarOrderData(
      orderId: orderId,
      totalAmount: totalAmount,
      customerName: customerName,
      customerEmail: customerEmail,
      customerPhone: customerPhone,
      deliveryAddress: deliveryAddress,
      items: items,
    );
  }

  /// Get error message based on error type
  String getErrorMessage(String error, BuildContext context) {
    if (error.toLowerCase().contains('card')) {
      return 'Invalid card information';
    } else if (error.toLowerCase().contains('network')) {
      return 'Network error, please try again';
    } else if (error.toLowerCase().contains('declined')) {
      return 'Payment was declined';
    } else if (error.toLowerCase().contains('insufficient')) {
      return 'Insufficient funds';
    } else {
      return 'Payment failed, please try again';
    }
  }

  /// Verify payment status with the backend
  Future<MoyasarPaymentResponse> verifyPayment(String paymentId) async {
    print('🔹 Entered verifyPayment');

    try {
      final dio = Dio();
      dio.options.headers['ngrok-skip-browser-warning'] = 'true';

      final response = await dio.get(
        '${AppConstants.baseUrl}${AppConstants.verifyPaymentUri}',
        queryParameters: {'payment_id': paymentId},
      );

      print('response verifyPayment ');
      print(paymentId);
      print('${AppConstants.baseUrl}${AppConstants.verifyPaymentUri}');
      print('${response.statusCode}');

      print('🔹 Response URL: ${response.realUri}');
print('🔹 Response data: ${response.data}');
print('🔹 Response headers: ${response.headers}');

      if (response.statusCode == 200) {
        return MoyasarPaymentResponse.fromJson(response.data);
      } else {
        return MoyasarPaymentResponse(
          id: paymentId,
          status: MoyasarConstants.statusFailed,
          amount: 0,
          currency: MoyasarConstants.currency,
          errorMessage: 'Failed to verify payment: ${response.statusMessage}',
        );
      }
    } catch (e) {
      return MoyasarPaymentResponse(
        id: paymentId,
        status: MoyasarConstants.statusFailed,
        amount: 0,
        currency: MoyasarConstants.currency,
        errorMessage: 'Failed to verify payment: $e',
      );
    }
  }
}
