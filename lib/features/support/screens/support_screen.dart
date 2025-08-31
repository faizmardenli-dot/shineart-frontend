import 'package:shineart_user/common/enums/footer_type_enum.dart';
import 'package:shineart_user/common/models/config_model.dart';
import 'package:shineart_user/features/support/widgets/support_card_widget.dart';
import '../../../helper/custom_snackbar_helper.dart';
import 'package:shineart_user/features/support/providers/support_provider.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/features/splash/providers/splash_provider.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_app_bar_widget.dart';
import 'package:shineart_user/common/widgets/custom_shadow_widget.dart';
import 'package:shineart_user/common/widgets/footer_web_widget.dart';
import 'package:shineart_user/common/widgets/web_app_bar_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:shineart_user/common/widgets/custom_text_field_widget.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();


  @override
  Widget build(BuildContext context) {
    final ConfigModel? configModel = Provider.of<SplashProvider>(context, listen: false).configModel;

    return Scaffold(
      appBar: (ResponsiveHelper.isDesktop(context) ? const PreferredSize(preferredSize: Size.fromHeight(130), child: WebAppBarWidget()) : CustomAppBarWidget(title: getTranslated('help_and_support', context))) as PreferredSizeWidget?,
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(child: Center(child: SizedBox(
          width: Dimensions.webScreenWidth,
          child: CustomShadowWidget(
            isActive: ResponsiveHelper.isDesktop(context) ? true : false,
            padding: EdgeInsets.symmetric(
              horizontal: ResponsiveHelper.isDesktop(context) ? 300 : Dimensions.paddingSizeExtraLarge,
              vertical: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? 0 : Dimensions.paddingSizeLarge),
              child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [

                Align(alignment: Alignment.center, child: SvgPicture.asset(Images.support, height: 300, width: 300)),
                const SizedBox(height: 20),

                Text(getTranslated('need_any_help', context), style: rubikBold.copyWith(
                  fontSize: Dimensions.fontSizeExtraLarge,
                  fontWeight: FontWeight.w800,
                )),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                Text(
                  getTranslated('communicate_with_our_support_team', context),
                  style: rubikRegular.copyWith(color: Theme.of(context).textTheme.titleMedium?.color?.withValues(alpha: 0.4)),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),

                SupportCardWidget(
                  title: configModel?.ecommerceAddress ?? '',
                  icon: Images.branchIcon,
                  onTap: (){},
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                SupportCardWidget(
                  title: configModel?.ecommercePhone ?? '',
                  icon: Images.callIcon,
                  onTap: ()=> launchUrlString('tel:${configModel?.ecommercePhone}', mode: LaunchMode.externalApplication),
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                SupportCardWidget(
                  title: configModel?.ecommerceEmail ?? '',
                  icon: Images.messageIcon,
                  onTap: () async {
                    await launchUrl(Uri.parse('mailto:${configModel?.ecommerceEmail ?? ''}'), mode: LaunchMode.externalApplication);

                  },
                ),
                const SizedBox(height: Dimensions.paddingSizeDefault),

                // Improved contact form design
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
                  child: Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: Card(
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Dimensions.paddingSizeExtraLarge,
                            vertical: Dimensions.paddingSizeLarge,
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  getTranslated('contact_us', context),
                                  style: rubikBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                CustomTextFieldWidget(
                                  controller: _emailController,
                                  title: getTranslated('email', context),
                                  isRequired: true,
                                  hintText: getTranslated('enter_email_address', context),
                                  isShowBorder: true,
                                  borderColor: Theme.of(context).primaryColor.withOpacity(0.4),
                                  fillColor: Theme.of(context).hoverColor,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  onValidate: (value) {
                                    if (value == null || value.isEmpty) {
                                      return getTranslated('enter_valid_email', context);
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                CustomTextFieldWidget(
                                  controller: _phoneController,
                                  title: getTranslated('phone_number', context),
                                  isRequired: true,
                                  hintText: getTranslated('enter_phone_number_with_country_code', context),
                                  isShowBorder: true,
                                  borderColor: Theme.of(context).primaryColor.withOpacity(0.4),
                                  fillColor: Theme.of(context).hoverColor,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  onValidate: (value) {
                                    if (value == null || value.isEmpty) {
                                      return getTranslated('enter_phone_number_with_country_code', context);
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                CustomTextFieldWidget(
                                  controller: _subjectController,
                                  title: getTranslated('subject', context),
                                  isRequired: true,
                                  hintText: getTranslated('enter_subject', context),
                                  isShowBorder: true,
                                  borderColor: Theme.of(context).primaryColor.withOpacity(0.4),
                                  fillColor: Theme.of(context).hoverColor,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  onValidate: (value) {
                                    if (value == null || value.isEmpty) {
                                      return getTranslated('subject_is_required', context);
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: Dimensions.paddingSizeLarge),

                                CustomTextFieldWidget(
                                  controller: _messageController,
                                  title: getTranslated('message', context),
                                  isRequired: true,
                                  hintText: getTranslated('enter_message', context),
                                  maxLines: 5,
                                  isShowBorder: true,
                                  borderColor: Theme.of(context).primaryColor.withOpacity(0.4),
                                  fillColor: Theme.of(context).hoverColor,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  onValidate: (value) {
                                    if (value == null || value.isEmpty) {
                                      return getTranslated('message_is_required', context);
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                                Consumer<SupportProvider>(
                                  builder: (context, supportProvider, child) {
                                    return supportProvider.isLoading
                                        ? const Center(child: CircularProgressIndicator())
                                        : ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Theme.of(context).primaryColor,
                                        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(Dimensions.radiusSizeLarge),
                                        ),
                                        textStyle: rubikMedium.copyWith(color: Colors.white, fontSize: Dimensions.fontSizeDefault),
                                      ),
                                      onPressed: () {
                                        if (_formKey.currentState!.validate()) {
                                          supportProvider.sendSupportTicket(
                                            _emailController.text,
                                            _phoneController.text,
                                            _subjectController.text,
                                            _messageController.text,
                                          ).then((response) {
                                            if (response.isSuccess) {
                                              showCustomSnackBar(getTranslated('message_sent_successfully', context), context, isError: false);
                                              _emailController.clear();
                                              _phoneController.clear();
                                              _subjectController.clear();
                                              _messageController.clear();
                                            } else {
                                              showCustomSnackBar(response.error, context);
                                            }
                                          });
                                        }
                                      },
                                      child: Text(getTranslated('submit', context).toUpperCase(), style: rubikMedium.copyWith(color: Colors.white)),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),


              ]),
            ),
          ),
        ))),

        const FooterWebWidget(footerType: FooterType.sliver),


      ]),
    );
  }
}

