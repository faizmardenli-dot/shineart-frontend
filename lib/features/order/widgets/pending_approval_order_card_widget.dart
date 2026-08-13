import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/order_model.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/order/widgets/approve_order_dialog_widget.dart';
import 'package:shineart_user/features/order/widgets/reject_order_dialog_widget.dart';
import 'package:shineart_user/helper/date_converter_helper.dart';
import 'package:shineart_user/helper/price_converter_helper.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';

/// One row in the "Orders awaiting your approval" list. Renders the
/// sub-account's identity, the order total / item count, and the three
/// parent actions: Approve, Reject, Edit Quantities.
///
/// The layout adapts to web: on mobile the card is a single stacked
/// column; on desktop it switches to a two-column layout (info on
/// the left, actions on the right) with a larger product thumbnail.
class PendingApprovalOrderCardWidget extends StatelessWidget {
  final OrderModel order;
  const PendingApprovalOrderCardWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final String clientName = order.customer == null
        ? ''
        : '${order.customer!.fName ?? ''} ${order.customer!.lName ?? ''}'.trim();
    final String orderTotal =
        PriceConverterHelper.convertPrice(order.orderAmount);
    final String date = order.createdAt == null
        ? ''
        : DateConverterHelper.isoStringToLocalDateOnly(order.createdAt!);
    final isDesktop = ResponsiveHelper.isDesktop(context);

    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
      padding: EdgeInsets.all(
        isDesktop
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
        borderRadius: BorderRadius.circular(isDesktop ? 12 : 15),
      ),
      child: isDesktop
          ? _DesktopLayout(
              order: order,
              clientName: clientName,
              orderTotal: orderTotal,
              date: date,
            )
          : _MobileLayout(
              order: order,
              clientName: clientName,
              orderTotal: orderTotal,
              date: date,
            ),
    );
  }
}

/// Mobile layout: vertical stack — header / client / date+items /
/// total / first product / action buttons. Matches the original
/// pre-responsive design so existing users see no regression.
class _MobileLayout extends StatelessWidget {
  final OrderModel order;
  final String clientName;
  final String orderTotal;
  final String date;

  const _MobileLayout({
    required this.order,
    required this.clientName,
    required this.orderTotal,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _HeaderRow(order: order, clientName: clientName, isDesktop: false),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        if (clientName.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(
                bottom: Dimensions.paddingSizeExtraSmall),
            child: _KeyValueRow(
              label: getTranslated('client', context),
              value: clientName,
              valueStyle: rubikMedium,
            ),
          ),
        _KeyValueRow(
          label: getTranslated('date', context),
          value: date,
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        _TotalRow(orderTotal: orderTotal),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        _ActionButtons(order: order, isDesktop: false),
      ],
    );
  }
}

/// Desktop layout: two columns. Left = order header + meta + total +
/// product list preview; Right = action buttons stacked vertically.
/// The product list is a small vertical preview (up to 3 items with
/// "+N more" if exceeded) so the parent can see what the order
/// contains without leaving the screen.
class _DesktopLayout extends StatelessWidget {
  final OrderModel order;
  final String clientName;
  final String orderTotal;
  final String date;

