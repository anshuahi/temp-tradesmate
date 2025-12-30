// ignore_for_file: must_be_immutable

import 'dart:async';

import 'package:flutter/material.dart';

class CustomInkWell extends StatelessWidget {
  final Widget? child;
  final Function() onTap;
  final BorderRadiusGeometry? shape;
  final int acceptTime;
  bool _acceptClick = true;
  final String id;

  CustomInkWell({
    Key? key,
    this.child,
    required this.onTap,
    this.shape,
    this.acceptTime = 1000,
    required this.id,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: id,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: shape as BorderRadius?,
          onTap: () {
            if (_acceptClick) {
              _acceptClick = false;

              Timer(const Duration(milliseconds: 50), () {
                onTap();
              });

              Timer(Duration(milliseconds: acceptTime), () {
                _acceptClick = true;
              });
            }
          },
          child: child,
        ),
      ),
    );
  }
}
