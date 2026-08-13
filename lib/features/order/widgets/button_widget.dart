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
    // Three-tier approval workflow: the approver (supervisor or manager)
    // viewing an order that is waiting for their approval tier. We can't tell
    // from the order payload alone who is looking at it (the backend returns
    // the order's `customer` field for the client who placed it, and the client
    // themselves also opens their own orders in this same status). The safe
    // gate is: show the approval actions only when the order is in a
    // waiting-for-approval status AND the order's customer id is DIFFERENT from
    // the currently-logged-in user's id. If the user IS the client,
    // customer.id == self.id and the actions are hidden.
    final profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final trackModel = order.trackModel;
    final int? selfId = profileProvider.userInfoModel?.id;
    final int? orderCustomerId = trackModel?.customer?.id;
    final bool isWaitingApproval =
        trackModel != null &&
            (trackModel.orderStatus == 'waiting_for_approval' ||
                trackModel.orderStatus == 'waiting_for_supervisor_approval' ||
                trackModel.orderStatus == 'waiting_for_manager_approval');
    // The waiting status alone is not enough: after a supervisor approves,
    // the order moves to `waiting_for_manager_approval` and the buttons must
    // disappear for that supervisor (it is no longer their turn). We track
    // the order ids this user already acted on so their own approval actions
    // are hidden for the remaining tiers while other approvers still get them.
    final bool userAlreadyActed =
        trackModel != null && order.hasUserActedOnOrder('${trackModel.id}');
    final bool isApproverViewingClientOrder =
        isWaitingApproval &&
            !userAlreadyActed &&
            orderCustomerId != null &&
            selfId != null &&
            orderCustomerId != selfId;

    return Column(
      children: [
        // ---------- Approver action buttons ----------
        // Visible only when a supervisor or manager is viewing a client's
        // order that is waiting for their approval tier. Cancel / Track /
        // Review are all hidden in this case (the client cannot cancel
        // until approved, and there's nothing to track / review yet).
        if (isApproverViewingClientOrder) ...[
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

        !order.showCancelled && !isApproverViewingClientOrder ? Center(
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
            || order.trackModel!.orderStatus == 'out_for_delivery') && !isApproverViewingClientOrder ? Center(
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
        if(order.trackModel!.deliveryMan != null && (order.trackModel!.orderStatus != 'delivered') && isLoggedIn && !isApproverViewingClientOrder)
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

        (order.trackModel!.orderStatus == 'delivered' && order.trackModel!.orderType != 'pos') && isLoggedIn && !isApproverViewingClientOrder ? Center(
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