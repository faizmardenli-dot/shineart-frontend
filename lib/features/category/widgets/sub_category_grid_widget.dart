import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/styles.dart';
import 'package:shineart_user/common/widgets/custom_image_widget.dart';
import 'package:shineart_user/utill/images.dart';

class SubCategoryGridWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onSelect;

  const SubCategoryGridWidget({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  Widget _buildAllItem(
      double itemWidth, double itemHeight, BuildContext context) {
    final isSelected = selectedIndex == 0;
    //final context = this.context; // أو استخدم Builder

    return GestureDetector(
      onTap: () => onSelect(0),
      child: Container(
        width: itemWidth,
        height: itemHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
      //    color: Theme.of(context).cardColor,
          // border: Border.all(
          //   color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          //   width: 2,
          // ),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(4.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    //     color: Theme.of(context).canvasColor,
                  ),
                  child: Icon(
                    Icons.grid_view,
                    size: 40,
                    color: Theme.of(context).hintColor,
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  getTranslated('all', context) ?? 'جميع',
                  textAlign: TextAlign.center,
                  style: rubikMedium.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubCategoryItem(
      {required dynamic sub,
      required int index,
      required double itemWidth,
      required double itemHeight,
      required BuildContext context}) {
    final isSelected = index == selectedIndex;

    return GestureDetector(
      onTap: () => onSelect(index),
      child: Container(
        width: itemWidth,
        height: itemHeight,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
         // color: Theme.of(context).cardColor,
          // border: Border.all(
          //  // color: isSelected ? Theme.of(context).primaryColor : Colors.transparent,
          //   width: 2,
          // ),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: ClipRRect(
                  //  borderRadius: BorderRadius.circular(8), // حواف دائرية (اختياري)
                  child: AspectRatio(
                    aspectRatio: 1 / 1, // النسبة المناسبة لصورك
                    child: CustomImageWidget(
                      image: ResponsiveHelper.isDesktop(context)
                          ? sub.image
                          : sub.image_thumb,
                      placeholder: Images.placeholder(context),
                      fit: BoxFit.fill,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 6,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  sub.name ?? '',
                  textAlign: TextAlign.center,
                  style: rubikMedium.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: isSelected
                        ? Theme.of(context).primaryColor
                        : Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final subCategories = categoryProvider.subCategoryList ?? [];

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveHelper.isDesktop(context)
            ? 0
            : Dimensions.paddingSizeDefault,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = ResponsiveHelper.isDesktop(context) ? 8 : 4;
          final itemWidth =
              (constraints.maxWidth - (12 * (crossAxisCount - 1))) /
                  crossAxisCount;
          final itemHeight = itemWidth / 0.6;

          // أضف "جميع" كأول عنصر
          final items = [
            _buildAllItem(itemWidth, itemHeight, context),
            ...subCategories.asMap().entries.map((entry) {
              final index = entry.key;
              final sub = entry.value;
              return _buildSubCategoryItem(
                  sub: sub,
                  index: index + 1, // +1 لأن 0 محجوز لـ "جميع"
                  itemWidth: itemWidth,
                  itemHeight: itemHeight,
                  context: context);
            }),
          ];

          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: items,
          );
        },
      ),
    );
  }
}
