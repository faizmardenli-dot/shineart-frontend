import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/no_data_screen.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/order/widgets/pending_approval_order_card_widget.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';

/// "Orders awaiting your approval" — the new section on the parent's
/// account. Lists all sub-account orders that are stuck in
/// `waiting_for_approval`. Each card has approve / reject / edit actions
/// (see [PendingApprovalOrderCardWidget]).
class PendingApprovalOrdersScreen extends StatefulWidget {
  const PendingApprovalOrdersScreen({super.key});

  @override
  State<PendingApprovalOrdersScreen> createState() => _PendingApprovalOrdersScreenState();
}

class _PendingApprovalOrdersScreenState extends State<PendingApprovalOrdersScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch on first build; the Consumer will redraw as state updates.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OrderProvider>(context, listen: false).getPendingApprovalOrders();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('orders_awaiting_approval', context),
      ),
      body: SafeArea(
        child: Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            final orders = orderProvider.pendingApprovalOrders;
            final isLoading = orderProvider.isLoading && orders == null;
            return RefreshIndicator(
              color: Theme.of(context).secondaryHeaderColor,
              backgroundColor: Theme.of(context).primaryColor,
              onRefresh: () => orderProvider.getPendingApprovalOrders(),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: ResponsiveHelper.isDesktop(context)
                        ? MediaQuery.of(context).size.height - 200
                        : MediaQuery.of(context).size.height - 100,
                  ),
                  child: SizedBox(
                    width: Dimensions.webScreenWidth,
                    child: isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : (orders == null || orders.isEmpty)
                            ? NoDataScreen(
                                image: Images.noOrderImage,
                                title: getTranslated(
                                  'no_orders_awaiting_approval',
                                  context,
                                ),
                                subTitle: getTranslated(
                                  'no_orders_awaiting_approval_subtitle',
                                  context,
                                ),
                                showFooter: true,
                                scrollable: true,
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.all(
                                    Dimensions.paddingSizeSmall),
                                physics: const AlwaysScrollableScrollPhysics(),
                                itemCount: orders.length,
                                itemBuilder: (context, index) {
                                  return PendingApprovalOrderCardWidget(
                                    order: orders[index],
                                  );
                                },
                              ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
