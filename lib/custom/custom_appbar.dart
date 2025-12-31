import 'package:aavak_egs/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:get/utils.dart';

class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final bool showBack;
  final bool showBottomDivider;
  final List<Widget> actions;

  const SimpleAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.showBack = false,
    this.showBottomDivider = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.lightSurface,
      foregroundColor: AppColors.lightText,
      surfaceTintColor: AppColors.lightSurface,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      titleSpacing: showBack ? 0 : 16,
      leading: showBack
          ? InkWell(
              onTap: () => Navigator.of(context).maybePop(),
              child: const Padding(
                padding: EdgeInsets.only(left: 15.0),
                child: Icon(Icons.arrow_back_ios_new, size: 16),
              ),
            )
          : null,
      title:
          titleWidget ??
          (title != null
              ? Text(title!, style: const TextStyle(color: AppColors.lightText))
              : null),
      actions: actions,
      bottom: showBottomDivider
          ? PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(
                color: AppColors.borderEE,
                height: 1,
              ).paddingSymmetric(vertical: 5),
            )
          : null,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
