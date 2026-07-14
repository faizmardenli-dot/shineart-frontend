import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';

/// A clickable banner shown at the top of the parent's "Ongoing" orders
/// tab when one or more sub-account orders are waiting for the parent's
/// approval. Tapping it navigates to the full [PendingApprovalOrdersScreen].
class PendingApprovalBannerWidget extends StatefulWidget {
  const PendingApprovalBannerWidget({super.key});

  @override
  State<PendingApprovalBannerWidget> createState() => _PendingApprovalBannerWidgetState();
}

class _PendingApprovalBannerWidgetState extends State<PendingApprovalBannerWidget> {
  bool _hasFetched = false;

  @override
  void initState() {
    super.initState();
    // Kick off a single fetch the first time the banner mounts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasFetched && mounted) {
        _hasFetched = true;
        Provider.of<OrderProvider>(context, listen: false).getPendingApprovalOrders();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, _) {
        final list = orderProvider.pendingApprovalOrders;
        if (list == null || list.isEmpty) {
          return const SizedBox.shrink();
        }
        final count = list.length;
        return InkWell(
          onTap: () {
            RouteHelper.getPendingApprovalOrdersRoute(context);
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            margin: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall,
              vertical: Dimensions.paddingSizeSmall,
            ),
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              color: ColorResources.colorAmber.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: ColorResources.colorAmber.withValues(alpha: 0.4),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.hourglass_top, color: ColorResources.colorAmber),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        getTranslated('orders_awaiting_approval', context),
                        style: rubikMedium.copyWith(color: ColorResources.colorAmber),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$count ${getTranslated(count > 1 ? 'items' : 'item', context)}',
                        style: rubikRegular.copyWith(
                          color: ColorResources.colorAmber,
                          fontSize: Dimensions.fontSizeSmall,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 16, color: ColorResources.colorAmber),
              ],
            ),
          ),
        );
      },
    );
  }
}
