import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/common/models/category_model.dart';
import 'package:shineart_user/common/widgets/on_hover.dart';
import 'package:shineart_user/common/widgets/text_hover_widget.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/routes.dart';

class SideMenuWidget extends StatelessWidget {
  final Color textColor;
  const SideMenuWidget({super.key, this.textColor = Colors.white});

  @override
  Widget build(BuildContext context) {
  final bool isRTL = Directionality.of(context) == TextDirection.rtl ||
    Localizations.localeOf(context).languageCode.toLowerCase().startsWith('ar');
    return Container(
      width: 300,
      decoration: BoxDecoration(
        color: Colors.transparent,
        
      ),
      child: Align(
        alignment: isRTL ? Alignment.centerRight : Alignment.centerLeft,
        child: Column(
          children: [
            // App Logo
            Container(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: isRTL ? [
                 
                  InkWell(
                    onTap: () => RouteHelper.getDashboardRoute(context, 'home'),
                    child: Image.asset(
                      'assets/image/logo.jpg',
                      height: 80,
                      width: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'شاين آرت',
                    style: TextStyle(
                      color: Color.fromARGB(255, 229, 35, 42),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ] : [
                  InkWell(
                    onTap: () => RouteHelper.getDashboardRoute(context, 'home'),
                    child: Image.asset(
                      'assets/image/logo.jpg',
                      height: 80,
                      width: 80,
                      fit: BoxFit.contain,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'ShineArt',
                    style: TextStyle(
                      color: Color.fromARGB(255, 229, 35, 42),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            // Categories List
            Expanded(
              child: Consumer<CategoryProvider>(
                builder: (context, categoryProvider, child) {
                   if(categoryProvider.categoryList == null) {
                        return const SizedBox();
                      }
                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: categoryProvider.categoryList?.length,
                    itemBuilder: (context, index) {
                     
                      final category = categoryProvider.categoryList![index];
                      return SubMenuWidget(category: category, textColor: textColor);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SubMenuWidget extends StatefulWidget {
  final CategoryModel category;
  final Color textColor;
  const SubMenuWidget({super.key, required this.category, this.textColor = Colors.white});

  @override
  State<SubMenuWidget> createState() => _SubMenuWidgetState();
}

class _SubMenuWidgetState extends State<SubMenuWidget> {
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();
  // Hover state flags for parent tile and the overlay itself.
  bool _hoveringParent = false;
  bool _hoveringOverlay = false;
  bool get _isHovering => _hoveringParent || _hoveringOverlay;
  double? _submenuTop;
  double? _submenuHeight;
  double _arrowOffset = 0; // distance from top of submenu panel to arrow pointer
  Timer? _hideTimer;

  void _showSubMenu() {
    if (widget.category.subCategories == null ||
        widget.category.subCategories!.isEmpty) {
      return;
    }
    _hideTimer?.cancel();
    _calculateSubmenuGeometry();
    if (_overlayEntry == null) {
      _overlayEntry = _createOverlayEntry();
      Overlay.of(context).insert(_overlayEntry!);
    } else {
      // Rebuild to update geometry if needed
      _overlayEntry!.markNeedsBuild();
    }
  }

  void _hideSubMenu() {
    _hideTimer?.cancel();
    _overlayEntry?.remove();
    _overlayEntry = null;
    setState(() {});
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(milliseconds: 50), () {
      if (!_isHovering) _hideSubMenu();
    });
  }


  void _calculateSubmenuGeometry() {
    try {
      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox == null) return;
      final offset = renderBox.localToGlobal(Offset.zero);
      final screenHeight = MediaQuery.of(context).size.height;
      const padding = Dimensions.paddingSizeSmall; // 8.0 typically
      const rowHeight = 48.0; // approximate tile height per grid row
      const columns = 2;
      final itemCount = widget.category.subCategories!.length;
      final rows = (itemCount / columns).ceil();
      final desiredHeight = rows * rowHeight + (rows - 1) * padding + padding * 2;
      final maxHeight = screenHeight - 40; // margin from screen edges
      double height = desiredHeight.clamp(0, maxHeight);
      double top = offset.dy;
      if (top + height > screenHeight - 20) {
        top = (screenHeight - 20) - height; // shift up to stay on screen
      }
      if (top < 20) top = 20; // top margin
      _submenuTop = top;
      _submenuHeight = height + 40;
      // Arrow offset (distance from top of panel to pointer). Ensure inside panel.
      _arrowOffset = (offset.dy - top) + 16; // shift a bit for aesthetics
      _arrowOffset = _arrowOffset.clamp(12, (height - 24));
    } catch (_) {
      // ignore geometry errors
    }
  }

  OverlayEntry _createOverlayEntry() {
     bool isRTL = Directionality.of(context) == TextDirection.rtl ||
      Localizations.localeOf(context).languageCode.toLowerCase().startsWith('ar');
    return OverlayEntry(
      builder: (context) => Positioned(
        left: isRTL ? null : 250,
        right: isRTL ? 250 : null,
        top: _submenuTop ?? 0,
        width: 420,
        height: _submenuHeight,
        child: MouseRegion(
          onEnter: (_) {
            _hoveringOverlay = true;
            _hideTimer?.cancel();
          },
          onExit: (_) {
            _hoveringOverlay = false;
            _startHideTimer();
          },
          child: Material(
            color: Colors.transparent,
            child: Stack(
              children: [
                // Panel
                Container(
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(255, 255, 255, 255),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: const Color.fromARGB(255, 170, 170, 170), width: 1),
                
                  ),
                  child: GridView.builder(
                    padding: const EdgeInsets.only(
                      left: Dimensions.paddingSizeSmall * 2,
                      right: Dimensions.paddingSizeSmall * 2,
                      top: Dimensions.paddingSizeSmall * 1,
                      bottom: Dimensions.paddingSizeSmall * 2,
                    ),
                    shrinkWrap: true,
                    physics: const ClampingScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 3.6,
                      crossAxisSpacing: Dimensions.paddingSizeSmall * 2,
                      mainAxisSpacing: Dimensions.paddingSizeSmall * 1.5,
                    ),
                    itemCount: widget.category.subCategories!.length,
                    itemBuilder: (context, index) {
                      final subCategory = widget.category.subCategories![index];
                      
                      return OnHover(
                        child: 
                         TextHoverWidget(builder: (hovered)=> Padding(
                              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
                              child: 
                              InkWell(
                          borderRadius: BorderRadius.circular(4),
                          onTap: () {
                            _hideSubMenu();
                            RouteHelper.getCategoryRoute(context,  widget.category, subCategoryId: subCategory.id, action: RouteAction.push);
                          },
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              subCategory.name ?? '',
                              maxLines: 2,
                              textAlign: TextAlign.left,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.black87,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: .2,
                              ),
                            ),
                          ),
                        ),
                        ),
                         ),
                      );
                    },
                  ),
                ),
                // Arrow pointer
                Positioned(
                  left: isRTL ? null : -10,
                  right: isRTL ? -10 : null,
                  top: _arrowOffset - 10,
                  child: Transform.rotate(
                    angle: isRTL ? 3.14159 : 0,
                    child: CustomPaint(
                      size: const Size(20, 20),
                      painter: _ArrowPainter(color: Colors.white, shadow: true),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _overlayEntry?.remove();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
      bool isRTL = Directionality.of(context) == TextDirection.rtl ||
      Localizations.localeOf(context).languageCode.toLowerCase().startsWith('ar');
    return MouseRegion(
      onEnter: (_) {
        _hoveringParent = true;
        _showSubMenu();
      },
      onExit: (_) {
        _hoveringParent = false;
        _startHideTimer();
      },
      child: CompositedTransformTarget(
        link: _layerLink,
        child: ListTile(
          title: Text(
            widget.category.name ?? '',
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : widget.textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          trailing: (widget.category.subCategories != null &&
                  widget.category.subCategories!.isNotEmpty)
              ? Icon(
                  isRTL ? Icons.chevron_right : Icons.chevron_left,
                  color: Theme.of(context).brightness == Brightness.dark
                      ? Colors.white
                      : widget.textColor,
                )
              : null,
          onTap: () {
            RouteHelper.getCategoryRoute(
                context, widget.category,
                action: RouteAction.push);
          },
        ),
      ),
    );
  }
}

// Painter for the small arrow that points from the parent menu tile to the submenu panel.
class _ArrowPainter extends CustomPainter {
  final Color color;
  final bool shadow;
  _ArrowPainter({required this.color, this.shadow = false});

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height / 2)
      ..lineTo(size.width - 6, 0)
      ..lineTo(size.width - 6, size.height)
      ..close();

    if (shadow) {
      final shadowPaint = Paint()
        ..color = Colors.black.withOpacity(0.1)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.save();
      canvas.translate(2, 2);
      canvas.drawPath(path, shadowPaint);
      canvas.restore();
    }

    final paint = Paint()..color = color;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.shadow != shadow;
}
