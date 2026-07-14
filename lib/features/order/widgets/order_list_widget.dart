import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/features/order/widgets/order_item_widget.dart';
import 'package:shineart_user/features/order/widgets/pending_approval_banner_widget.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:flutter/material.dart';
import 'package:shineart_user/common/models/order_model.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/common/widgets/no_data_screen.dart';
import 'package:shineart_user/features/order/widgets/order_shimmer_widget.dart';
import 'package:provider/provider.dart';

class OrderListWidget extends StatelessWidget {
  final bool isRunning;
  const OrderListWidget({super.key, required this.isRunning});

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Consumer<OrderProvider>(
        builder: (context, order, index) {
          List<OrderModel>? orderList;
          if(order.runningOrderList != null) {
            orderList = isRunning ? order.runningOrderList!.reversed.toList() : order.historyOrderList!.reversed.toList();
          }

          return orderList != null ? orderList.isNotEmpty ? RefreshIndicator(
            color: Theme.of(context).secondaryHeaderColor,
            onRefresh: () async {
              final orderProvider = Provider.of<OrderProvider>(context, listen: false);
              await orderProvider.getOrderList(context);
              // Also refresh the pending-approval list so the banner above
              // shows the current count of sub-account orders awaiting action.
              await orderProvider.getPendingApprovalOrders();
            },
            backgroundColor: Theme.of(context).primaryColor,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  // Sub-account approval workflow: when the parent is viewing
                  // the running list, show a banner linking to the dedicated
                  // "pending approval" screen if any sub-account orders are
                  // waiting for their decision.
                  if (isRunning) const PendingApprovalBannerWidget(),
                  Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: !ResponsiveHelper.isDesktop(context) && height < 600 ? height : height - 450),
                      child: SizedBox(
                        width: Dimensions.webScreenWidth,
                        child: ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeSmall),
                          itemCount: orderList.length,
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemBuilder: (context, index) {
                            return  Padding(
                              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                              child: OrderItemWidget(orderList: orderList, index: index, isRunning : isRunning),
                            );
                          },
                        ),
                      ),
                    ),
                  ),

                  const FooterWebWidget(footerType: FooterType.nonSliver),

                ],
              ),
            ),
          ) : NoDataScreen(
            image: Images.noOrderImage ,
            title: getTranslated('no_order_history_available', context),
            subTitle: getTranslated('buy_something_to_see', context),
            showFooter: true,
            scrollable: true,
          ) : const OrderShimmerWidget();
        },
      ),
    );
  }
}


