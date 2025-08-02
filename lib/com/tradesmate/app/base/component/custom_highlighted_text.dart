import 'package:flutter/material.dart';

class CustomHighlightedText extends StatelessWidget {
  final String searchString;
  final String text;
  final TextStyle normalTextStyle;
  final TextStyle highlightedTextStyle;

  final Alignment? alignment;
  final int? maxLines;
  final bool softWrap;
  final TextAlign textAlign;
  final EdgeInsets padding;
  final EdgeInsets margin;
  final int minLines;
  final BoxDecoration? decoration;

  const CustomHighlightedText({
    Key? key,
    required this.searchString,
    required this.text,
    required this.normalTextStyle,
    required this.highlightedTextStyle,
    this.alignment = Alignment.centerLeft,
    this.maxLines,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
    this.padding = EdgeInsets.zero,
    this.margin = EdgeInsets.zero,
    this.minLines = 0,
    this.decoration,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final matches = searchString.isEmpty ? <RegExpMatch>[] : RegExp(searchString.toLowerCase()).allMatches(text.toLowerCase()).toList();
    final parts = <InlineSpan>[];
    if (matches.isEmpty) {
      parts.add(TextSpan(
        text: text,
        style: normalTextStyle,
      ));
    } else {
      var i = 0;
      var matchIndex = 0;
      while (true) {
        /// if we moved through all matches, we can stop, and the rest
        /// of the text is not going to be highlighted
        if (matchIndex >= matches.length) {
          final end = text.substring(matches.last.end);
          if (end.isNotEmpty) {
            parts.add(TextSpan(
              text: text.substring(matches.last.end),
              style: normalTextStyle,
            ));
          }
          break;
        }
        final match = matches[matchIndex];

        /// if the start of the current match is after the current index
        /// then this parts should not be highlighted until the start of the match
        if (match.start > i) {
          final slice = text.substring(i, match.start);
          parts.add(TextSpan(
            text: slice,
            style: normalTextStyle,
          ));
          i = match.start;
          continue;
        }

        /// this part here is where it gets highlighted
        final slice = text.substring(match.start, match.end);
        parts.add(TextSpan(
          text: slice,
          style: highlightedTextStyle,
        ));
        matchIndex += 1;
        i = match.end;
      }
    }

    return Container(
      alignment: alignment,
      margin: margin,
      padding: padding,
      decoration: decoration,
      child: Stack(
        children: [
          Text.rich(
            TextSpan(
              children: parts,
            ),
            overflow: softWrap ? TextOverflow.visible : TextOverflow.ellipsis,
            maxLines: maxLines,
            softWrap: softWrap,
            textAlign: textAlign,
          ),
          minLines <= 0 ? const SizedBox() : Text(_getSpaceText()),
        ],
      ),
    );
    return Text.rich(
      TextSpan(
        children: parts,
      ),
    );
  }

  String _getSpaceText() {
    List<String> ss = List.generate(minLines - 1, (index) => '\n');
    return ss.toString().replaceAll('[', '').replaceAll(']', '').replaceAll(',', '');
  }
}
