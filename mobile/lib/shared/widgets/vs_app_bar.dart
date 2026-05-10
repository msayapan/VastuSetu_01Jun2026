import 'package:flutter/material.dart';

import '../../app/theme.dart';

/// Standard VastuSetu AppBar. Use this in stub screens for consistency.
class VsAppBar extends StatelessWidget implements PreferredSizeWidget {
  const VsAppBar({
    required this.title,
    this.actions,
    this.leading,
    this.showBack = true,
    super.key,
  });

  final String title;
  final List<Widget>? actions;
  final Widget? leading;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Text(title),
      automaticallyImplyLeading: showBack,
      leading: leading,
      actions: actions,
      backgroundColor: VsColors.background,
      surfaceTintColor: Colors.transparent,
    );
  }
}
