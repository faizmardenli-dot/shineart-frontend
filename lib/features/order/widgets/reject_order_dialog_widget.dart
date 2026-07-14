import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/widgets/custom_alert_dialog_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';

/// Plain confirmation dialog for the parent account to reject a
/// sub-account's order. No reason field — the user just confirms reject
/// and the backend drops the order to `canceled`.
class RejectOrderDialogWidget extends StatelessWidget {
  final String orderId;
  const RejectOrderDialogWidget({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        return CustomAlertDialogWidget(
          title: getTranslated('reject_order_confirm', context),
          icon: Icons.cancel_outlined,
          iconColor: Theme.of(context).colorScheme.error,
          isLoading: orderProvider.isLoading,
          onPressRight: () {
            orderProvider.rejectOrder(
              orderId,
              (String message, bool isSuccess, String orderID) {
                Navigator.pop(context);
                if (isSuccess) {
                  showCustomSnackBar(message, context, isError: false);
                } else {
                  showCustomSnackBar(message, context, isError: true);
                }
              },
            );
          },
        );
      },
    );
  }
}
