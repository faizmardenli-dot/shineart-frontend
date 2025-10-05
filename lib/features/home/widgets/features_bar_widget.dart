import 'package:flutter/material.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';

class FeaturesBarWidget extends StatelessWidget {
  const FeaturesBarWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveHelper.isDesktop(context) ? Container(
      padding: const EdgeInsets.symmetric(vertical: 0),
      color: Colors.grey.shade200,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            height: 130,
            child: Row(
              children: [
                SizedBox(width: 30,),
                Icon(Icons.local_shipping, size: 50, color: Theme.of(context).primaryColor),
                SizedBox(width: Dimensions.paddingSizeSmall),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(getTranslated('next_day_delivery', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                    Text(getTranslated('next_day_delivery_subtitle', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                  ],
                )
              ],
            ),
          ),
          Container(
            height: 130,
            decoration: BoxDecoration(
              border: Border(
              left: Directionality.of(context) == TextDirection.ltr
                ? BorderSide(color: Colors.grey.shade300, width: 2)
                : BorderSide.none,
              right: Directionality.of(context) == TextDirection.rtl
                ? BorderSide(color: Colors.grey.shade300, width: 2)
                : BorderSide.none,
              ),
            ),
            child: Row(
              children: [
                SizedBox(width: 60,),

                Icon(Icons.inventory_rounded, size: 50, color: Theme.of(context).primaryColor),
                SizedBox(width: Dimensions.paddingSizeSmall),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(getTranslated('more_than_8000_items', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                    Text(getTranslated('more_than_8000_items_subtitle', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                  ],
                )
              ],
            ),
          ),
          Container(
            height: 130,
            decoration: BoxDecoration(
              border: Border(
              left: Directionality.of(context) == TextDirection.ltr
                ? BorderSide(color: Colors.grey.shade300, width: 2)
                : BorderSide.none,
              right: Directionality.of(context) == TextDirection.rtl
                ? BorderSide(color: Colors.grey.shade300, width: 2)
                : BorderSide.none,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: 60,),

                Icon(Icons.card_giftcard, size: 50, color: Theme.of(context).primaryColor),
                SizedBox(width: Dimensions.paddingSizeSmall),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(getTranslated('corporate_discount', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                    Text(getTranslated('corporate_discount_subtitle', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                  ],
                )
              ],
            ),
          ),
          Container(
            height: 130,
            decoration: BoxDecoration(
              border: Border(
              left: Directionality.of(context) == TextDirection.ltr
                ? BorderSide(color: Colors.grey.shade300, width: 2)
                : BorderSide.none,
              right: Directionality.of(context) == TextDirection.rtl
                ? BorderSide(color: Colors.grey.shade300, width: 2)
                : BorderSide.none,
              ),
            ),
            child: Row(
              children: [
                SizedBox(width: 50,),

                Icon(Icons.verified, size: 50, color: Theme.of(context).primaryColor),
                SizedBox(width: Dimensions.paddingSizeSmall),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(getTranslated('years_of_experience', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
                    Text(getTranslated('years_of_experience_subtitle', context), style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                  ],
                ),
                SizedBox(width: 100,),

              ],
            ),
          ),
        ],
      ),
    ) : const SizedBox();
  }
}
