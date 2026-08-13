import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shineart_user/common/widgets/custom_asset_image_widget.dart';
import 'package:shineart_user/features/auth/widgets/code_picker_widget.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';

class CustomTextFieldWidget extends StatefulWidget {
  final String? hintText;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final FocusNode? nextFocus;
  final TextInputType inputType;
  final TextInputAction inputAction;
  final Color? fillColor;
  final int maxLines;
  final bool isPassword;
  final bool isCountryPicker;
  final bool isShowBorder;
  final bool isIcon;
  final bool isShowSuffixIcon;
  final bool isShowPrefixIcon;
  final Function? onTap;
  final Function? onSuffixTap;
  final IconData? suffixIconUrl;
  final String? suffixAssetUrl;
  final IconData? prefixIconUrl;
  final String? prefixAssetUrl;
  final bool isSearch;
  final Function? onSubmit;
  final bool isEnabled;
  final TextCapitalization capitalization;
  final bool isElevation;
  final bool isPadding;
  final Function? onChanged;
  final String? Function(String?)? onValidate;
  final Color? imageColor;
  final String? title;
  final bool isRequired;
  final String? countryDialCode;

  /// When true the country code picker opens on tap, when false the dial code
  /// is shown as a fixed (non-interactive) label, e.g. for single-country apps.
  final bool showCountryPicker;
  final Color? prefixAssetImageColor;
  final Function(CountryCode countryCode)? onCountryChanged;
  final bool isToolTipSuffix;
  final String? toolTipMessage;
  final GlobalKey? toolTipKey;
  final bool isSuffixIconLoading;
  final Color? borderColor;
  final double? hintFontSize;
  final EdgeInsetsGeometry? contentPadding;
  final int? maxLength;
  final TextStyle? titleTextStyle;
  final TextAlign textAlign;
  final TextDirection? textDirection;

  const CustomTextFieldWidget({
    super.key,
    this.hintText = 'Write something...',
    this.controller,
    this.focusNode,
    this.nextFocus,
    this.isEnabled = true,
    this.inputType = TextInputType.text,
    this.inputAction = TextInputAction.next,
    this.maxLines = 1,
    this.onSuffixTap,
    this.fillColor,
    this.onSubmit,
    this.capitalization = TextCapitalization.none,
    this.isCountryPicker = false,
    this.isShowBorder = false,
    this.isShowSuffixIcon = false,
    this.isShowPrefixIcon = false,
    this.onTap,
    this.isIcon = false,
    this.isPassword = false,
    this.suffixIconUrl,
    this.prefixIconUrl,
    this.isSearch = false,
    this.isElevation = true,
    this.onChanged,
    this.prefixAssetImageColor,
    this.isPadding = true,
    this.suffixAssetUrl,
    this.prefixAssetUrl,
    this.onValidate,
    this.imageColor,
    this.title,
    this.isRequired = false,
    this.countryDialCode,
    this.showCountryPicker = true,
    this.onCountryChanged,
    this.hintFontSize,
    this.toolTipKey,
    this.toolTipMessage,
    this.isToolTipSuffix = false,
    this.isSuffixIconLoading = false,
    this.borderColor,
    this.contentPadding,
    this.maxLength,
    this.titleTextStyle,
    this.textAlign = TextAlign.start,
    this.textDirection,
  });

  @override
  State<CustomTextFieldWidget> createState() => _CustomTextFieldWidgetState();
}

class _CustomTextFieldWidgetState extends State<CustomTextFieldWidget> {
  bool _obscureText = true;
  bool isFocusActive = false;

  // Live text direction derived from the field's actual content so that
  // Arabic input is rendered RTL even when the app locale is English.
  TextDirection? _contentDirection;

  // Matches the first "strong" directional character. Arabic/Hebrew ranges
  // trigger RTL; Latin digits/letters keep LTR. Weak characters (spaces,
  // punctuation) are skipped so the direction follows the first real glyph.
  static final RegExp _rtlChar = RegExp(
      r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF'
      r'\u0590-\u05FF\uFB1D-\uFB4F]');

  TextDirection _resolveDirection() {
    // Explicit caller value always wins.
    if (widget.textDirection != null) return widget.textDirection!;

    // If the field already has content, derive the direction from it so
    // Arabic text is rendered correctly even when the app locale is English.
    final String text = widget.controller?.text ?? '';
    if (text.isNotEmpty) {
      return _rtlChar.hasMatch(text) ? TextDirection.rtl : TextDirection.ltr;
    }

    // Empty field: fall back to the app locale.
    return Localizations.localeOf(context).languageCode == 'ar'
        ? TextDirection.rtl
        : TextDirection.ltr;
  }

