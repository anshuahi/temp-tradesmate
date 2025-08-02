import 'package:flutter/material.dart';

class CustomAnimatedSwitcherWidget extends StatelessWidget {
  const CustomAnimatedSwitcherWidget({
    Key? key,
    required this.isVisible,
    required this.child,
    required this.replacement,
    this.transitionBuilder = AnimatedSwitcher.defaultTransitionBuilder,
  }) : super(key: key);

  final bool isVisible;
  final Widget child;
  final Widget replacement;
  final AnimatedSwitcherTransitionBuilder transitionBuilder;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      reverseDuration: const Duration(milliseconds: 150),
      transitionBuilder: transitionBuilder,
      child: isVisible ? Container(
        key: ValueKey<int>(DateTime.now().millisecondsSinceEpoch),
        child: child,
      ) : Container(
        key: ValueKey<int>(DateTime.now().millisecondsSinceEpoch + 100),
        child: replacement,
      ),
    );
  }
}
