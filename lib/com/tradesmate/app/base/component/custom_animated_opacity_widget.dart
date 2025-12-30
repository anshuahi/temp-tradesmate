import 'package:flutter/material.dart';

class CustomAnimatedOpacityWidget extends StatelessWidget {
  const CustomAnimatedOpacityWidget({
    Key? key,
    required this.isVisible,
    required this.child,
  }) : super(key: key);

  final bool isVisible;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 150),
      child: child,
    );
  }
}
