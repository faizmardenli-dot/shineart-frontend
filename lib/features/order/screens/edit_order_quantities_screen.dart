import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/order_details_model.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/custom_button_widget.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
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
  /// Local map of orderDetailId -> current quantity. We start from the
  /// existing quantities on the order, and diff against them when saving.
  final Map<int, int> _quantities = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadInitial());
  }

  void _loadInitial() {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    // Make sure the order details are loaded for this order. We try to
    // reuse whatever the user was last viewing; if not present, we fetch.
    final track = orderProvider.trackModel;
    if (track != null && track.id == widget.orderId && track.details != null) {
      _seedFrom(track.details!);
    } else {
      // Fetch the details via the standard order-details endpoint and then
      // seed the stepper state from the response.
      orderProvider.getOrderDetails(widget.orderId.toString()).then((details) {
        if (!mounted) return;
        if (details != null) _seedFrom(details);
      });
    }
  }

  void _seedFrom(List<dynamic> detailsList) {
    setState(() {
      _quantities.clear();
      for (final d in detailsList) {
        if (d is OrderDetailsModel && d.id != null) {
          _quantities[d.id!] = d.quantity ?? 1;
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
    final track = orderProvider.trackModel;
    final source = (track != null && track.id == widget.orderId)
        ? track.details
        : null;
    if (source != null) {
      for (final d in source) {
        if (d.id == null) continue;
        final newQty = _quantities[d.id];
        if (newQty != null && newQty != d.quantity) {
          items.add({'order_detail_id': d.id!, 'quantity': newQty});
        }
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
        child: Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            final track = orderProvider.trackModel;
            final details = (track != null && track.id == widget.orderId)
                ? track.details
                : null;
            if (details == null || details.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            // Make sure all details are seeded into the local map.
            for (final d in details) {
              if (d.id != null && !_quantities.containsKey(d.id)) {
                _quantities[d.id!] = d.quantity ?? 1;
              }
            }
            return Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                    itemCount: details.length,
                    separatorBuilder: (_, __) => const SizedBox(
                        height: Dimensions.paddingSizeSmall),
                    itemBuilder: (context, index) {
                      final d = details[index];
                      final product = d.productDetails;
                      String image = Images.placeholderLight;
                      if (product != null && product.image != null && product.image!.isNotEmpty) {
                        image = product.image!.first;
                      }
                      return Container(
                        padding: const EdgeInsets.all(
                            Dimensions.paddingSizeSmall),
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
                            const SizedBox(
                                width: Dimensions.paddingSizeSmall),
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
          },
        ),
      ),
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
