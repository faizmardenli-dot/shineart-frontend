import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shineart_user/features/category/providers/category_provider.dart';
import 'package:shineart_user/helper/responsive_helper.dart';
import 'package:shineart_user/localization/language_constrants.dart';
import 'package:shineart_user/utill/dimensions.dart';
import 'package:shineart_user/utill/images.dart';
import 'package:shineart_user/utill/styles.dart';

class SubCategoryGridWidget extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onSelect;

  const SubCategoryGridWidget({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final categoryProvider = Provider.of<CategoryProvider>(context);
    final subCategories = categoryProvider.subCategoryList ?? [];

    if (subCategories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 20, 10, 10),
          child: Text(
            getTranslated('sub_categories', context),
            style: rubikMedium.copyWith(fontSize: Dimensions.fontSizeOverLarge),
          ),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeDefault,
            vertical: Dimensions.paddingSizeSmall,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: ResponsiveHelper.isDesktop(context) ? 6 : 3,
            crossAxisSpacing: 16,
            mainAxisSpacing: 18,
            childAspectRatio: 1,
          ),
          itemCount: subCategories.length,
          itemBuilder: (context, index) {
            final item = subCategories[index];
            final isSelected = index == selectedIndex - 1;

            return InkWell(
              onTap: () => onSelect(index + 1),
              borderRadius: BorderRadius.circular(8),
              child: Column(
                children: [
              Expanded(
  child: Stack(
    children: [
      Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: FadeInImage.assetNetwork(
            placeholder: Images.placeholder(context),
            image: item.banner ?? '',
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            imageErrorBuilder: (c, o, t) =>
                Image.asset(Images.placeholder(context), fit: BoxFit.cover),
          ),
        ),
      ),
      if (isSelected)
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: Theme.of(context).primaryColor,
              width: 3,
            ),
          ),
        ),
    ],
  ),
),

 const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: Center(
                      child: Text(
                        item.name ?? '',
                        style: rubikMedium.copyWith(
                          fontSize: Dimensions.fontSizeSmall,
                          color: isSelected
                              ? Theme.of(context).primaryColor
                              : Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.color,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
