import 'package:flutter/material.dart';
import 'package:aavak_egs/custom/custom_text.dart';
import 'package:aavak_egs/theme/app_colors.dart';

class CustomAppbar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final bool showDrawer;
  final List<Widget> actions;

  const CustomAppbar({
    super.key,
    required this.title,
    this.showDrawer = true,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.screenBackground,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      title: CustomText(
        text: title,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Colors.white,
      ),
      leading: showDrawer
          ? Builder(
              builder: (context) {
                return IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () {
                    Scaffold.of(context).openDrawer();
                  },
                );
              },
            )
          : null,
      actions: actions,
      bottom: PreferredSize(
        preferredSize: Size.fromHeight(1),
        child: Container(
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.darkDivider, width: 1)),
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => Size(double.infinity, kToolbarHeight);
}

/// A lightweight white AppBar used across product/category screens.
class SimpleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? titleWidget;
  final bool showBack;
  final List<Widget> actions;

  const SimpleAppBar({
    super.key,
    this.title,
    this.titleWidget,
    this.showBack = false,
    this.actions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: Colors.black,
      surfaceTintColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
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
              ? Text(title!, style: const TextStyle(color: Colors.black))
              : null),
      actions: actions,
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
