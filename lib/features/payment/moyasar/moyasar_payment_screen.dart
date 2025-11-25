import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:moyasar/moyasar.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/features/payment/moyasar/widgets/webview_screen.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/app_constants.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/common/widgets/web_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Added import
import 'package:provider/provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'models/moyasar_payment_model.dart';
import 'widgets/moyasar_payment_form.dart';
import 'moyasar_payment_service.dart';

class MoyasarPaymentScreen extends StatefulWidget {
  final MoyasarOrderData orderData;
  final Function(MoyasarPaymentResponse) onPaymentComplete;

  const MoyasarPaymentScreen({
    super.key,
    required this.orderData,
    required this.onPaymentComplete,
  });

  @override
  State<MoyasarPaymentScreen> createState() => _MoyasarPaymentScreenState();
}

class _MoyasarPaymentScreenState extends State<MoyasarPaymentScreen> {
  final MoyasarPaymentService _paymentService = MoyasarPaymentService();

  MoyasarCardInfo? _cardInfo;
  bool _isProcessing = false;
  String? _errorMessage;
  PaymentConfig? _paymentConfig;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initializePaymentConfig();
  }

  void _initializePaymentConfig() {
    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final publishableKey = splashProvider.getMoyasarPublishableKey();

    final paymentRequest = _paymentService.createPaymentRequest(
      amount: widget.orderData.totalAmount,
      orderId: widget.orderData.orderId,
      orderData: widget.orderData,
      callbackUrl: AppConstants.baseUrl + AppConstants.moyasarCallback,
      publishableKey: publishableKey,
    );

    _paymentConfig = _paymentService.createPaymentConfig(paymentRequest);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: ResponsiveHelper.isDesktop(context)
          ? const PreferredSize(
              preferredSize: Size.fromHeight(100),
              child: WebAppBarWidget(),
            )
          : CustomAppBarWidget(
              title: getTranslated('moyasar_payment', context),
              isBackButtonExist: true,
            ) as PreferredSizeWidget?,
      body: Column(
        children: [
          Expanded(
            child: ResponsiveHelper.isDesktop(context)
                ? _buildDesktopView()
                : _buildMobileView(),
          ),
          if (ResponsiveHelper.isDesktop(context))
            const FooterWebWidget(footerType: FooterType.nonSliver),
        ],
      ),
    );
  }

  Widget _buildDesktopView() {
    return SingleChildScrollView(
      child: Center(
        child: Container(
          width: 600,
          margin: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
            ),
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
              child: _buildPaymentContent(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMobileView() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: _buildPaymentContent(),
    );
  }

  Widget _buildPaymentContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Order Summary
        _buildOrderSummary(),

        const SizedBox(height: Dimensions.paddingSizeLarge),

        // Error Message
        if (_errorMessage != null) ...[
          _buildErrorMessage(),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],

        // Payment Form
        if (_paymentConfig != null) ...[
          if (!kIsWeb && Platform.isIOS) ...[
            ApplePay(
              config: _paymentConfig!,
              onPaymentResult: _onApplePayResult,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            Row(
              children: [
                Expanded(child: Divider(color: Theme.of(context).hintColor)),
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeSmall),
                  child: Text(getTranslated('or', context),
                      style: rubikRegular.copyWith(
                          color: Theme.of(context).hintColor)),
                ),
                Expanded(child: Divider(color: Theme.of(context).hintColor)),
              ],
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
          ],
        ],

        Text(
          getTranslated('pay_with_card', context),
          style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Image.asset(
          'assets/image/cards.png',
          height: 30,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        // CreditCard(
        //     config: _paymentConfig,
        //     onPaymentResult: onPaymentResult,
        //   ),
        MoyasarPaymentForm(
          totalAmount: widget.orderData.totalAmount,
          isLoading: _isProcessing,
          onCardInfoChanged: (cardInfo) {
            setState(() {
              _cardInfo = cardInfo;
              _errorMessage = null; // Clear error when user types
            });
          },
          onPaymentPressed: _processPayment,
        ),
      ],
    );
  }

  void _onApplePayResult(dynamic result) {
    final response = _paymentService.handlePaymentResult(result);
    if (response.status == 'paid' || response.status == 'authorized' || response.status == 'captured') {
      _verifyPaymentAndComplete(response.id);
    } else {
      setState(() {
        _errorMessage = _getErrorMessage(response.errorMessage);
      });
    }
  }


  Widget _buildOrderSummary() {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
        border: Border.all(
          color: Colors.grey, //ColorResources.getBorderColor(context),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            getTranslated('order_details', context),
            style: rubikMedium.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: Colors.black, //ColorResources.getTextColor(context),
            ),
          ),

          const SizedBox(height: Dimensions.paddingSizeDefault),

          // Order ID
          _buildOrderDetailRow(
            getTranslated('order_id', context),
            '#${widget.orderData.orderId}',
          ),

          // Customer Info
          _buildOrderDetailRow(
            getTranslated('name', context),
            widget.orderData.customerName,
          ),

          // Items Count
          _buildOrderDetailRow(
            getTranslated('items', context),
            '${widget.orderData.items.length} ${getTranslated('items', context).toLowerCase()}',
          ),

          const Divider(height: Dimensions.paddingSizeLarge),

          // Total Amount
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                getTranslated('total_amount', context),
                style: rubikBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  color: Colors.black, //ColorResources.getTextColor(context),
                ),
              ),
              Text(
                '${widget.orderData.totalAmount.toStringAsFixed(2)} SAR',
                style: rubikBold.copyWith(
                  fontSize: Dimensions.fontSizeLarge,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: rubikRegular.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Colors.grey, //ColorResources.getHintColor(context),
            ),
          ),
          Text(
            value,
            style: rubikMedium.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Colors.black, //ColorResources.getTextColor(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
        border: Border.all(color: Colors.red.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline,
            color: Colors.red,
            size: 20,
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Expanded(
            child: Text(
              _errorMessage!,
              style: rubikRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment() async {
    if (_cardInfo == null || !_paymentService.validateCardInfo(_cardInfo!)) {
      setState(() {
        _errorMessage = getTranslated('invalid_card_information', context);
      });
      return;
    }

    setState(() {
      _isProcessing = true;
      _errorMessage = null;
    });

    try {

      final splashProvider = Provider.of<SplashProvider>(context, listen: false);
      final publishableKey = splashProvider.getMoyasarPublishableKey();

      final paymentRequest = _paymentService.createPaymentRequest(
        amount: widget.orderData.totalAmount,
        orderId: widget.orderData.orderId,
        orderData: widget.orderData,
        callbackUrl: AppConstants.baseUrl + AppConstants.moyasarCallback,
        publishableKey: publishableKey,
      );


      final initialResponse = await _paymentService.processCardPayment(
        paymentRequest: paymentRequest,
        cardInfo: _cardInfo!,
      );


      if (initialResponse.status == 'initiated' &&
          initialResponse.transactionUrl != null) {
        // Original logic for WebViewScreen
        // await Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => WebViewScreen(
        //       url: initialResponse.transactionUrl!,
        //     ),
        //   ),
        // );

        // New logic for handling web vs non-web
        if (kIsWeb) {
          // If on web, open URL in a new tab
          await launchUrl(Uri.parse(initialResponse.transactionUrl!),
              mode: LaunchMode.externalApplication);
          // Show dialog to prompt user to return and verify
          _showVerificationDialog(initialResponse.id);
        } else {
          // Otherwise, use WebViewScreen and wait for a result
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => WebViewScreen(
                url: initialResponse.transactionUrl!,
              ),
            ),
          );
          // If WebViewScreen returned true (payment callback detected)
          if (result == true) {
            await _verifyPaymentAndComplete(initialResponse.id);
          } else {
            // Handle cases where WebView was closed without callback or returned false
            setState(() {
              _errorMessage =
                  getTranslated('payment_process_cancelled', context);
            });
          }
        }

        // After returning from WebView or external link, verify the payment
        // This part is now handled within _verifyPaymentAndComplete
        // final finalResponse =
        //     await _paymentService.verifyPayment(initialResponse.id);

        // if (finalResponse.status == 'success') {
        //   widget.onPaymentComplete(finalResponse);
        //   _showSuccessDialog(finalResponse);
        // } else {
        //   setState(() {
        //     _errorMessage = _getErrorMessage(finalResponse.errorMessage);
        //   });
        // }
      } else {
        setState(() {
          _errorMessage = _getErrorMessage(initialResponse.errorMessage);
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = _paymentService.getErrorMessage(e.toString(), context);
      });
    } finally {
      setState(() {
        _isProcessing = false;
      });
    }
  }

  // New method to verify payment and handle response
  Future<void> _verifyPaymentAndComplete(String transactionId) async {
    setState(() {
      _isProcessing = true; // Show processing indicator
      _errorMessage = null;
    });

    try {
      final finalResponse = await _paymentService.verifyPayment(transactionId);

      if (finalResponse.status == 'success') {
        widget.onPaymentComplete(finalResponse);
        _showSuccessDialog(finalResponse);
      } else {
        setState(() {
          _errorMessage = _getErrorMessage(finalResponse.errorMessage);
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = _paymentService.getErrorMessage(e.toString(), context);
      });
    } finally {
      setState(() {
        _isProcessing = false; // Hide processing indicator
      });
    }
  }

  // New method to show verification dialog for web users
  void _showVerificationDialog(String transactionId) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.info_outline,
              color: Theme.of(context).primaryColor,
              size: 60,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Text(
              getTranslated('check_payment_status', context),
              style: rubikBold.copyWith(
                fontSize: Dimensions.fontSizeLarge,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              getTranslated('return_to_app_to_verify', context),
              style: rubikRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  _verifyPaymentAndComplete(transactionId); // Verify payment
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors
                      .blue, // Replaced ColorResources.getPrimaryColor(context)
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusSizeDefault),
                  ),
                ),
                child: Text(
                  getTranslated('verify_payment', context),
                  style: rubikMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getErrorMessage(String? error) {
    if (error == null) {
      return getTranslated('payment_failed_try_again', context);
    }

    return _paymentService.getErrorMessage(error, context);
  }

  void _showSuccessDialog(MoyasarPaymentResponse response) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 60,
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Text(
              getTranslated('payment_successful', context),
              style: rubikBold.copyWith(
                fontSize: Dimensions.fontSizeLarge,
                color: Colors.black, //ColorResources.getTextColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              getTranslated('order_placed_successfully', context),
              style: rubikRegular.copyWith(
                fontSize: Dimensions.fontSizeDefault,
                color: Colors.grey, //ColorResources.getHintColor(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close dialog
                  Navigator.of(context).pop(); // Go back to previous screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorResources.getBackgroundColor(context),
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(Dimensions.radiusSizeDefault),
                  ),
                ),
                child: Text(
                  getTranslated('ok', context),
                  style: rubikMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
