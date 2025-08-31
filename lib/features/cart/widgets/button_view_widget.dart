import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/features/checkout/providers/checkout_provider.dart';
import 'package:shineart_user/features/coupon/providers/coupon_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/helper/price_converter_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ButtonViewWidget extends StatelessWidget {
  final double itemPrice;
  final double total;
  final double deliveryCharge;
  final double discount;

  const ButtonViewWidget({
    super.key, required this.itemPrice,
    required this.total,
    required this.deliveryCharge,
    required this.discount,
  });

  @override
  Widget build(BuildContext context) {

    final CheckoutProvider checkoutProvider = Provider.of<CheckoutProvider>(context, listen: false);
    final CouponProvider couponProvider = Provider.of<CouponProvider>(context, listen: false);

    return Container(
      width: Dimensions.webScreenWidth,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      child: CustomButtonWidget(
          btnTxt: getTranslated('proceed_to_checkout', context), onTap: () {
        if(itemPrice < Provider.of<SplashProvider>(context, listen: false).configModel!.minimumOrderValue!) {
          showCustomSnackBar('${getTranslated('minimum_order_amount_is', context)} ${PriceConverterHelper.convertPrice(Provider.of<SplashProvider>(context, listen: false).configModel!.minimumOrderValue)}, ${getTranslated('you_have', context)} ${PriceConverterHelper.convertPrice(itemPrice)} ${getTranslated('in_your_cart', context)}, ${getTranslated('please_add_more_items', context)}.', context);
        } else {
          RouteHelper.getCheckoutRoute(
            context,
            amount: total,
            deliveryCharge: (checkoutProvider.orderType == 'delivery' ? Provider.of<SplashProvider>(context, listen: false).configModel!.deliveryCharge : deliveryCharge) ?? 0.0,
            type: checkoutProvider.orderType,
            discount: discount,
            code: couponProvider.coupon?.code,
            fromCart: true,
            action: RouteAction.push
          );

        }
      }),
    );
  }
}
