import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class CustomImageSvg extends StatelessWidget {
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
  final BoxConstraints? constraints;

  const CustomImageSvg({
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
    this.constraints,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: constraints,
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
              ? SvgPicture.network(
            path,
            width: imageWidth,
            // color: tintColor,
            colorFilter: tintColor != null
                ? ColorFilter.mode(tintColor!, BlendMode.srcIn)
                : null,
            fit: fit,
            placeholderBuilder: (BuildContext context) =>
            const SizedBox(),
          )
              : SvgPicture.asset(
            path,
            // color: tintColor,
            colorFilter: tintColor != null
                ? ColorFilter.mode(tintColor!, BlendMode.srcIn)
                : null,
            width: imageWidth,
            height: imageHeight,
            fit: fit,
            placeholderBuilder: (BuildContext context) =>
            const SizedBox(),
          ),
        ),
      ),
    );
  }
}
