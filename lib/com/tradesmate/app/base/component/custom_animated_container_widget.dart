import 'package:flutter/material.dart';

class CustomAnimatedContainerWidget extends StatelessWidget {
  const CustomAnimatedContainerWidget({
    super.key,
    required this.isExpanded,
    required this.child,
    this.expandedHeight,
    this.collapsedHeight,
  });

  final bool isExpanded;
  final double? expandedHeight;
  final double? collapsedHeight;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      height: isExpanded ? expandedHeight : collapsedHeight,
      duration: const Duration(milliseconds: 150),
      child: child,
    );
  }
}
