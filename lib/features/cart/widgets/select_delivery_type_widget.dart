import 'package:shineart_user/features/cart/providers/cart_provider.dart';
import 'package:shineart_user/features/checkout/providers/checkout_provider.dart';
import 'package:flutter/material.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:provider/provider.dart';

class SelectDeliveryTypeWidget extends StatelessWidget {
  final String value;
  final String? title;
  const SelectDeliveryTypeWidget({super.key, required this.value, required this.title});

  @override
  Widget build(BuildContext context) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return InkWell(
          onTap: () {
            cart.setDeliveryType(value);
            Provider.of<CheckoutProvider>(context, listen: false).setOrderType(value);
          },
          child: Row(
            children: [
              Radio(
                value: value,
                groupValue: cart.deliveryType,
                activeColor: Theme.of(context).primaryColor,
                onChanged: (String? value) {
                  cart.setDeliveryType(value!);
                  Provider.of<CheckoutProvider>(context, listen: false).setOrderType(value);
                },
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Text(title!, style: rubikRegular),
              const SizedBox(width: 5),

            ],
          ),
        );
      },
    );
  }
}
