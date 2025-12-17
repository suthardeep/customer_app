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
