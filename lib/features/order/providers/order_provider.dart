
import 'dart:async';

import 'package:shineart_user/common/models/place_order_model.dart';
import 'package:shineart_user/common/models/api_response_model.dart';
import 'package:shineart_user/common/models/cart_model.dart';
import 'package:shineart_user/features/order/domain/models/delivery_man_model.dart';
import 'package:shineart_user/common/models/order_details_model.dart';
import 'package:shineart_user/common/models/order_model.dart';
import 'package:shineart_user/common/models/reorder_details_model.dart';
import 'package:shineart_user/common/models/response_model.dart';
import 'package:shineart_user/features/order/domain/reposotories/order_repo.dart';
import 'package:shineart_user/features/track/providers/order_map_provider.dart';
import 'package:shineart_user/helper/api_checker_helper.dart';
import 'package:shineart_user/helper/order_helper.dart';
import 'package:shineart_user/main.dart';
import 'package:shineart_user/utill/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/aramex_track_model.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepo? orderRepo;
  OrderProvider({required this.orderRepo});

  List<OrderModel>? _runningOrderList;
  List<OrderModel>? _historyOrderList;
  List<OrderDetailsModel>? _orderDetails;
  OrderModel? _trackModel;
  ResponseModel? _responseModel;
  bool _isLoading = false;
  bool _showCancelled = false;
  DeliveryManModel? _deliveryManModel;
  int? _reOrderIndex;
  List<CartModel> _reOrderCartList = [];
  ReOrderDetailsModel? _reOrderDetailsModel;
  final String _orderType = 'delivery';
  int? _selectedAreaID;
  Timer? _timer;
  double? _deliveryCharge;
  AramexTrackModel? _aramexTrackModel;

  // Sub-account approval workflow state
  List<OrderModel>? _pendingApprovalOrders;
  String? _lastPlacedOrderId;
  String? _lastPlacedOrderStatus;
  bool _lastPlacedOrderRequiresApproval = false;

  // Order ids this user has already approved / rejected / edited quantities
  // for. Stored per user in SharedPreferences (key = acted_on_order_ids_<userId>)
  // so the approval buttons on the order-details page stay hidden for the
  // tiers the user already passed (e.g. a supervisor who approved an order
  // must not see Approve/Reject again while it waits for the manager).
  //
  // v2 migration: keys moved to `v2_acted_on_order_ids_<userId>` (non-overlapping
  // prefix). One per-launch sweep discards stale v1 keys written by the buggy
  // edit path (which deadlocked the workflow); marks are never migrated.
  bool _legacyActedKeysSwept = false;

  /// Discards every legacy v1 acted-order key (prefix 'acted_on_order_ids_')
  /// once per app launch. In-memory guard only — a new provider instance per
  /// launch re-arms it. Sweeps ALL users' v1 keys (per-user suffixed) so other
  /// users' stale marks don't linger until their next login. Discard, never
  /// migrate. v2 keys are safe: their prefix ('v2_acted_on_order_ids') does not
  /// start with the v1 prefix.
  void _sweepLegacyActedKeys() {
    if (_legacyActedKeysSwept) return;
    _legacyActedKeysSwept = true;
    final prefs = orderRepo?.sharedPreferences;
    if (prefs == null) return;
    final Iterable<String> legacyKeys = prefs
        .getKeys()
        .where((k) => k.startsWith('${AppConstants.actedOnOrderIds}_'))
        .toList();
    for (final key in legacyKeys) {
      // ignore: unawaited_futures
      prefs.remove(key);
    }
    if (legacyKeys.isNotEmpty) {
      debugPrint('_sweepLegacyActedKeys: discarded ${legacyKeys.length} legacy v1 acted-order key(s)');
    }
  }

  Set<String> _getActedOnOrderIds() {
    _sweepLegacyActedKeys();
    final prefs = orderRepo?.sharedPreferences;
    if (prefs == null) return {};
    final userId = prefs.getString(AppConstants.userId) ?? 'guest';
    final raw = prefs.getString('${AppConstants.actedOnOrderIdsV2}_$userId') ?? '';
    if (raw.isEmpty) return {};
    return raw.split(',').where((e) => e.isNotEmpty).toSet();
  }

  void _markOrderActed(String orderID) {
    final prefs = orderRepo?.sharedPreferences;
    if (prefs == null) return;
    final userId = prefs.getString(AppConstants.userId) ?? 'guest';
    final set = _getActedOnOrderIds()..add(orderID);
    // ignore: unawaited_futures
    prefs.setString('${AppConstants.actedOnOrderIdsV2}_$userId', set.join(','));
  }

  /// Clears an order from the acting user's acted set (e.g. after a
  /// successful edit, which is NOT a terminal action — the editor must keep
  /// Approve/Reject/Edit visible). Also self-heals stale marks left by the
  /// buggy v1 edit path.
  void _unmarkOrderActed(String orderID) {
    final prefs = orderRepo?.sharedPreferences;
    if (prefs == null) return;
    final userId = prefs.getString(AppConstants.userId) ?? 'guest';
    final set = _getActedOnOrderIds()..remove(orderID);
    if (set.isEmpty) {
      // ignore: unawaited_futures
      prefs.remove('${AppConstants.actedOnOrderIdsV2}_$userId');
    } else {
      // ignore: unawaited_futures
      prefs.setString('${AppConstants.actedOnOrderIdsV2}_$userId', set.join(','));
    }
  }

  /// True when the currently logged-in user already approved / rejected /
  /// edited quantities for this order in a previous tier of the approval
  /// workflow (e.g. a supervisor who approved, while the order now waits
  /// for the manager).
  bool hasUserActedOnOrder(String orderID) {
    return _getActedOnOrderIds().contains(orderID);
  }




  List<OrderModel>? get runningOrderList => _runningOrderList;
  List<OrderModel>? get historyOrderList => _historyOrderList;
  List<OrderDetailsModel>? get orderDetails => _orderDetails;
  OrderModel? get trackModel => _trackModel;
  ResponseModel? get responseModel => _responseModel;
  bool get isLoading => _isLoading;
  bool get showCancelled => _showCancelled;
  DeliveryManModel? get deliveryManModel => _deliveryManModel;
  int? get getReOrderIndex => _reOrderIndex;
  List<CartModel> get reOrderCartList => _reOrderCartList;
  ReOrderDetailsModel? get reOrderDetailsModel => _reOrderDetailsModel;
  String? get orderType => _orderType;
  int? get selectedAreaID => _selectedAreaID;
  double? get deliveryCharge => _deliveryCharge;
  AramexTrackModel? get aramexTrackModel => _aramexTrackModel;
  List<OrderModel>? get pendingApprovalOrders => _pendingApprovalOrders;
  String? get lastPlacedOrderId => _lastPlacedOrderId;
  String? get lastPlacedOrderStatus => _lastPlacedOrderStatus;
  bool get lastPlacedOrderRequiresApproval => _lastPlacedOrderRequiresApproval;


  set setReorderIndex(int value) {
    _reOrderIndex = value;
  }


  Future<void> getOrderList(BuildContext context) async {
    ApiResponseModel apiResponse = await orderRepo!.getOrderList();
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _runningOrderList = [];
      _historyOrderList = [];
      // Per-order try/catch so a single malformed order can never wipe out
      // the entire list. We also pass parseProductDetails: false to skip
      // the heavy Product deserialization that the backend now embeds on
      // every order detail — the list view never reads it.
      apiResponse.response!.data.forEach((order) {
        try {
          OrderModel orderModel =
              OrderModel.fromJson(order, parseProductDetails: false);
          if(orderModel.orderStatus == 'pending' ||
              orderModel.orderStatus == 'processing' ||
              orderModel.orderStatus == 'out_for_delivery' ||
              orderModel.orderStatus == 'confirmed' ||
              // Three-tier approval workflow: orders waiting for supervisor or
              // manager approval (and the legacy single-tier status) are active
              // running orders from the client's perspective.
              orderModel.orderStatus == 'waiting_for_approval' ||
              orderModel.orderStatus == 'waiting_for_supervisor_approval' ||
              orderModel.orderStatus == 'waiting_for_manager_approval') {
            _runningOrderList!.add(orderModel);
          } else if(orderModel.orderStatus == 'delivered' ||
              orderModel.orderStatus == 'returned' ||
              orderModel.orderStatus == 'failed' ||
              orderModel.orderStatus == 'canceled') {
            _historyOrderList!.add(orderModel);
          }
        } catch (e) {
          // Skip this order; do not let one bad row blank the whole list.
          debugPrint('OrderProvider.getOrderList: skipping order due to parse error: $e');
        }
      });
    } else {
      ApiCheckerHelper.checkApi(apiResponse);
    }
    notifyListeners();
  }

  Future<List<OrderDetailsModel>?> getOrderDetails(String orderID, {String? phoneNumber}) async {
    _orderDetails = null;
    _isLoading = true;
    _showCancelled = false;

    ApiResponseModel apiResponse = await orderRepo!.getOrderDetails(orderID, phoneNumber);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _orderDetails = [];
      apiResponse.response!.data.forEach((orderDetail) => _orderDetails!.add(OrderDetailsModel.fromJson(orderDetail)));
    } else {
      _orderDetails = [];
      ApiCheckerHelper.checkApi(apiResponse);
    }
    _isLoading = false;
    notifyListeners();
    return _orderDetails;
  }

  Future<ResponseModel> trackOrder(String? orderID, OrderModel? orderModel, BuildContext context, bool fromTracking, {String? phoneNumber, bool isUpdate = true}) async {
    _trackModel = null;
    _aramexTrackModel = null;
    ResponseModel responseModel;
    if(!fromTracking) {
      _orderDetails = null;
    }
    _showCancelled = false;
    if(orderModel == null) {
      _isLoading = true;
      if(isUpdate){
        notifyListeners();
      }

      ApiResponseModel apiResponse = await orderRepo!.trackOrder(orderID, phoneNumber);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        _trackModel = OrderModel.fromJson(apiResponse.response!.data);

        if(_trackModel?.deliveryType == 'aramex') {
          ApiResponseModel aramexResponse = await orderRepo!.trackAramexShipment(_trackModel!.id!.toString()); 
          if (aramexResponse.response != null && aramexResponse.response!.statusCode == 200) {
            _aramexTrackModel = AramexTrackModel.fromJson(aramexResponse.response!.data);
          } else {
            ApiCheckerHelper.checkApi(aramexResponse);
          }
        } else {
          _aramexTrackModel = null;
        }

        responseModel = ResponseModel(true, apiResponse.response!.data.toString());
      } else {
        _orderDetails = [];
        _trackModel = OrderModel();
        responseModel = ResponseModel(false, ApiCheckerHelper.getError(apiResponse).errors?.first.message);
        ApiCheckerHelper.checkApi(apiResponse);
      }
      _isLoading = false;
      notifyListeners();
    }else {
      _trackModel = orderModel;
      responseModel = ResponseModel(true, 'Successful');
    }
    return responseModel;
  }

  Future<void> getDeliveryManData(String? orderID) async {
    ApiResponseModel apiResponse = await orderRepo!.getDeliveryManData(orderID);

    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _deliveryManModel = DeliveryManModel.fromJson(apiResponse.response!.data);

      Provider.of<OrderMapProvider>(Get.context!, listen: false).setMapMarker(deliveryManModel: deliveryManModel);

    } else {
      ApiCheckerHelper.checkApi(apiResponse);

    }

    notifyListeners();
  }


  Future<ResponseModel?> getTrackOrder(String? orderID, OrderModel? orderModel, bool fromTracking) async {
    _trackModel = null;
    _responseModel = null;
    _aramexTrackModel = null;
    if(!fromTracking) {
      _orderDetails = null;
    }
    _showCancelled = false;
    if(orderModel == null) {
      _isLoading = true;
      ApiResponseModel apiResponse = await orderRepo!.trackOrder(orderID, orderModel?.deliveryAddress?.contactPersonNumber);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        _trackModel = OrderModel.fromJson(apiResponse.response!.data);

        if(_trackModel?.deliveryType == 'aramex') {
          ApiResponseModel aramexResponse = await orderRepo!.trackAramexShipment(_trackModel!.id! as String); 
          if (aramexResponse.response != null && aramexResponse.response!.statusCode == 200) {
            _aramexTrackModel = AramexTrackModel.fromJson(aramexResponse.response!.data);
          } else {
            ApiCheckerHelper.checkApi(aramexResponse);
          }
        } else {
          _aramexTrackModel = null;
        }

        _responseModel = ResponseModel(true, apiResponse.response!.data.toString());
      } else {
        _responseModel = ResponseModel(false, ApiCheckerHelper.getError(apiResponse).errors?.first.message);
        ApiCheckerHelper.checkApi(apiResponse);
      }
    }else {
      _trackModel = orderModel;
      _responseModel = ResponseModel(true, 'Successful');
    }
    _isLoading = false;
    if(fromTracking){
      notifyListeners();
    }
    return _responseModel;
  }

  Future<void> placeOrder(BuildContext context, PlaceOrderModel placeOrderBody, Function callback) async {
    _isLoading = true;
    notifyListeners();
    ApiResponseModel apiResponse = await orderRepo!.placeOrder(placeOrderBody);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      String? message = apiResponse.response!.data['message'];
      String orderID = apiResponse.response!.data['order_id'].toString();
      // Three-tier approval workflow: backend may report that the order is
      // waiting for the supervisor or manager to approve it. The response
      // `order_status` will be one of the waiting_* statuses, and/or a
      // `requires_approval` boolean flag.
      _lastPlacedOrderId = orderID;
      _lastPlacedOrderStatus = apiResponse.response!.data['order_status']?.toString();
      final bool requiresApprovalFlag =
          apiResponse.response!.data['requires_approval'] == true;
      final bool isWaitingStatus =
          _lastPlacedOrderStatus == 'waiting_for_approval' ||
          _lastPlacedOrderStatus == 'waiting_for_supervisor_approval' ||
          _lastPlacedOrderStatus == 'waiting_for_manager_approval';
      _lastPlacedOrderRequiresApproval = requiresApprovalFlag || isWaitingStatus;
      callback(context, true, message, orderID);
    } else {

      callback(context, false, ApiCheckerHelper.getError(apiResponse).errors![0].message, '-1');
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> cancelOrder(String orderID, Function callback) async {
    _isLoading = true;
    notifyListeners();
    ApiResponseModel apiResponse = await orderRepo!.cancelOrder(orderID);
    _isLoading = false;
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      OrderModel? orderModel;
      if(_runningOrderList != null){
        for (var order in _runningOrderList!) {
          if(order.id.toString() == orderID) {
            orderModel = order;
          }
        }
        _runningOrderList!.remove(orderModel);
      }

      _showCancelled = true;
      callback(apiResponse.response!.data['message'], true, orderID);
    } else {

      callback(ApiCheckerHelper.getError(apiResponse).errors?.first.message, false, '-1');
    }
    notifyListeners();
  }

  Future<void> updateDeliveryManData(String? orderID) async {

    cancelTimer();
    _timer = null;

    bool isSetMarker = false;

    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
       if(isSetMarker) {
         await getDeliveryManData(orderID);


       }
       isSetMarker = true;

    });
  }

  void cancelTimer() {
    _timer?.cancel();
  }

  Future<void> setPlaceOrderData(String placeOrder)async{
    await orderRepo?.setPlaceOrder(placeOrder);
  }

  String? getPlaceOrderData(){
    return orderRepo?.getPlaceOrder();
  }

  Future<void> clearPlaceOrderData()async{
    await orderRepo!.clearPlaceOrder();
  }

  Future<List<CartModel>?> reorderProduct(String orderId) async {
    _isLoading = true;
    notifyListeners();

    ApiResponseModel apiResponse = await orderRepo!.getReorderData(orderId);

    if(apiResponse.response != null && apiResponse.response?.statusCode == 200 && apiResponse.response?.data != null) {
      _reOrderCartList = [];

       _reOrderDetailsModel = ReOrderDetailsModel.fromMap(apiResponse.response?.data);

       if(_reOrderDetailsModel != null) {
         _reOrderCartList = OrderHelper.getReorderCartData(reOrderDetailsModel: _reOrderDetailsModel!);
       }
    }

    _isLoading = false;
    notifyListeners();

    return _reOrderCartList;

  }

  void setAreaID({int? areaID, bool isUpdate = true, bool isReload = false}) {
    if(isReload){
      _selectedAreaID = null;
    }else{
      _selectedAreaID = areaID!;
    }
    if(isUpdate){
      notifyListeners();
    }
  }
  void clearPrevData({bool isUpdate = false}) {
    _trackModel = null;
    _isLoading = false;
    if(isUpdate){
      notifyListeners();
    }
  }



  void setDeliveryCharge(double? charge, {bool notify = true}) {
    _deliveryCharge = charge;
    if(notify) {
      notifyListeners();
    }
  }

  // -------- Sub-account approval workflow --------

  /// GET /api/v1/customer/order/pending-approval
  /// Refreshes the parent's list of orders awaiting their approval.
  /// Resolves with the list (or an empty list on error) so the UI can
  /// distinguish a "no sub-accounts" empty state from a real failure.
  Future<List<OrderModel>?> getPendingApprovalOrders({bool isUpdate = true}) async {
    if (isUpdate) {
      _isLoading = true;
      notifyListeners();
    }
    try {
      ApiResponseModel apiResponse = await orderRepo!.getPendingApprovalOrders();
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        final List<dynamic> raw = (apiResponse.response!.data is List)
            ? apiResponse.response!.data as List<dynamic>
            : (apiResponse.response!.data['orders'] as List<dynamic>? ?? <dynamic>[]);
        debugPrint('getPendingApprovalOrders: received ${raw.length} order(s)');
        // Per-order try/catch so one malformed row doesn't blank the whole
        // pending list. We do need product details here (for the card's
        // first-product preview), so leave parseProductDetails = true.
        final List<OrderModel> parsed = [];
        for (final e in raw) {
          try {
            parsed.add(OrderModel.fromJson(e as Map<String, dynamic>));
          } catch (err) {
            debugPrint('getPendingApprovalOrders: skipping order due to parse error: $err');
          }
        }
        _pendingApprovalOrders = parsed;
      } else {
        _pendingApprovalOrders = [];
        ApiCheckerHelper.checkApi(apiResponse);
      }
    } catch (_) {
      _pendingApprovalOrders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
    return _pendingApprovalOrders;
  }

  /// POST /api/v1/customer/order/approve
  /// Approves a sub-account's order. On success, removes the order from
  /// the pending-approval list and refreshes the regular order list.
  /// Callback: (message, isSuccess, orderID).
  Future<void> approveOrder(String orderID, Function callback) async {
    _isLoading = true;
    notifyListeners();
    ApiResponseModel apiResponse = await orderRepo!.approveOrder(orderID);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      // Remember this user already approved this order so the approval
      // buttons stay hidden on the order-details page for later tiers.
      _markOrderActed(orderID);
      // Remove from local pending list (if loaded) so the UI updates immediately.
      if (_pendingApprovalOrders != null) {
        _pendingApprovalOrders!
            .removeWhere((o) => o.id.toString() == orderID);
      }
      // Refresh the regular order list so the new `pending`/`confirmed` order appears.
      // We don't have a BuildContext here, but getOrderList only uses it for ApiCheckerHelper
      // snackbar which is safe to call without a navigator-bound context.
      // Fire-and-forget; the callback below will trigger UI navigation.
      // ignore: unawaited_futures
      getOrderList(Get.context!);
      callback(
        apiResponse.response!.data['message']?.toString() ?? '',
        true,
        orderID,
      );
    } else {
      callback(
        ApiCheckerHelper.getError(apiResponse).errors?.first.message ?? '',
        false,
        '-1',
      );
    }
    _isLoading = false;
    notifyListeners();
  }

  /// POST /api/v1/customer/order/reject
  /// Rejects a sub-account's order, optionally with a reason.
  /// Callback: (message, isSuccess, orderID).
  Future<void> rejectOrder(String orderID, Function callback, {String? reason}) async {
    _isLoading = true;
    notifyListeners();
    ApiResponseModel apiResponse = await orderRepo!.rejectOrder(orderID, reason: reason);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      // Remember this user already rejected this order so the approval
      // buttons stay hidden on the order-details page.
      _markOrderActed(orderID);
      if (_pendingApprovalOrders != null) {
        _pendingApprovalOrders!
            .removeWhere((o) => o.id.toString() == orderID);
      }
      // ignore: unawaited_futures
      getOrderList(Get.context!);
      callback(
        apiResponse.response!.data['message']?.toString() ?? '',
        true,
        orderID,
      );
    } else {
      callback(
        ApiCheckerHelper.getError(apiResponse).errors?.first.message ?? '',
        false,
        '-1',
      );
    }
    _isLoading = false;
    notifyListeners();
  }

  /// PUT /api/v1/customer/order/update-quantities
  /// Updates quantities of one or more items in a `waiting_for_approval` order.
  /// [items] must be a list of `{"order_detail_id": int, "quantity": int}`.
  /// Callback: (message, isSuccess, updatedOrderModel | null).
  /// On success, the returned updated order replaces the matching card in
  /// `_pendingApprovalOrders` (best effort) and the pending-approval list is
  /// always re-fetched from the server so the UI reflects the new quantities
  /// and recomputed totals even when the response body omits the order.
  Future<void> updateOrderQuantities(
    String orderID,
    List<Map<String, int>> items,
    Function callback,
  ) async {
    _isLoading = true;
    notifyListeners();
    ApiResponseModel apiResponse = await orderRepo!.updateOrderQuantities(orderID, items);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      // Edit is NOT a terminal action: the backend keeps the order in the same
      // tier status, so the acting user must keep Approve/Reject/Edit visible
      // (D-01). Unmark also self-heals any stale mark left by the buggy v1 path.
      _unmarkOrderActed(orderID);
      // Defensive parse: the updated order may be returned under 'order',
      // under 'data', or as the raw body itself. The id guard below makes
      // the whole-body fallback safe (a bare `{message: ...}` body parses
      // to an order with a null id and is skipped).
      final dynamic rawBody = apiResponse.response!.data;
      dynamic rawOrder = rawBody is Map<String, dynamic>
          ? (rawBody['order'] ?? rawBody['data'] ?? rawBody)
          : null;
      OrderModel? updated;
      if (rawOrder is Map<String, dynamic>) {
        try {
          updated = OrderModel.fromJson(rawOrder);
          if (updated.id?.toString() == orderID && _pendingApprovalOrders != null) {
            final int idx =
                _pendingApprovalOrders!.indexWhere((o) => o.id.toString() == orderID);
            if (idx >= 0) {
              _pendingApprovalOrders![idx] = updated;
            } else {
              _pendingApprovalOrders!.insert(0, updated);
            }
          }
        } catch (e) {
          debugPrint('updateOrderQuantities: failed to parse updated order: $e');
          updated = null;
        }
      }
      // Always re-sync with the server so the pending-approval screen shows
      // the new quantities / totals even if the response didn't include the
      // full updated order. isUpdate: false so the refetch doesn't flash a
      // loading state over the screen the user is returning to.
      // ignore: unawaited_futures
      getPendingApprovalOrders(isUpdate: false);
      callback(
        apiResponse.response!.data['message']?.toString() ?? '',
        true,
        updated,
      );
    } else {
      callback(
        ApiCheckerHelper.getError(apiResponse).errors?.first.message ?? '',
        false,
        null,
      );
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Clears the "last placed order" state. Call when leaving the
  /// order-success screen so stale data doesn't bleed into the next order.
  void clearLastPlacedOrder() {
    _lastPlacedOrderId = null;
    _lastPlacedOrderStatus = null;
    _lastPlacedOrderRequiresApproval = false;
    notifyListeners();
  }

}