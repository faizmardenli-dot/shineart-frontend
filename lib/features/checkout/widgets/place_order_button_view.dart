import 'package:shineart_user/common/models/place_order_model.dart';
import 'package:shineart_user/common/models/cart_model.dart';
import 'package:shineart_user/common/models/config_model.dart';
import 'package:shineart_user/features/auth/providers/auth_provider.dart';
import 'package:shineart_user/features/checkout/providers/checkout_provider.dart';
import 'package:shineart_user/features/order/enums/delivery_charge_type.dart';
import 'package:shineart_user/helper/checkout_helper.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/main.dart';
import 'package:shineart_user/features/cart/providers/cart_provider.dart';
import 'package:shineart_user/features/coupon/providers/coupon_provider.dart';
import 'package:shineart_user/features/address/providers/address_provider.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/features/profile/providers/profile_provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/utill/app_constants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:universal_html/html.dart' as html;
import 'dart:convert'as convert;
import '../../payment/moyasar/models/moyasar_payment_model.dart';
import '../../payment/moyasar/moyasar_payment_screen.dart';


import 'package:shineart_user/features/order/providers/image_upload_provider.dart';

class PlaceOrderButtonView extends StatelessWidget {
  final double? amount;
  final double? deliveryCharge;
  final String? orderType;
  final bool kmWiseCharge;
  final List<CartModel?> cartList;
  final TextEditingController? orderNoteController;
  final TextEditingController? customeProductController;
  final ScrollController? scrollController;
  final GlobalKey? dropdownKey;

  const PlaceOrderButtonView({
    super.key, required this.amount, required this.deliveryCharge,
    required this.orderType, required this.kmWiseCharge,
    required this.cartList, required this.orderNoteController, required this.customeProductController,
    this.scrollController, this.dropdownKey
  });


