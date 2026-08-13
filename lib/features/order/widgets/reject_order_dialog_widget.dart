import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';

/// Confirmation dialog for the supervisor/manager to reject a client's
/// order. Includes an optional reason text field — the backend appends
/// the reason to the order's note and drops the order to `canceled`.
class RejectOrderDialogWidget extends StatefulWidget {
  final String orderId;
  const RejectOrderDialogWidget({super.key, required this.orderId});

  @override
  State<RejectOrderDialogWidget> createState() => _RejectOrderDialogWidgetState();
}

class _RejectOrderDialogWidgetState extends State<RejectOrderDialogWidget> {
  final TextEditingController _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Dimensions.radiusSizeDefault),
          ),
          child: Container(
            width: ResponsiveHelper.isDesktop(context)
                ? (Dimensions.webScreenWidth / 2)
                : MediaQuery.sizeOf(context).width,
            padding: const EdgeInsets.symmetric(
              vertical: Dimensions.paddingSizeLarge,
              horizontal: Dimensions.paddingSizeSmall,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.topRight,
                  child: InkWell(
                    onTap: () => Navigator.pop(context),
                    child: Icon(Icons.cancel,
                        color: Theme.of(context).colorScheme.error),
                  ),
                ),
                Icon(Icons.cancel_outlined,
                    size: 50, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                Text(
                  getTranslated('reject_order_confirm', context),
                  style: rubikBold.copyWith(
                    fontSize: Dimensions.fontSizeExtraLarge,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                // Optional rejection reason
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: Dimensions.paddingSizeSmall),
                  child: Directionality(
                    textDirection: Localizations.localeOf(context).languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr,
                    child: TextField(
                    controller: _reasonController,
                    maxLines: 3,
                    textInputAction: TextInputAction.newline,
                    decoration: InputDecoration(
                      hintText: getTranslated('rejection_reason', context),
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusSizeDefault),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: Dimensions.paddingSizeSmall,
                        vertical: Dimensions.paddingSizeSmall,
                      ),
                    ),
                  ),
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: SizedBox(
                        width: ResponsiveHelper.isDesktop(context) ? 120 : null,
                        child: CustomButtonWidget(
                          backgroundColor:
                              Theme.of(context).disabledColor.withValues(alpha: 0.2),
                          btnTxt: getTranslated('no', context),
                          style: rubikMedium.copyWith(
                            color: Theme.of(context).textTheme.titleMedium?.color,
                            fontSize: Dimensions.fontSizeLarge,
                          ),
                          onTap: () => Navigator.pop(context),
                        ),
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeDefault),
                    Flexible(
                      child: SizedBox(
                        width: ResponsiveHelper.isDesktop(context) ? 120 : null,
                        child: CustomButtonWidget(
                          backgroundColor: Theme.of(context).colorScheme.error,
                          isLoading: orderProvider.isLoading,
                          btnTxt: getTranslated('yes', context),
                          onTap: () {
                            final reason = _reasonController.text.trim();
                            orderProvider.rejectOrder(
                              widget.orderId,
                              (String message, bool isSuccess, String orderID) {
                                Navigator.pop(context);
                                if (isSuccess) {
                                  showCustomSnackBar(message, context,
                                      isError: false);
                                } else {
                                  showCustomSnackBar(message, context,
                                      isError: true);
                                }
                              },
                              reason: reason.isEmpty ? null : reason,
                            );
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
