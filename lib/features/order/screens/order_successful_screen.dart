import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/common/widgets/custom_pop_scope_widget.dart';
import 'package:shineart_user/common/widgets/custom_shadow_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/main.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:flutter/material.dart';

class OrderSuccessfulScreen extends StatelessWidget {
  final String? orderID;
  final int status;
  const OrderSuccessfulScreen({super.key, required this.orderID, required this.status});

  @override
  Widget build(BuildContext context) {

    final size = MediaQuery.of(context).size;
    // Sub-account approval workflow: the just-placed order may be waiting
    // for the parent account to approve it. In that case we surface a banner
    // and route the user back home (no trackable order yet).
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final bool requiresApproval = orderProvider.lastPlacedOrderRequiresApproval;
    final String? lastPlacedId = orderProvider.lastPlacedOrderId;
    // Only show the banner if the most recent place-order is THIS order, to
    // avoid stale state bleeding into a re-entry on the success screen.
    final bool showApprovalBanner =
        requiresApproval && lastPlacedId == orderID;

    return CustomPopScopeWidget(
      onPopInvoked: (){
        Future.delayed(const Duration(milliseconds: 100)).then((_){
          RouteHelper.getDashboardRoute(Get.context!,'home', action: RouteAction.pushNamedAndRemoveUntil);
        });

      },
      child: Scaffold(
        appBar: CustomAppBarWidget(
          onBackPressed: (){
            RouteHelper.getDashboardRoute(context,'home', action: RouteAction.pushNamedAndRemoveUntil);
          },
        ),
        body: CustomScrollView(slivers: [
          SliverToBoxAdapter(child: Center(child: SizedBox(
            width: Dimensions.webScreenWidth,
            child: Column(
              mainAxisAlignment: ResponsiveHelper.isDesktop(context) ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Padding(
                  padding: ResponsiveHelper.isDesktop(context) ? const EdgeInsets.all(Dimensions.paddingSizeLarge) : const EdgeInsets.all(8.0),
                  child: Center(child: CustomShadowWidget(
                    isActive: ResponsiveHelper.isDesktop(context),
                    child: Container(
                      constraints: BoxConstraints(minHeight: !ResponsiveHelper.isDesktop(context) && size.height < 600 ? size.height : size.height - 400),
                      width: Dimensions.webScreenWidth,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Container(
                          height: 100, width: 100,
                          decoration: BoxDecoration(
                            color: Theme.of(context).primaryColor.withValues(alpha: 0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            status == 0 ? Icons.check_circle : status == 1 ? Icons.sms_failed : Icons.cancel,
                            color: Theme.of(context).primaryColor, size: 80,
                          ),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeLarge),

                        Text(
                          getTranslated(status == 0 ? 'order_placed_successfully' : status == 1 ? 'payment_failed' : 'payment_cancelled', context),
                          style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),

                        if(status == 0) Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('${getTranslated('order_id', context)}:', style: rubikRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
                          const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                          Text(orderID!, style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
                        ]),

                        // Sub-account approval banner
                        if(showApprovalBanner) ...[
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                            decoration: BoxDecoration(
                              color: ColorResources.colorAmber.withValues(alpha: 0.10),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: ColorResources.colorAmber.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.hourglass_top,
                                    color: ColorResources.colorAmber),
                                const SizedBox(width: Dimensions.paddingSizeSmall),
                                Expanded(
                                  child: Text(
                                    getTranslated(
                                        'order_pending_approval_banner', context),
                                    style: rubikRegular.copyWith(
                                      color: ColorResources.colorAmber,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 30),

                        SizedBox(
                          width: ResponsiveHelper.isDesktop(context) ? 400 : size.width,
                          child: Padding(
                            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                            child: CustomButtonWidget(
                              // When the order is awaiting parent approval, the
                              // sub-account cannot track or cancel it. Send
                              // them back to the home page instead.
                              btnTxt: getTranslated(
                                status == 0 && !showApprovalBanner
                                    ? 'track_order'
                                    : 'back_home',
                                context,
                              ),
                              onTap: () {
                                if (status == 0 && !showApprovalBanner) {
                                  context.go(RouteHelper.getOrderTrackingRoute(
                                      context, int.parse(orderID!), null,
                                      action: RouteAction.pushReplacement));
                                } else {
                                  // Clear the last-placed-order state so the
                                  // banner doesn't reappear on a stale visit.
                                  orderProvider.clearLastPlacedOrder();
                                  RouteHelper.getMainRoute(context,
                                      action: RouteAction.pushNamedAndRemoveUntil);
                                }
                              },
                            ),
                          ),
                        ),
                      ]),
                    ),
                  )),
                ),
              ],
            ),
          ))),

          const FooterWebWidget(footerType: FooterType.sliver),
        ]),
      ),
    );
  }
}
