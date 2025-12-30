import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomImage extends StatelessWidget {
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry padding;
  final String path;
  final double? imageWidth;
  final double? imageHeight;
  final BoxFit fit;
  final bool isImageRound;
  final Color? tintColor;
  final Color background;
  final Color borderColor;
  final BorderRadius? borderRadius;
  final bool isNetworkImage;

  const CustomImage({
    Key? key,
    this.margin = const EdgeInsets.all(0),
    this.padding = const EdgeInsets.all(0),
    required this.path,
    this.imageWidth,
    this.imageHeight,
    this.fit = BoxFit.cover,
    this.isImageRound = false,
    this.tintColor,
    this.background = Colors.transparent,
    this.borderColor = Colors.transparent,
    this.borderRadius,
    this.isNetworkImage = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: imageWidth,
      height: imageHeight,
      margin: margin,
      decoration: isImageRound
          ? BoxDecoration(
              shape: BoxShape.circle,
              color: background,
              border: Border.all(color: borderColor))
          : BoxDecoration(color: background),
      child: Padding(
        padding: padding,
        child: ClipRRect(
          borderRadius: borderRadius ??
              BorderRadius.all(isImageRound
                  ? Radius.circular(imageHeight ?? 2 / 2)
                  : const Radius.circular(0.0)),
          child: isNetworkImage
              ? Image.network(
                  path,
                  width: imageWidth,
                  height: imageHeight,
                  fit: fit,
                  color: tintColor,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(),
                  loadingBuilder: (context, child, loadingProgress) =>
                      loadingProgress == null ? child : const SizedBox(),
                )
              : Image.asset(
                  path,
                  width: imageWidth,
                  height: imageHeight,
                  fit: fit,
                  color: tintColor,
                  errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(),
                ),
        ),
      ),
    );
  }
}
