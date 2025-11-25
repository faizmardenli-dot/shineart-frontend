import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/helper/custom_snackbar_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:url_launcher/url_launcher_string.dart';

class ContactHelper {
  static void contactSupportOnWhatsApp(BuildContext context, String? productName) {
    final splashProvider = Provider.of<SplashProvider>(context, listen: false);
    final String phoneNumber = splashProvider.configModel?.ecommercePhone ?? '0123456789';
    final String message = "مرحبًا، أريد الاستفسار عن سعر المنتج: ${productName ?? ''}";
    final String encodedMessage = Uri.encodeFull(message);
    final String whatsappUrl = "https://wa.me/$phoneNumber?text=$encodedMessage";

    try {
      launchUrlString(whatsappUrl);
    } catch (e) {
      showCustomSnackBar(
        getTranslated('failed_to_open_whatsapp', context), 
        context,
        isError: true
      );
    }
  }
}
