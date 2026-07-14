import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/order_model.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/order/widgets/approve_order_dialog_widget.dart';
import 'package:shineart_user/features/order/widgets/reject_order_dialog_widget.dart';
import 'package:shineart_user/helper/date_converter_helper.dart';
import 'package:shineart_user/helper/price_converter_helper.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';

/// One row in the "Orders awaiting your approval" list. Renders the
/// sub-account's identity, the order total / item count, and the three
/// parent actions: Approve, Reject, Edit Quantities.
class PendingApprovalOrderCardWidget extends StatelessWidget {
  final OrderModel order;
  const PendingApprovalOrderCardWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final String subAccountName = order.customer == null
        ? ''
        : '${order.customer!.fName ?? ''} ${order.customer!.lName ?? ''}'.trim();
    final String orderTotal =
        PriceConverterHelper.convertPrice(order.orderAmount);
    final String date = order.createdAt == null
        ? ''
        : DateConverterHelper.isoStringToLocalDateOnly(order.createdAt!);

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: EdgeInsets.all(
        ResponsiveHelper.isDesktop(context)
            ? Dimensions.paddingSizeExtraLarge
            : Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.grey[300]!,
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top row: order id, sub-account name, status pill
          Row(
            children: [
              Text(
                '${getTranslated('order_id', context)} :',
                style: rubikRegular,
              ),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Text(order.id.toString(), style: rubikBold),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              _statusPill(context),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          if (subAccountName.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeExtraSmall),
              child: Row(
                children: [
                  Text(
                    '${getTranslated('sub_account', context)} :',
                    style: rubikRegular,
                  ),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  Flexible(
                    child: Text(subAccountName, style: rubikMedium),
                  ),
                ],
              ),
            ),
          Row(
            children: [
              Text('${getTranslated('date', context)} :', style: rubikRegular),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Text(date, style: rubikRegular),
              const SizedBox(width: Dimensions.paddingSizeDefault),
              Text(
                '${order.totalQuantity ?? 0} ${getTranslated(
                  (order.totalQuantity ?? 0) > 1 ? 'items' : 'item',
                  context,
                )}',
                style: rubikRegular.copyWith(color: ColorResources.colorGrey),
              ),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          // Total amount
          Row(
            children: [
              Text(
                getTranslated('order_amount', context),
                style: rubikRegular,
              ),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Text(orderTotal, style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            ],
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          // First product preview (if available)
          if (order.details != null && order.details!.isNotEmpty)
            _firstProductRow(context),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          // Action buttons
          _actionButtons(context),
        ],
      ),
    );
  }

  Widget _statusPill(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      decoration: BoxDecoration(
        color: ColorResources.getOrderStatusBackgroundColor(context, order.orderStatus),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        getTranslated(order.orderStatus ?? '', context),
        style: rubikRegular.copyWith(
          color: ColorResources.getOrderStatusForegroundColor(context, order.orderStatus),
        ),
      ),
    );
  }

  Widget _firstProductRow(BuildContext context) {
    final first = order.details!.first;
    final product = first.productDetails;
    String imageUrl = Images.placeholderLight;
    if (product != null && product.image != null && product.image!.isNotEmpty) {
      imageUrl = product.image!.first;
    }
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: CustomImageWidget(
            image: imageUrl,
            width: 50,
            height: 50,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product?.name ?? '',
                style: rubikMedium,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                'x${first.quantity ?? 0}',
                style: rubikRegular.copyWith(color: ColorResources.colorGrey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionButtons(BuildContext context) {
    final isBusy = context.watch<OrderProvider>().isLoading;
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: CustomButtonWidget(
              btnTxt: getTranslated('approve_order', context),
              backgroundColor: ColorResources.colorGreen,
              height: 44,
              fontSize: Dimensions.fontSizeSmall,
              isLoading: isBusy,
              onTap: () {
                ResponsiveHelper.showDialogOrBottomSheet(
                  context,
                  ApproveOrderDialogWidget(orderId: order.id.toString()),
                );
              },
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: CustomButtonWidget(
              btnTxt: getTranslated('reject_order', context),
              backgroundColor: Theme.of(context).colorScheme.error,
              height: 44,
              fontSize: Dimensions.fontSizeSmall,
              isLoading: isBusy,
              onTap: () {
                ResponsiveHelper.showDialogOrBottomSheet(
                  context,
                  RejectOrderDialogWidget(orderId: order.id.toString()),
                );
              },
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: CustomButtonWidget(
              btnTxt: getTranslated('edit_quantities', context),
              backgroundColor: ColorResources.colorAmber,
              height: 44,
              fontSize: Dimensions.fontSizeSmall,
              onTap: () {
                RouteHelper.getEditOrderQuantitiesRoute(
                  context,
                  order.id!,
                  action: RouteAction.push,
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
