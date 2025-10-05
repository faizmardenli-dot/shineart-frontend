// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../localization/language_constrants.dart';
import '../../../utill/color_resources.dart'; // Keep import for now, though methods are replaced
import '../../../utill/dimensions.dart';
import '../../../utill/styles.dart';
import '../providers/checkout_provider.dart';

class MoyasarPaymentWidget extends StatelessWidget {
  final VoidCallback onTap;
  final bool isSelected;

  const MoyasarPaymentWidget({
    super.key,
    required this.onTap,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue.withOpacity(0.05) : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          border: Border.all(
            color: isSelected 
                ? Colors.blue // Replaced ColorResources.getPrimaryColor(context)
                : Theme.of(context).hintColor.withOpacity(0.2),
            width: isSelected ? 2 : 1,
          ),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: Dimensions.paddingSizeDefault,
          vertical: Dimensions.paddingSizeDefault,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                // Moyasar Icon
                Container(
                  height: 40,
                  width: 40,
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1), // Replaced ColorResources.getPrimaryColor(context).withOpacity(0.1)
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.credit_card,
                    color: Colors.blue, // Replaced ColorResources.getPrimaryColor(context)
                    size: 24,
                  ),
                ),
                
                const SizedBox(width: Dimensions.paddingSizeDefault),
                
                // Payment Method Info
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      getTranslated('pay_with_moyasar', context),
                      style: rubikMedium.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                        color: Colors.black, // Replaced ColorResources.getTextColor(context)
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      getTranslated('credit_debit_card', context)!,
                      style: rubikRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).hintColor, // Replaced ColorResources.getHintColor(context)
                      ),
                    ),
                  ],
                ),
              ],
            ),
            
            // Selection Indicator
            Container(
              height: 20,
              width: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected 
                    ? Colors.blue // Replaced ColorResources.getPrimaryColor(context)
                    : Colors.transparent,
                border: Border.all(
                  color: isSelected 
                      ? Colors.blue // Replaced ColorResources.getPrimaryColor(context)
                      : Theme.of(context).disabledColor,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 14,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
