import 'package:flutter/material.dart';
import 'package:to_do_app/core/widgets/circle_icon_button.dart';

AppBar taskFormAppBar(BuildContext context, String title) {
  return AppBar(
    leadingWidth: 64,
    leading: Padding(
      padding: const EdgeInsets.only(left: 16, top: 6, bottom: 6),
      child: CircleIconButton(
        icon: Icons.arrow_back_rounded,
        onPressed: () => Navigator.pop(context),
      ),
    ),
    centerTitle: true,
    title: Text(title),
  );
}