  const _DesktopLayout({
    required this.order,
    required this.clientName,
    required this.orderTotal,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    final totalQty = order.totalQuantity ?? 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: order details
        Expanded(
          flex: 7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeaderRow(order: order, clientName: clientName, isDesktop: true),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              if (clientName.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(
                      bottom: Dimensions.paddingSizeSmall),
                  child: _KeyValueRow(
                    label: getTranslated('client', context),
                    value: clientName,
                    valueStyle: rubikMedium,
                  ),
                ),
              _KeyValueRow(
                label: getTranslated('date', context),
                value: date,
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              _TotalRow(orderTotal: orderTotal, isDesktop: true),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Text(
                '$totalQty ${getTranslated(totalQty > 1 ? 'items' : 'item', context)}',
                style: rubikRegular.copyWith(
                  color: ColorResources.colorGrey,
                  fontSize: Dimensions.fontSizeDefault,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeLarge),
        // Right: action buttons stacked vertically
        SizedBox(
          width: 180,
          child: _ActionButtons(order: order, isDesktop: true),
        ),
      ],
    );
  }
}

/// Top row: order id + status pill (+ client name on desktop).
class _HeaderRow extends StatelessWidget {
  final OrderModel order;
  final String clientName;
  final bool isDesktop;
  const _HeaderRow({
    required this.order,
    required this.clientName,
    required this.isDesktop,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          '${getTranslated('order_id', context)} :',
          style: rubikRegular.copyWith(
            fontSize: isDesktop ? Dimensions.fontSizeDefault : null,
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Text(
          order.id.toString(),
          style: rubikBold.copyWith(
            fontSize: isDesktop ? Dimensions.fontSizeLarge : null,
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        _StatusPill(status: order.orderStatus),
      ],
    );
  }
}

/// A small "label : value" row used in the card body.
class _KeyValueRow extends StatelessWidget {
  final String label;
  final String value;
  final TextStyle? valueStyle;
  const _KeyValueRow({
    required this.label,
    required this.value,
    this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(label, style: rubikRegular),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Flexible(
          child: Text(
            value,
            style: valueStyle ?? rubikRegular,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Total amount row. Larger on desktop.
class _TotalRow extends StatelessWidget {
  final String orderTotal;
  final bool isDesktop;
  const _TotalRow({required this.orderTotal, this.isDesktop = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            getTranslated('order_amount', context),
            style: rubikMedium.copyWith(
              fontSize:
                  isDesktop ? Dimensions.fontSizeLarge : Dimensions.fontSizeDefault,
            ),
          ),
          Text(
            orderTotal,
            style: rubikBold.copyWith(
              fontSize: isDesktop
                  ? Dimensions.fontSizeExtraLarge
                  : Dimensions.fontSizeLarge,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status pill (Waiting / Approved / Rejected / etc).
class _StatusPill extends StatelessWidget {
  final String? status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeExtraSmall,
      ),
      decoration: BoxDecoration(
        color: ColorResources.getOrderStatusBackgroundColor(context, status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        getTranslated(status ?? '', context),
        style: rubikRegular.copyWith(
          color: ColorResources.getOrderStatusForegroundColor(context, status),
        ),
      ),
    );
  }
}

/// The three parent actions: Approve, Reject, Edit Quantities.
/// On mobile they're laid out horizontally; on desktop they're
/// stacked vertically with consistent height.
class _ActionButtons extends StatelessWidget {
  final OrderModel order;
  final bool isDesktop;
  const _ActionButtons({required this.order, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final orderProvider = context.watch<OrderProvider>();
    final isBusy = orderProvider.isLoading;
    // Three-tier workflow: once the current user already acted on this order
    // (approved / rejected / edited quantities), the remaining tiers belong to
    // a different approver, so hide the actions on this card too. The card is
    // usually removed by approve/reject, but after an edit the order stays in
    // the pending list with the next tier's status.
    final bool userAlreadyActed = orderProvider.hasUserActedOnOrder(order.id.toString());
    if (userAlreadyActed) {
      return const SizedBox.shrink();
    }

    final approveBtn = CustomButtonWidget(
      btnTxt: getTranslated('approve_order', context),
      backgroundColor: ColorResources.colorGreen,
      height: isDesktop ? 50 : 44,
      fontSize: isDesktop ? Dimensions.fontSizeDefault : Dimensions.fontSizeSmall,
      isLoading: isBusy,
      onTap: () {
        ResponsiveHelper.showDialogOrBottomSheet(
          context,
          ApproveOrderDialogWidget(orderId: order.id.toString()),
        );
      },
    );

    final rejectBtn = CustomButtonWidget(
      btnTxt: getTranslated('reject_order', context),
      backgroundColor: Theme.of(context).colorScheme.error,
      height: isDesktop ? 50 : 44,
      fontSize: isDesktop ? Dimensions.fontSizeDefault : Dimensions.fontSizeSmall,
      isLoading: isBusy,
      onTap: () {
        ResponsiveHelper.showDialogOrBottomSheet(
          context,
          RejectOrderDialogWidget(orderId: order.id.toString()),
        );
      },
    );

    final editBtn = CustomButtonWidget(
      btnTxt: getTranslated('edit_quantities', context),
      backgroundColor: ColorResources.colorAmber,
      height: isDesktop ? 50 : 44,
      fontSize: isDesktop ? Dimensions.fontSizeDefault : Dimensions.fontSizeSmall,
      onTap: () {
        RouteHelper.getEditOrderQuantitiesRoute(
          context,
          order.id!,
          action: RouteAction.push,
        );
      },
    );

    if (isDesktop) {
      return Column(
        children: [
          approveBtn,
          const SizedBox(height: Dimensions.paddingSizeSmall),
          rejectBtn,
          const SizedBox(height: Dimensions.paddingSizeSmall),
          editBtn,
        ],
      );
    }

    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: approveBtn,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: rejectBtn,
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: editBtn,
          ),
        ),
      ],
    );
  }
}
