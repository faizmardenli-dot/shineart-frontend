import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/order_details_model.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/common/widgets/no_data_screen.dart';
import 'package:shineart_user/features/order/providers/order_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/helper/price_converter_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/color_resources.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/styles.dart';

/// Lets the parent account edit product quantities for a sub-account's
/// order. Each product row has a +/- stepper; the Save button calls
/// [OrderProvider.updateOrderQuantities] which atomically updates the
/// order and returns the recomputed OrderModel.
class EditOrderQuantitiesScreen extends StatefulWidget {
  final int orderId;
  const EditOrderQuantitiesScreen({super.key, required this.orderId});

  @override
  State<EditOrderQuantitiesScreen> createState() => _EditOrderQuantitiesScreenState();
}

class _EditOrderQuantitiesScreenState extends State<EditOrderQuantitiesScreen> {
  // Local UI state. The original implementation read from
  // `orderProvider.trackModel.details`, but that field comes from
  // `trackOrder` (POST /order/track), not from `getOrderDetails`
  // (POST /order/details) — they are different. The order details
  // screen happens to call BOTH, so users got there by accident; users
  // entering from the pending-approval card never had
  // `trackModel.details` populated and the screen would spin forever.
  // We now store the list locally and fetch via `getOrderDetails`.
  List<OrderDetailsModel> _details = const [];
  bool _isLoading = true;
  String? _errorMessage;
  final Map<int, int> _quantities = {};
  // Initial quantities for the diff: {orderDetailId: originalQuantity}.
  final Map<int, int> _initialQuantities = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final List<OrderDetailsModel>? details =
        await orderProvider.getOrderDetails(widget.orderId.toString());
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (details == null) {
        _details = const [];
        _errorMessage = 'failed';
      } else {
        _details = details;
        _quantities.clear();
        _initialQuantities.clear();
        for (final d in details) {
          if (d.id != null) {
            _quantities[d.id!] = d.quantity ?? 1;
            _initialQuantities[d.id!] = d.quantity ?? 1;
          }
        }
      }
    });
  }

  void _increment(int orderDetailId) {
    setState(() {
      _quantities[orderDetailId] = (_quantities[orderDetailId] ?? 1) + 1;
    });
  }

  void _decrement(int orderDetailId) {
    setState(() {
      final current = _quantities[orderDetailId] ?? 1;
      if (current > 1) {
        _quantities[orderDetailId] = current - 1;
      }
    });
  }

  void _onSave() {
    // Only send items whose quantity actually changed. The backend recomputes
    // order_amount / total_tax_amount from the supplied quantities.
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final List<Map<String, int>> items = [];
    for (final d in _details) {
      if (d.id == null) continue;
      final newQty = _quantities[d.id];
      final original = _initialQuantities[d.id] ?? d.quantity ?? 1;
      if (newQty != null && newQty != original) {
        items.add({'order_detail_id': d.id!, 'quantity': newQty});
      }
    }
    if (items.isEmpty) {
      // Nothing changed; just pop.
      showCustomSnackBar(getTranslated('order_updated', context), context, isError: false);
      Navigator.of(context).pop();
      return;
    }
    orderProvider.updateOrderQuantities(
      widget.orderId.toString(),
      items,
      (String message, bool isSuccess, dynamic updatedOrder) {
        if (isSuccess) {
          showCustomSnackBar(message, context, isError: false);
          Navigator.of(context).pop(updatedOrder);
        } else {
          showCustomSnackBar(message, context, isError: true);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBarWidget(
        title: getTranslated('edit_quantities', context),
      ),
      body: SafeArea(
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_details.isEmpty) {
      return NoDataScreen(
        image: Images.noDataImage,
        title: _errorMessage != null
            ? 'something_went_wrong'
            : 'no_order_history_available',
        subTitle: 'buy_something_to_see',
        showFooter: true,
        scrollable: true,
      );
    }
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    return Column(
      children: [
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            itemCount: _details.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: Dimensions.paddingSizeSmall),
            itemBuilder: (context, index) {
              final d = _details[index];
              final product = d.productDetails;
              String image = Images.placeholderLight;
              if (product != null &&
                  product.image != null &&
                  product.image!.isNotEmpty) {
                image = product.image!.first;
              }
              return Container(
                padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.1),
                      spreadRadius: 1,
                      blurRadius: 5,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: CustomImageWidget(
                        image: image,
                        width: 50,
                        height: 50,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product?.name ?? '',
                            style: rubikMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            PriceConverterHelper.convertPrice(d.price),
                            style: rubikRegular.copyWith(
                              color: ColorResources.colorGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _QuantityStepper(
                      value: _quantities[d.id!] ?? 1,
                      onIncrement: () => _increment(d.id!),
                      onDecrement: () => _decrement(d.id!),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: CustomButtonWidget(
            btnTxt: getTranslated('save_quantities', context),
            isLoading: orderProvider.isLoading,
            onTap: _onSave,
          ),
        ),
      ],
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int value;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  const _QuantityStepper({
    required this.value,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).hintColor.withValues(alpha: 0.3)),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onDecrement,
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: const Icon(Icons.remove, size: 18),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            constraints: const BoxConstraints(minWidth: 32),
            alignment: Alignment.center,
            child: Text('$value', style: rubikMedium),
          ),
          InkWell(
            onTap: onIncrement,
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(8)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: const Icon(Icons.add, size: 18),
            ),
          ),
        ],
      ),
    );
  }
}
