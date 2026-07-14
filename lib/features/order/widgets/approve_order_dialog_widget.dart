import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/widgets/custom_alert_dialog_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/color_resources.dart';

/// Confirmation dialog for the parent account to approve a sub-account's
/// order. On confirm, calls [OrderProvider.approveOrder] and dismisses the
/// dialog. Shows a spinner while the request is in flight.
class ApproveOrderDialogWidget extends StatelessWidget {
  final String orderId;
  const ApproveOrderDialogWidget({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        return CustomAlertDialogWidget(
          title: getTranslated('approve_order_confirm', context),
          icon: Icons.check_circle_outline,
          iconColor: ColorResources.colorGreen,
          isLoading: orderProvider.isLoading,
          onPressRight: () {
            orderProvider.approveOrder(orderId, (String message, bool isSuccess, String orderID) {
              Navigator.pop(context);
              if (isSuccess) {
                showCustomSnackBar(message, context, isError: false);
              } else {
                showCustomSnackBar(message, context, isError: true);
              }
            });
          },
        );
      },
    );
  }
}
