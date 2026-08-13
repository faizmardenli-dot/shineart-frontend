import 'package:flutter/material.dart';
import 'package:shineart_user/provider/theme_provider.dart';
import 'package:provider/provider.dart';

class ColorResources {
  static Color getGreyColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme ? const Color(0xFF6f7275) : const Color(0xFFA0A4A8);
  }
  static Color getGrayColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme ? const Color(0xFF919191) : const Color(0xFF6E6E6E);
  }
  static Color getSearchBg(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme ? const Color(0xFF585a5c) : const Color(0xFFF4F7FC);
  }
  static Color getBackgroundColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme ? const Color(0xFF343636) : const Color(0xFFF4F7FC);
  }

  static Color getGreyBunkerColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme ? const Color(0xFFE4E8EC) : const Color(0xFF25282B);
  }


  static Color getRatingColor(BuildContext context) {
    return Provider.of<ThemeProvider>(context).darkTheme ? const Color(0xFFFFBA08) : const Color(0xFFFFBA08);
  }


  static const Color colorGrey = Color(0xFFA0A4A8);
  static const Color colorGreen = Color(0xFF057237);
  static const Color colorBlue = Color(0xFF1692C9);
  /// Amber/warning color used for the "waiting_for_approval" status badge.
  /// Same hex as the rating color so we get a single, consistent warning tone.
  static const Color colorAmber = Color(0xFFFFBA08);

  /// Returns the pill **background** color for an order-status badge.
  /// Centralizes the per-status palette that was previously duplicated
  /// inline in 4 places across order_info_widget and order_item_widget.
  static Color getOrderStatusBackgroundColor(BuildContext context, String? status) {
    if (status == 'pending') {
      return colorBlue.withValues(alpha: 0.08);
    } else if (status == 'out_for_delivery') {
      return getRatingColor(context).withValues(alpha: 0.08);
    } else if (status == 'canceled') {
      return Theme.of(context).colorScheme.error.withValues(alpha: 0.08);
    } else if (status == 'waiting_for_approval' ||
        status == 'waiting_for_supervisor_approval' ||
        status == 'waiting_for_manager_approval') {
      return colorAmber.withValues(alpha: 0.08);
    }
    return colorGreen.withValues(alpha: 0.08);
  }

  /// Returns the pill **foreground** (text) color for an order-status badge.
  /// Pairs with [getOrderStatusBackgroundColor].
  static Color getOrderStatusForegroundColor(BuildContext context, String? status) {
    if (status == 'pending') {
      return colorBlue;
    } else if (status == 'out_for_delivery') {
      return getRatingColor(context);
    } else if (status == 'canceled') {
      return Theme.of(context).colorScheme.error;
    } else if (status == 'waiting_for_approval' ||
        status == 'waiting_for_supervisor_approval' ||
        status == 'waiting_for_manager_approval') {
      return colorAmber;
    }
    return colorGreen;
  }

}
