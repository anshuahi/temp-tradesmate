import 'dart:io';

import 'package:flutter/material.dart';

import '../../utils/id_util.dart';
import '../../utils/utils.dart';
import 'custom_hero.dart';
import 'custom_ink_well.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Function() onClick;
  final String heroTag;
  final bool centerTitle;
  final bool removeBackButton;
  final List<Widget> actions;
  final double? elevation;
  final double? titleFontSize;
  final FontWeight? titleFontWeight;
  final Widget? titleWidget;

  const CustomAppBar({
    super.key,
    this.title = '',
    required this.onClick,
    this.heroTag = '',
    this.centerTitle = false,
    this.removeBackButton = false,
    this.actions = const <Widget>[],
    this.elevation,
    this.titleFontSize,
    this.titleFontWeight,
    this.titleWidget,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title:
          titleWidget ??
          (heroTag.isNotEmpty
              ? CustomHero(
                tag: heroTag,
                child: Text(
                  title,
                  style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(
                    fontSize:
                        titleFontSize ??
                        Theme.of(context).appBarTheme.titleTextStyle!.fontSize,
                    fontWeight:
                        titleFontWeight ??
                        Theme.of(
                          context,
                        ).appBarTheme.titleTextStyle!.fontWeight,
                  ),
                ),
              )
              : Padding(
                padding: EdgeInsets.only(
                  right:
                      centerTitle
                          ? 0
                          : isTabletDevice()
                          ? 40
                          : 18,
                ),
                child: Text(
                  title,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).appBarTheme.titleTextStyle!.copyWith(
                    fontSize:
                        titleFontSize ??
                        Theme.of(context).appBarTheme.titleTextStyle!.fontSize,
                    fontWeight:
                        titleFontWeight ??
                        Theme.of(
                          context,
                        ).appBarTheme.titleTextStyle!.fontWeight,
                  ),
                ),
              )),
      leadingWidth:
          removeBackButton
              ? (isTabletDevice() ? 40 : 17)
              : (isTabletDevice() ? 95 : 54),
      leading:
          removeBackButton
              ? const SizedBox()
              : CustomInkWell(
                id: btnAppBarBack,
                shape: BorderRadius.circular(50),
                onTap: onClick,
                child: Icon(
                  Platform.isIOS ? Icons.arrow_back_ios_new : Icons.arrow_back,
                  color: Colors.black,
                ),
              ),
      centerTitle: centerTitle,
      actions: actions,
      elevation: elevation,
    );
  }

  @override
  Size get preferredSize => AppBar().preferredSize;
}