  void _openDropdown() {
    final dropdownContext = dropdownKey?.currentContext;

    if (dropdownContext != null) {
      GestureDetector? detector;
      void searchGestureDetector(BuildContext context) {
        context.visitChildElements((element) {
          if (element.widget is GestureDetector) {
            detector = element.widget as GestureDetector?;
          } else {
            searchGestureDetector(element);
          }
        });
      }
      searchGestureDetector(dropdownContext);

      detector?.onTap?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final AddressProvider locationProvider = Provider.of<AddressProvider>(context, listen: false);
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    
    final AuthProvider authProvider = Provider.of<AuthProvider>(Get.context!, listen: false);
    bool selfPickup = orderType == 'self_pickup';
    final List<Branches> branches = Provider.of<SplashProvider>(context, listen: false).configModel!.branches ?? [];
    final Size size = MediaQuery.of(context).size;


    return Consumer<CheckoutProvider>(
        builder: (context, checkoutProvider, _) {
          return SafeArea(child: Container(
            width: Dimensions.webScreenWidth,
            alignment: Alignment.center,
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: Consumer<OrderProvider>(
                builder: (context, orderProvider, _) {
                  return CustomButtonWidget(isLoading: orderProvider.isLoading, btnTxt: getTranslated('confirm_order', context), onTap: () async {
                    // Always keep Cash on Delivery as the default payment method
                    if(checkoutProvider.selectedPaymentMethod == null){
                      checkoutProvider.savePaymentMethod(index: 1, isUpdate: false);
                    }
                    if(amount! < Provider.of<SplashProvider>(context, listen: false).configModel!.minimumOrderValue!) {
                      showCustomSnackBar('${getTranslated('minimum_order_amount_is', context)} ${Provider.of<SplashProvider>(context, listen: false).configModel!.minimumOrderValue}', context);
                    }
                    // Payment method selection hidden - always Cash on Delivery
                    // }else if(checkoutProvider.selectedPaymentMethod == null){
                    //   if(!ResponsiveHelper.isMobile(context)){
                    //     showDialog(
                    //       context: context,
                    //       builder: (con) => PaymentMethodBottomSheetWidget(totalAmount: (amount ?? 0) + (deliveryCharge ?? 0)),
                    //     );
                    //   }else{
                    //     showModalBottomSheet(
                    //       context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
                    //       builder: (con) => PaymentMethodBottomSheetWidget(totalAmount: (amount ?? 0) + (deliveryCharge ?? 0)),
                    //     );
                    //   }
                    //
                    // }
                    else if(!selfPickup && (locationProvider.addressList == null || locationProvider.addressList!.isEmpty || checkoutProvider.orderAddressIndex < 0)) {
                      showCustomSnackBar(getTranslated('select_an_address', context), context);
                    }
                    // else if (!selfPickup && kmWiseCharge && checkoutProvider.distance == -1) {
                    //   showCustomSnackBar(getTranslated('delivery_fee_not_set_yet', context), context);
                    // }
                    else if((CheckOutHelper.getDeliveryChargeType(context) == DeliveryChargeType.area.name) && (orderProvider.selectedAreaID == null) && !selfPickup){
                      await scrollController?.animateTo(ResponsiveHelper.isDesktop(context) ? size.height * 0.08 : 0, duration: const Duration(milliseconds: 100), curve: Curves.ease);
                      _openDropdown();
                    }else {
                      List<Cart> carts = [];
                      for (int index = 0; index < cartList.length; index++) {
                        CartModel cart = cartList[index]!;
                        carts.add(Cart(
                          cart.product!.id.toString(), cart.discountedPrice.toString(), '', cart.variation,
                          cart.discountAmount, cart.quantity, cart.taxAmount,
                        ));
                      }
                      PlaceOrderModel placeOrderBody = PlaceOrderModel(
                        cart: carts, couponDiscountAmount: Provider.of<CouponProvider>(context, listen: false).discount, couponDiscountTitle: '',
                        deliveryAddressId: !selfPickup ? locationProvider.addressList![checkoutProvider.orderAddressIndex].id : 0,
                        orderAmount: amount!+ (deliveryCharge ?? 0),
                        orderNote: orderNoteController?.text ?? '', orderType: orderType,
                        customeProduct: customeProductController?.text ?? '',
                        customProductImage: Provider.of<ImageUploadProvider>(context, listen: false).uploadedImageUrl,
                        paymentMethod: checkoutProvider.selectedPaymentMethod!.getWay!,
                        couponCode: Provider.of<CouponProvider>(context, listen: false).coupon?.code,
                        branchId: branches[checkoutProvider.branchIndex].id,
                        distance: selfPickup ? 0 : checkoutProvider.distance,
                        selectedDeliveryArea: orderProvider.selectedAreaID,
                        bringChangeAmount: checkoutProvider.bringChangeAmount,
                      );
                      if(placeOrderBody.paymentMethod == 'cash_on_delivery' || placeOrderBody.paymentMethod == 'wallet'){

                        debugPrint('------------(PLACE ORDER MODEL)-------------${placeOrderBody.toJson().toString()}');

                        orderProvider.placeOrder(context, placeOrderBody, _callback);
                      }else if(placeOrderBody.paymentMethod == 'moyasar'){
                        // Handle Moyasar payment
                        _handleMoyasarPayment(context, placeOrderBody, orderProvider);
                      }else{
                        String? hostname = html.window.location.hostname;
                        String protocol = html.window.location.protocol;
                        String port = html.window.location.port;
                        String isGuest = authProvider.isLoggedIn() ? "0" : "1";
                        final String placeOrder =  convert.base64Url.encode(convert.utf8.encode(convert.jsonEncode(placeOrderBody.toJson())));

                        String url = "customer_id=${profileProvider.userInfoModel?.id??""}&&is_guest=$isGuest"
                            "&&callback=${AppConstants.baseUrl}${RouteHelper.orderSuccessScreen}&&order_amount=${(placeOrderBody.orderAmount ?? 0).toStringAsFixed(2)}";

                        String webUrl = "customer_id=${profileProvider.userInfoModel?.id??""}&&is_guest=$isGuest"
                            "&&callback=$protocol//$hostname${kDebugMode ? ':$port' : ''}${RouteHelper.orderWebPayment}&&order_amount=${(placeOrderBody.orderAmount ?? 0).toStringAsFixed(2)}&&status=";

                        String tokenUrl = convert.base64Encode(convert.utf8.encode(ResponsiveHelper.isWeb() ? webUrl : url));
                        String selectedUrl = '${AppConstants.baseUrl}/payment-mobile?token=$tokenUrl&&payment_method=${checkoutProvider.selectedPaymentMethod?.getWay}&&payment_platform=${kIsWeb ? 'web' : 'app'}';


                        orderProvider.clearPlaceOrderData().then((_) => orderProvider.setPlaceOrderData(placeOrder).then((value) {
                          if(ResponsiveHelper.isWeb()){

                            html.window.open(selectedUrl,"_self");

                          }else{
                            RouteHelper.getPaymentRoute(context, url: selectedUrl, action: RouteAction.push);
                          }

                        }));
                      }
                    }
                  });
                }
            ),
          ));
        }
    );

  }

  void _callback(BuildContext context, bool isSuccess, String message, String orderID) async {

    final CheckoutProvider checkoutProvider = Provider.of<CheckoutProvider>(Get.context!, listen: false);

    if(isSuccess) {
      Provider.of<CartProvider>(Get.context!, listen: false).clearCartList();

      if(checkoutProvider.selectedPaymentMethod?.getWay == 'cash_on_delivery' || 
         checkoutProvider.selectedPaymentMethod?.getWay == 'wallet' ||
         checkoutProvider.selectedPaymentMethod?.getWay == 'moyasar') {
        RouteHelper.getOrderSuccessScreen(context, orderID, "success", action: RouteAction.push);
      }

    }else {
      showCustomSnackBar(message, Get.context!, isError: true);

    }
  }

  void _handleMoyasarPayment(BuildContext context, PlaceOrderModel placeOrderBody, OrderProvider orderProvider) {
    final ProfileProvider profileProvider = Provider.of<ProfileProvider>(context, listen: false);
    final AddressProvider locationProvider = Provider.of<AddressProvider>(context, listen: false);
    
    // Create order data for Moyasar
    final orderData = MoyasarOrderData(
      orderId: DateTime.now().millisecondsSinceEpoch.toString(),
      totalAmount: placeOrderBody.orderAmount ?? 0.0,
      customerName: profileProvider.userInfoModel?.fName ?? 'Customer',
      customerEmail: profileProvider.userInfoModel?.email ?? '',
      customerPhone: profileProvider.userInfoModel?.phone ?? '',
      items: cartList.map((cart) => MoyasarOrderItem(
        name: cart?.product?.name ?? '',
        quantity: cart?.quantity ?? 1,
        price: cart?.discountedPrice ?? 0.0,
      )).toList(),
      deliveryAddress: placeOrderBody.orderType != 'self_pickup' && 
                     locationProvider.addressList != null &&
                     locationProvider.addressList!.isNotEmpty
          ? locationProvider.addressList![Provider.of<CheckoutProvider>(context, listen: false).orderAddressIndex].address ?? ''
          : '',
    );

    // Navigate to Moyasar payment screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MoyasarPaymentScreen(
          orderData: orderData,
          onPaymentComplete: (response) {
            if (response.status == 'success') {
              // Update place order body with payment info
              final updatedPlaceOrderBody = placeOrderBody.copyWith(
                paymentMethod: placeOrderBody.paymentMethod,
                transactionReference: response.id,
              );
              
              // Place order after successful payment
              orderProvider.placeOrder(context, updatedPlaceOrderBody, _callback);
            } else {
              // Handle payment failure
              showCustomSnackBar(
                response.errorMessage ?? getTranslated('payment_failed', context),
                context,
                isError: true,
              );
            }
          },
        ),
      ),
    );
  }

}
