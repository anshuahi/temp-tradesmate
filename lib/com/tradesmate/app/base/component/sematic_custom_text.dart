import 'package:flutter/material.dart';

class SemanticCustomText extends StatelessWidget {
  final String text;
  final TextStyle textStyle;
  final Alignment alignment;
  final int? maxLines;
  final bool softWrap;
  final TextAlign textAlign;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final int minLines;
  final BoxDecoration? decoration;
  final String id;

  const SemanticCustomText({
    Key? key,
    required this.text,
    required this.textStyle,
    this.alignment = Alignment.centerLeft,
    this.maxLines,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.minLines = 0,
    this.decoration,
    required this.id
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: id,
      child: Container(
        alignment: alignment,
        margin: margin,
        padding: padding,
        decoration: decoration,
        child: Stack(
          children: [
            Text(
              text,
              style: textStyle,
              overflow: softWrap ? TextOverflow.visible : TextOverflow.ellipsis,
              maxLines: maxLines,
              softWrap: softWrap,
              textAlign: textAlign,
            ),
            minLines <= 0 ? const SizedBox() : Text(_getSpaceText()),
          ],
        ),
      ),
    );
  }

  String _getSpaceText() {
    List<String> ss = List.generate(minLines - 1, (index) => '\n');
    return ss.toString().replaceAll('[', '').replaceAll(']', '').replaceAll(',', '');
  }
}
