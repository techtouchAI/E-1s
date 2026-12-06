import 'package:flutter/material.dart';

/// English book text: always left-to-right with a Latin font, even inside
/// the right-to-left Arabic UI. `_word_` is rendered underlined.
class EnglishText extends StatelessWidget {
  const EnglishText(
    this.text, {
    super.key,
    this.style,
    this.textAlign = TextAlign.left,
    this.selectable = false,
    this.maxLines,
  });

  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool selectable;
  final int? maxLines;

  static const String fontFamily = 'Arimo';

  static TextStyle styleOf(BuildContext context, [TextStyle? base]) =>
      (base ?? Theme.of(context).textTheme.bodyLarge ?? const TextStyle())
          .copyWith(fontFamily: fontFamily, fontFamilyFallback: const <String>['Cairo'], height: 1.5);

  static List<InlineSpan> spans(String text, TextStyle style) {
    final pattern = RegExp(r'_([^_\n]+)_');
    final spans = <InlineSpan>[];
    var last = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > last) spans.add(TextSpan(text: text.substring(last, m.start)));
      spans.add(TextSpan(
        text: m.group(1),
        style: const TextStyle(decoration: TextDecoration.underline),
      ));
      last = m.end;
    }
    if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final resolved = styleOf(context, style);
    final span = TextSpan(style: resolved, children: spans(text, resolved));
    return Directionality(
      textDirection: TextDirection.ltr,
      child: selectable
          ? SelectableText.rich(span, textAlign: textAlign, maxLines: maxLines)
          : Text.rich(span, textAlign: textAlign, maxLines: maxLines,
              overflow: maxLines == null ? null : TextOverflow.ellipsis),
    );
  }
}
