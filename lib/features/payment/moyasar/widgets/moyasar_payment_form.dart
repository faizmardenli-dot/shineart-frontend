import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/provider/theme_provider.dart';
import 'package:shineart_user/utill/color_resources.dart'; // Keep import for now, though methods are replaced
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_text_field_widget.dart';
import '../models/moyasar_payment_model.dart';
import '../moyasar_payment_service.dart';

class MoyasarPaymentForm extends StatefulWidget {
  final Function(MoyasarCardInfo) onCardInfoChanged;
  final VoidCallback? onPaymentPressed;
  final bool isLoading;
  final double totalAmount;

  const MoyasarPaymentForm({
    Key? key,
    required this.onCardInfoChanged,
    this.onPaymentPressed,
    this.isLoading = false,
    required this.totalAmount,
  }) : super(key: key);

  @override
  State<MoyasarPaymentForm> createState() => _MoyasarPaymentFormState();
}

class _MoyasarPaymentFormState extends State<MoyasarPaymentForm> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();
  final _nameController = TextEditingController();
  
  final _cardNumberFocus = FocusNode();
  final _expiryFocus = FocusNode();
  final _cvvFocus = FocusNode();
  final _nameFocus = FocusNode();

  final MoyasarPaymentService _paymentService = MoyasarPaymentService();
  
  String _cardType = '';
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _cardNumberController.addListener(_onCardNumberChanged);
    _expiryController.addListener(_onFormChanged);
    _cvvController.addListener(_onFormChanged);
    _nameController.addListener(_onFormChanged);
  }

  @override
  void dispose() {
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    _nameController.dispose();
    _cardNumberFocus.dispose();
    _expiryFocus.dispose();
    _cvvFocus.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _onCardNumberChanged() {
    String cardNumber = _cardNumberController.text;
    String formatted = _paymentService.formatCardNumber(cardNumber);
    
    if (formatted != cardNumber) {
      _cardNumberController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
    
    setState(() {
      _cardType = _paymentService.getCardType(cardNumber);
    });
    
    _onFormChanged();
  }

  void _onFormChanged() {
    final cardInfo = _createCardInfo();
    final isValid = _paymentService.validateCardInfo(cardInfo);
    
    if (isValid != _isFormValid) {
      setState(() {
        _isFormValid = isValid;
      });
    }
    
    widget.onCardInfoChanged(cardInfo);
  }

  MoyasarCardInfo _createCardInfo() {
    List<String> expiryParts = _expiryController.text.split('/');
    String month = expiryParts.isNotEmpty ? expiryParts[0].trim() : '';
    String year = expiryParts.length > 1 ? expiryParts[1].trim() : '';
    
    return MoyasarCardInfo(
      number: _cardNumberController.text,
      expiryMonth: month,
      expiryYear: year,
      cvc: _cvvController.text,
      name: _nameController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.1),
                      spreadRadius: 1,
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.credit_card,
                      color: Theme.of(context).hintColor, // Replaced ColorResources.getGrayColor(context)
                      size: 24,
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Text(
                      getTranslated('secure_payment_with_moyasar', context)!,
                      style: rubikMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: Colors.black, // Replaced color
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: Dimensions.paddingSizeDefault),
              
              // Card Number Field
              _buildCardNumberField(context),
              
              const SizedBox(height: Dimensions.paddingSizeDefault),
              
              // Expiry and CVV Row
              Row(
                children: [
                  Expanded(child: _buildExpiryField(context)),
                  const SizedBox(width: Dimensions.paddingSizeDefault),
                  Expanded(child: _buildCvvField(context)),
                ],
              ),
              
              const SizedBox(height: Dimensions.paddingSizeDefault),
              
              // Cardholder Name Field
              _buildNameField(context),
              
              const SizedBox(height: Dimensions.paddingSizeLarge),
              
              // Total Amount Display
              _buildTotalAmountDisplay(context),
              
              const SizedBox(height: Dimensions.paddingSizeLarge),
              
              // Pay Button
              _buildPayButton(context),
              
              const SizedBox(height: Dimensions.paddingSizeSmall),
              
              // Powered by Moyasar
              _buildPoweredByMoyasar(context),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCardNumberField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getTranslated('card_number', context)!,
          style: rubikMedium.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        CustomTextFieldWidget(
          controller: _cardNumberController,
          focusNode: _cardNumberFocus,
          nextFocus: _expiryFocus,
          hintText: getTranslated('enter_card_number', context),
          inputType: TextInputType.number,
          // inputFormatters: [
          //   FilteringTextInputFormatter.digitsOnly,
          //   LengthLimitingTextInputFormatter(19), // 16 digits + 3 spaces
          // ],
          suffixIconUrl: Icons.credit_card,
          isShowPrefixIcon: true,
        ),
      ],
    );
  }

  Widget _buildExpiryField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getTranslated('expiry_date', context)!,
          style: rubikMedium.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Colors.black, // Replaced ColorResources.getTextColor(context)
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        CustomTextFieldWidget(
          controller: _expiryController,
          focusNode: _expiryFocus,
          nextFocus: _cvvFocus,
          hintText: 'MM/YY',
          inputType: TextInputType.number,
          // inputFormatters: [
          //   FilteringTextInputFormatter.digitsOnly,
          //   LengthLimitingTextInputFormatter(4),
          //   _ExpiryDateFormatter(),
          // ],
        ),
      ],
    );
  }

  Widget _buildCvvField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getTranslated('cvv', context)!,
          style: rubikMedium.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Colors.black, // Replaced ColorResources.getTextColor(context)
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        CustomTextFieldWidget(
          controller: _cvvController,
          focusNode: _cvvFocus,
          nextFocus: _nameFocus,
          hintText: getTranslated('enter_cvv', context),
          inputType: TextInputType.number,
          isPassword: true,
          // inputFormatters: [
          //   FilteringTextInputFormatter.digitsOnly,
          //   LengthLimitingTextInputFormatter(4),
          // ],
          // obscureText: true,
        ),
      ],
    );
  }

  Widget _buildNameField(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          getTranslated('cardholder_name', context)!,
          style: rubikMedium.copyWith(
            fontSize: Dimensions.fontSizeDefault,
            color: Colors.black, // Replaced ColorResources.getTextColor(context)
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        CustomTextFieldWidget(
          controller: _nameController,
          focusNode: _nameFocus,
          hintText: getTranslated('enter_cardholder_name', context),
          inputType: TextInputType.name,
          capitalization: TextCapitalization.words,
        ),
      ],
    );
  }

  Widget _buildTotalAmountDisplay(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1), // Replaced ColorResources.getPrimaryColor(context).withOpacity(0.1)
        borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            getTranslated('total_amount', context)!,
            style: rubikMedium.copyWith(
              fontSize: Dimensions.fontSizeDefault,
              color: Colors.black, // Replaced ColorResources.getTextColor(context)
            ),
          ),
          Text(
            '${widget.totalAmount.toStringAsFixed(2)} ${getTranslated('currency', context) ?? 'SAR'}',
            style: rubikBold.copyWith(
              fontSize: Dimensions.fontSizeLarge,
              color: Colors.blue, // Replaced ColorResources.getPrimaryColor(context)
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPayButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        onPressed: (_isFormValid && !widget.isLoading) ? widget.onPaymentPressed : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue, // Replaced ColorResources.getPrimaryColor(context)
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          ),
        ),
        child: widget.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                getTranslated('confirm_payment', context)!,
                style: rubikMedium.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }

  Widget _buildPoweredByMoyasar(BuildContext context) {
    return Center(
      child: Text(
        getTranslated('powered_by_moyasar', context)!,
        style: rubikRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall,
          color: Theme.of(context).hintColor, // Replaced ColorResources.getHintColor(context)
        ),
      ),
    );
  }
}

class _ExpiryDateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;
    
    if (text.length == 2 && oldValue.text.length == 1) {
      text = '$text/';
    }
    
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
