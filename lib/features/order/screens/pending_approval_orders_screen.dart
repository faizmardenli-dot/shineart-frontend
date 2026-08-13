import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/widgets/no_data_screen.dart';
import 'package:shineart_user/common/models/order_model.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/order/widgets/pending_approval_order_card_widget.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/utill/color_resources.dart';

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
            final List<OrderModel>? orders = orderProvider.pendingApprovalOrders;
            final isLoading = orderProvider.isLoading && orders == null;
            final isDesktop = ResponsiveHelper.isDesktop(context);
            return RefreshIndicator(
              color: Theme.of(context).secondaryHeaderColor,
              backgroundColor: Theme.of(context).primaryColor,
              onRefresh: () => orderProvider.getPendingApprovalOrders(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: isDesktop
                              ? MediaQuery.of(context).size.height - 200
                              : MediaQuery.of(context).size.height - 100,
                        ),
                        child: SizedBox(
                          width: Dimensions.webScreenWidth,
                          child: Column(
                            children: [
                              if (!isLoading &&
                                  orders != null &&
                                  orders.isNotEmpty)
                                _SummaryHeader(count: orders.length),
                              if (isLoading)
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: Dimensions.paddingSizeLarge),
                                  child: Center(
                                      child: CircularProgressIndicator()),
                                )
                              else if (orders == null || orders.isEmpty)
                                NoDataScreen(
                                  image: Images.noOrderImage,
                                  title: getTranslated(
                                    'no_orders_awaiting_approval',
                                    context,
                                  ),
                                  subTitle: getTranslated(
                                    'no_orders_awaiting_approval_subtitle',
                                    context,
                                  ),
                                  showFooter: false,
                                  scrollable: true,
                                )
                              else
                                isDesktop
                                    ? _DesktopGrid(orders: orders)
                                    : _MobileList(orders: orders),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const FooterWebWidget(footerType: FooterType.nonSliver),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Summary banner shown above the list of orders. Gives the parent
/// a quick "how many are pending" count without having to scan the
/// page. Rendered as a horizontal pill on mobile and a wider card on
/// desktop so the visual weight matches the desktop layout.
class _SummaryHeader extends StatelessWidget {
  final int count;
  const _SummaryHeader({required this.count});

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? Dimensions.paddingSizeDefault
            : Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeSmall,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? Dimensions.paddingSizeLarge
            : Dimensions.paddingSizeDefault,
        vertical: isDesktop
            ? Dimensions.paddingSizeDefault
            : Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: ColorResources.colorAmber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ColorResources.colorAmber.withValues(alpha: 0.4),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(
              color: ColorResources.colorAmber.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.hourglass_top,
              color: ColorResources.colorAmber,
              size: isDesktop ? 28 : 22,
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getTranslated('orders_awaiting_approval', context),
                  style: rubikMedium.copyWith(
                    color: ColorResources.colorAmber,
                    fontSize: isDesktop
                        ? Dimensions.fontSizeLarge
                        : Dimensions.fontSizeDefault,
                  ),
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
        ],
      ),
    );
  }
}

/// Mobile list of pending-approval cards. A simple vertical ListView
/// of [PendingApprovalOrderCardWidget]s.
class _MobileList extends StatelessWidget {
  final List<OrderModel> orders;
  const _MobileList({required this.orders});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeSmall,
        vertical: Dimensions.paddingSizeSmall,
      ),
      physics: const NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return PendingApprovalOrderCardWidget(order: orders[index]);
      },
    );
  }
}

/// Two-column grid of pending-approval cards for desktop. The parent
/// account may have many sub-account orders pending, so a single
/// column would either create a long scrolling list or force the
/// cards to stretch awkwardly wide. A 2-col grid keeps each card at
/// a comfortable reading width on a 1440-wide web layout.
class _DesktopGrid extends StatelessWidget {
  final List<OrderModel> orders;
  const _DesktopGrid({required this.orders});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        itemCount: orders.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: Dimensions.paddingSizeSmall,
          crossAxisSpacing: Dimensions.paddingSizeSmall,
          // Card height on the desktop grid. The card no longer
          // embeds a product preview (the parent has to open the
          // dedicated /edit-order-quantities screen to see those),
          // so 320 px is enough for the header / meta / total /
          // stacked action buttons with breathing room. Keep an
          // eye on RTL languages where text wrapping can push the
          // layout taller.
          mainAxisExtent: 320,
        ),
        itemBuilder: (context, index) {
          return PendingApprovalOrderCardWidget(order: orders[index]);
        },
      ),
    );
  }
}
