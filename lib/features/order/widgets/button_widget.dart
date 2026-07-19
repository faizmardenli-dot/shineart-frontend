import 'package:shineart_user/common/models/order_details_model.dart';
import 'package:shineart_user/features/auth/providers/auth_provider.dart';
import 'package:shineart_user/features/order/widgets/approve_order_dialog_widget.dart';
import 'package:shineart_user/features/order/widgets/reject_order_dialog_widget.dart';
import 'package:shineart_user/features/profile/providers/profile_provider.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/product/providers/product_provider.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_alert_dialog_widget.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ButtonWidget extends StatelessWidget {
  final OrderProvider order;
  const ButtonWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final ProductProvider productProvider = Provider.of<ProductProvider>(context, listen: false);
    final bool isLoggedIn = Provider.of<AuthProvider>(context, listen: false).isLoggedIn();


    // Sub-account approval workflow: the parent must be able to act on a
    // sub-account's `waiting_for_approval` order. We detect that case with
    // TWO conditions:
    //   1. orderStatus == 'waiting_for_approval', AND
    //   2. the order's `customer.id` is different from the currently
    //      logged-in user's id (otherwise the sub-account would see the
    //      approval buttons on their own order).
    // The "no customer field" branch (status set on a normal order) is
    // already hidden by the customer != null check.
    final trackModel = order.trackModel;
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final int? currentUserId = authProvider.isLoggedIn()
        ? profileProvider.userInfoModel?.id
        : null;
    final int? orderCustomerId = trackModel?.customer?.id;
    final bool isParentViewingSubAccountOrder =
        trackModel != null &&
            trackModel.orderStatus == 'waiting_for_approval' &&
            orderCustomerId != null &&
            currentUserId != null &&
            orderCustomerId != currentUserId;

    return Column(
      children: [
        // ---------- Parent approval action buttons ----------
        // Visible only when the parent account is viewing a sub-account's
        // `waiting_for_approval` order. Cancel / Track / Review are all
        // hidden in this case (the sub-account cannot cancel until
        // approved, and there's nothing to track / review yet).
        if (isParentViewingSubAccountOrder) ...[
          // Reject (full-width, primary destructive)
          Center(
            child: Container(
              width: Dimensions.webScreenWidth,
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: CustomButtonWidget(
                radius: Dimensions.radiusSizeFifty,
                btnTxt: getTranslated('reject_order', context),
                backgroundColor: Theme.of(context).colorScheme.error,
                onTap: () {
                  ResponsiveHelper.showDialogOrBottomSheet(
                    context,
                    RejectOrderDialogWidget(orderId: '${trackModel.id}'),
                  );
                },
              ),
            ),
          ),
          // Approve + Edit Quantities side-by-side
          Center(
            child: SizedBox(
              width: Dimensions.webScreenWidth,
              child: Row(children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CustomButtonWidget(
                      radius: Dimensions.radiusSizeFifty,
                      btnTxt: getTranslated('approve_order', context),
                      backgroundColor: ColorResources.colorGreen,
                      onTap: () {
                        ResponsiveHelper.showDialogOrBottomSheet(
                          context,
                          ApproveOrderDialogWidget(orderId: '${trackModel.id}'),
                        );
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    child: CustomButtonWidget(
                      radius: Dimensions.radiusSizeFifty,
                      btnTxt: getTranslated('edit_quantities', context),
                      backgroundColor: ColorResources.colorAmber,
                      onTap: () {
                        // Pop the order-details screen and navigate to the
                        // edit-quantities screen for this order. The edit
                        // screen reads `orderProvider.trackModel.details` so
                        // it must be loaded — it is, by the time the user
                        // sees these buttons.
                        RouteHelper.getEditOrderQuantitiesRoute(
                          context,
                          trackModel.id!,
                          action: RouteAction.push,
                        );
                      },
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ],

        !order.showCancelled && !isParentViewingSubAccountOrder ? Center(
          child: SizedBox(
            width: Dimensions.webScreenWidth,
            child: Row(children: [
              order.trackModel!.orderStatus == 'pending' ? Expanded(child: Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(1, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(50), side: BorderSide(width: 2, color: Theme.of(context).hintColor.withValues(alpha: 0.4))),
                  ),
                  onPressed: () {


                    ResponsiveHelper.showDialogOrBottomSheet(context, Consumer<OrderProvider>(
                      builder: (context, orderProvider, _) {
                        return CustomAlertDialogWidget(
                          title: getTranslated('are_you_sure_to_cancel', context),
                          icon: Icons.contact_support_outlined,
                          isLoading: orderProvider.isLoading,
                          onPressRight: (){
                            orderProvider.cancelOrder('${order.trackModel!.id}', (String message, bool isSuccess, String orderID) {
                              Navigator.pop(context);

                              if (isSuccess) {
                                productProvider.getLatestProductList(1, isUpdate: true);
                                orderProvider.getOrderList(context);
                                showCustomSnackBar('$message. Order ID: $orderID', context, isError: false);
                              } else {
                                showCustomSnackBar(message, context);
                              }
                            });
                          },

                        );
                      }
                    ));
                  },
                  child: Text(getTranslated('cancel_order', context), style: rubikRegular.copyWith(
                    color: Theme.of(context).hintColor.withValues(alpha: 0.4),
                    fontSize: Dimensions.fontSizeLarge,
                  )),
                ),
              )) : const SizedBox(),

            ]),
          ),
        ) :
        Container(
          width: Dimensions.webScreenWidth,
          height: 50,
          margin: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(width: 2, color: Theme.of(context).primaryColor),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(getTranslated('order_cancelled', context), style: rubikBold.copyWith(color: Theme.of(context).primaryColor)),
        ),

        (order.trackModel!.orderStatus == 'confirmed' || order.trackModel!.orderStatus == 'processing'
            || order.trackModel!.orderStatus == 'out_for_delivery') && !isParentViewingSubAccountOrder ? Center(
          child: Container(
            width: Dimensions.webScreenWidth,
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CustomButtonWidget(
              radius: Dimensions.radiusSizeFifty,
              btnTxt: getTranslated('track_order', context),
              onTap: () {
                RouteHelper.getOrderTrackingRoute(context, order.trackModel!.id,null, action: RouteAction.push);
              },
            ),
          ),
        ) : const SizedBox(),
        if(order.trackModel!.deliveryMan != null && (order.trackModel!.orderStatus != 'delivered') && isLoggedIn && !isParentViewingSubAccountOrder)
          Center(
            child: Container(
              width:  double.infinity ,
              padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
              child: CustomButtonWidget(
                radius: Dimensions.radiusSizeFifty,
                  btnTxt: getTranslated('chat_with_delivery_man', context), onTap: (){

                RouteHelper.getChatRoute(context,
                  orderId: order.trackModel?.id,
                  userName: "${order.trackModel?.deliveryMan?.fName ??"" } ${order.trackModel?.deliveryMan?.lName??"" }",
                  profileImage: order.trackModel?.deliveryMan?.image ?? "",
                  action: RouteAction.push,
                );
              }),
            ),
          ),

        (order.trackModel!.orderStatus == 'delivered' && order.trackModel!.orderType != 'pos') && isLoggedIn && !isParentViewingSubAccountOrder ? Center(
          child: Container(
            width: Dimensions.webScreenWidth,
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: CustomButtonWidget(
              radius: Dimensions.radiusSizeFifty,
              btnTxt: getTranslated('review', context),
              onTap: () {

                RouteHelper.getRateReviewRoute(context,
                  order.trackModel!.id.toString(),
                  order.trackModel!.deliveryMan!,
                  _getOrderDetailsList(orderList: order.orderDetails),
                  action: RouteAction.push,
                );


              },
            ),
          ),
        ) : const SizedBox(),
      ],
    );
  }

  List<OrderDetailsModel> _getOrderDetailsList({required  List<OrderDetailsModel>? orderList}){
    List<OrderDetailsModel> orderDetailsList = [];
    List<int?> orderIdList = [];

    if(orderList != null){
      for (OrderDetailsModel orderDetails in orderList) {
        if(orderDetails.productDetails != null) {
          if(!orderIdList.contains(orderDetails.productDetails!.id)) {
            orderDetailsList.add(orderDetails);
            orderIdList.add(orderDetails.productDetails!.id);
          }
        }
      }
    }
    return orderDetailsList;
  }
}