  void _onControllerChanged() {
    final TextDirection next = _resolveDirection();
    if (next != _contentDirection) {
      _contentDirection = next;
      if (mounted) setState(() {});
    }
  }

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerChanged);
    widget.focusNode?.addListener(() {
      isFocusActive = widget.focusNode!.hasFocus;
      setState(() {});
    });
    widget.toolTipKey != null ? showAndCloseTooltip(widget.toolTipKey) : null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Locale-dependent initialization must happen here, not in initState(),
    // because Localizations.localeOf(context) requires inherited widgets to
    // be available. This is also called when the locale changes at runtime.
    final TextDirection next = _resolveDirection();
    if (next != _contentDirection) {
      _contentDirection = next;
    }
  }

  @override
  void didUpdateWidget(covariant CustomTextFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      widget.controller?.addListener(_onControllerChanged);
    }
    if (oldWidget.textDirection != widget.textDirection) {
      _contentDirection = _resolveDirection();
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    super.dispose();
  }

  Future showAndCloseTooltip(var key) async {
    await Future.delayed(const Duration(milliseconds: 10));
    final dynamic tooltip = key.currentState;
    tooltip?.ensureTooltipVisible();
    await Future.delayed(const Duration(milliseconds: 10));
    tooltip?.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    // Determine text direction: explicit caller value wins, otherwise we
    // detect from the field's actual content (so Arabic input is RTL even
    // when the app locale is English), falling back to the app locale when
    // the field is empty.
    //
    // Why this matters: Flutter Web renders a hidden HTML <input> for every
    // TextField and sets its `dir` attribute from the nearest Directionality
    // ancestor. When the surrounding app is LTR (the default) and the user
    // types Arabic, the browser's bidi algorithm reverses the characters,
    // producing "مسب" instead of "بسم". Wrapping the field with an explicit
    // Directionality (and passing textDirection to TextFormField) forces the
    // underlying input to use dir="rtl" so Arabic characters are inserted in
    // the correct order while leaving the rest of the UI layout untouched.
    final TextDirection effectiveTextDirection =
        _contentDirection ?? _resolveDirection();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.title?.isNotEmpty ?? false) ...[
          RichText(
              text: TextSpan(children: [
            TextSpan(
              text: widget.title,
              style: widget.titleTextStyle ??
                  rubikMedium.copyWith(
                      color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
            if (widget.isRequired)
              TextSpan(
                text: '*',
                style: rubikMedium.copyWith(
                    color: Theme.of(context).colorScheme.error),
              ),
          ])),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        ],
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(
                ResponsiveHelper.isDesktop(context) ? 20 : 12),
          ),
          child: Directionality(
            textDirection: effectiveTextDirection,
            child: TextFormField(
              maxLength: widget.maxLength,
              maxLengthEnforcement: MaxLengthEnforcement.enforced,
              maxLines: widget.maxLines,
              controller: widget.controller,
              focusNode: widget.focusNode,
              style: Theme.of(context).textTheme.displayMedium!.copyWith(
                  color: Theme.of(context).textTheme.bodyLarge!.color,
                  fontSize: Dimensions.fontSizeLarge),
              textInputAction: widget.inputAction,
              keyboardType: widget.inputType,
              cursorColor: Theme.of(context).primaryColor,
              textCapitalization: widget.capitalization,
              enabled: widget.isEnabled,
              autofocus: false,
              textAlign: widget.textAlign,
              textDirection: effectiveTextDirection,
              //onChanged: widget.isSearch ? widget.languageProvider.searchLanguage : null,
              obscureText: widget.isPassword ? _obscureText : false,
              inputFormatters: widget.inputType == TextInputType.phone
                  ? <TextInputFormatter>[
                      FilteringTextInputFormatter.allow(RegExp('[0-9+]'))
                    ]
                  : null,
              decoration: InputDecoration(
                counterText: '',
                contentPadding: widget.contentPadding ??
                    EdgeInsets.symmetric(
                        vertical: Dimensions.paddingSizeSmall,
                        horizontal: widget.isPadding ? 22 : 0),
                enabledBorder: !widget.isShowBorder
                    ? InputBorder.none
                    : OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusSizeDefault),
                        borderSide: BorderSide(
                            width: 1,
                            color: widget.borderColor ??
                                Theme.of(context)
                                    .hintColor
                                    .withValues(alpha: 0.2)),
                      ),
                focusedBorder: !widget.isShowBorder
                    ? InputBorder.none
                    : OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusSizeDefault),
                        borderSide: BorderSide(
                            width: 1,
                            color: widget.borderColor ??
                                Theme.of(context)
                                    .primaryColor
                                    .withValues(alpha: 0.5)),
                      ),
                border: !widget.isShowBorder
                    ? InputBorder.none
                    : OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(Dimensions.radiusSizeDefault),
                        borderSide: BorderSide(
                            width: 1,
                            color: widget.borderColor ??
                                Theme.of(context)
                                    .hintColor
                                    .withValues(alpha: 0.2)),
                      ),
                isDense: true,
                hintText: widget.hintText,
                fillColor: widget.fillColor ?? Theme.of(context).cardColor,
                hintStyle: rubikRegular.copyWith(
                    fontSize: widget.hintFontSize ?? Dimensions.fontSizeDefault,
                    color: Theme.of(context).hintColor.withValues(alpha: 0.6)),
                filled: true,
                prefixIcon: widget.isShowPrefixIcon
                    ? IconButton(
                        padding: const EdgeInsets.all(0),
                        icon: widget.prefixAssetUrl != null
                            ? Image.asset(
                                widget.prefixAssetUrl!,
                                color: widget.prefixAssetImageColor ??
                                    Theme.of(context).primaryColor,
                                scale: 2.5,
                              )
                            : Icon(
                                widget.prefixIconUrl,
                                color: widget.prefixAssetImageColor ??
                                    Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color
                                        ?.withValues(alpha: 0.6),
                              ),
                        onPressed: () {},
                      )
                    : widget.countryDialCode != null
                        ? Padding(
                            padding: EdgeInsets.only(
                                left: widget.isShowBorder == true ? 10 : 0),
                            child:
                                Row(mainAxisSize: MainAxisSize.min, children: [
                              widget.showCountryPicker
                                  ? CodePickerWidget(
                                      onChanged: widget.onCountryChanged,
                                      initialSelection: widget.countryDialCode,
                                      favorite: [widget.countryDialCode ?? ""],
                                      countryFilter: [
                                        widget.countryDialCode ?? ""
                                      ],
                                      showDropDownButton: true,
                                      padding: EdgeInsets.zero,
                                      showFlagMain: true,
                                      showFlagDialog: true,
                                      dialogSize: Size(
                                          Dimensions.webScreenWidth / 2,
                                          size.height * 0.6),
                                      dialogBackgroundColor:
                                          Theme.of(context).cardColor,
                                      //barrierColor: Get.isDarkMode?Colors.black.withValues(alpha: 0.4):null,
                                      textStyle: rubikRegular.copyWith(
                                          fontSize: Dimensions.fontSizeSmall,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge!
                                              .color),
                                    )
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: Text(
                                        widget.countryDialCode ?? '',
                                        style: rubikMedium.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeSmall,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodyLarge!
                                                .color),
                                      ),
                                    ),
                            ]))
                        : null,
                prefixIconConstraints:
                    const BoxConstraints(minWidth: 23, maxHeight: 20),
                suffixIconConstraints: const BoxConstraints(
                  minWidth: 25, // Adjust these values to fit the design
                  minHeight: 25,
                  maxWidth: 35,
                  maxHeight: 35,
                ),
                suffixIcon: widget.isShowSuffixIcon
                    ? widget.isPassword
                        ? IconButton(
                            icon: Icon(
                                _obscureText
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                color: Theme.of(context)
                                    .primaryColor
                                    .withValues(alpha: 0.3)),
                            onPressed: _toggle)
                        : widget.isIcon
                            ? IconButton(
                                onPressed:
                                    widget.onSuffixTap as void Function()?,
                                icon: ResponsiveHelper.isDesktop(context)
                                    ? Image.asset(
                                        widget.suffixAssetUrl!,
                                        width: 18,
                                        height: 18,
                                        color: widget.imageColor ??
                                            Theme.of(context).primaryColor,
                                      )
                                    : Icon(widget.suffixIconUrl,
                                        color: Theme.of(context)
                                            .primaryColor
                                            .withValues(alpha: 0.6)),
                              )
                            : widget.isToolTipSuffix
                                ? Tooltip(
                                    key: widget.toolTipKey,
                                    preferBelow: false,
                                    margin: const EdgeInsets.only(
                                        top: Dimensions.paddingSizeSmall),
                                    triggerMode: TooltipTriggerMode.manual,
                                    message: widget.toolTipMessage ?? '',
                                    child: IconButton(
                                        onPressed: widget.onSuffixTap as void
                                            Function()?,
                                        icon: CustomAssetImageWidget(
                                          widget.suffixAssetUrl!,
                                          width: 18,
                                          height: 18,
                                        )),
                                  )
                                : widget.isSuffixIconLoading
                                    ? Container(
                                        height: 15,
                                        width: 15,
                                        padding: const EdgeInsets.all(
                                            Dimensions.paddingSizeSmall),
                                        child:
                                            const CircularProgressIndicator(),
                                      )
                                    : null
                    : null,
              ),
              onTap: widget.onTap as void Function()?,
              onChanged: widget.onChanged as void Function(String)?,
              onFieldSubmitted: (text) => widget.nextFocus != null
                  ? FocusScope.of(context).requestFocus(widget.nextFocus)
                  : widget.onSubmit != null
                      ? widget.onSubmit!(text)
                      : null,
              validator: widget.onValidate,
            ),
          ),
        ),
      ],
    );
  }

  void _toggle() {
    setState(() {
      _obscureText = !_obscureText;
    });
  }
}
