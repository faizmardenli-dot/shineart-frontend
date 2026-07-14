import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/widgets/custom_alert_dialog_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';

/// Confirmation dialog for the parent account to reject a sub-account's
/// order. Includes an optional multi-line text field for the rejection
/// reason, which is sent to the backend (and appended to order_note).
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
        return CustomAlertDialogWidget(
          title: getTranslated('reject_order_confirm', context),
          icon: Icons.cancel_outlined,
          iconColor: Theme.of(context).colorScheme.error,
          isLoading: orderProvider.isLoading,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _reasonController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    labelText: getTranslated('rejection_reason', context),
                    border: const OutlineInputBorder(),
                  ),
                  style: rubikRegular,
                ),
              ],
            ),
          ),
          onPressRight: () {
            orderProvider.rejectOrder(
              widget.orderId,
              (String message, bool isSuccess, String orderID) {
                Navigator.pop(context);
                if (isSuccess) {
                  showCustomSnackBar(message, context, isError: false);
                } else {
                  showCustomSnackBar(message, context, isError: true);
                }
              },
              reason: _reasonController.text,
            );
          },
        );
      },
    );
  }
}
