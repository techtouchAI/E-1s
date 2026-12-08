import 'package:flutter/material.dart';

import '../../domain/models/exam.dart';
import '../../domain/services/exam_layout.dart';

/// Live, paper-like preview of an exam (same blocks as the Word/PDF
/// exports). Lays the paper out at A4 width in points and scales it to fit.
class ExamPaperPreview extends StatelessWidget {
  const ExamPaperPreview({super.key, required this.paper, this.withAnswers = false, this.zoom = 1});

  final ExamPaper paper;
  final bool withAnswers;

  /// Extra magnification on top of fit-to-width (`1` = fit). Wider papers
  /// scroll horizontally.
  final double zoom;

  /// A4 width in points.
  static const double pageWidth = 595.3;
  static const double marginH = 822 / 20;
  static const double marginV = 765 / 20;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = (constraints.maxWidth / pageWidth).clamp(0.3, 2.0) * zoom;
        final page = Center(
          child: SizedBox(
            width: pageWidth * scale,
            child: FittedBox(
              fit: BoxFit.fitWidth,
              alignment: Alignment.topCenter,
              child: Container(
                width: pageWidth,
                constraints: const BoxConstraints(minHeight: 842),
                padding: const EdgeInsets.symmetric(horizontal: marginH, vertical: marginV),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: const <BoxShadow>[
                    BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 2)),
                  ],
                  border: Border.all(color: const Color(0xFFDDDDDD)),
                ),
                child: _PaperBody(paper: paper, withAnswers: withAnswers),
              ),
            ),
          ),
        );
        if (zoom <= 1) return page;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: pageWidth * scale, child: page),
        );
      },
    );
  }
}

class _PaperBody extends StatelessWidget {
  const _PaperBody({required this.paper, required this.withAnswers});

  final ExamPaper paper;
  final bool withAnswers;

  @override
  Widget build(BuildContext context) {
    final family = paper.style.font.previewFamily;
    final size = paper.style.bodySizePt;
    final lineHeight = 1.3 * paper.style.lineSpacing;
    final itemGap = paper.style.itemSpacingPt;
    final questionGap = paper.style.questionSpacingPt / 2;
    TextStyle style({bool bold = false, double? fontSize, bool underline = false, bool italic = false, Color? color}) =>
        TextStyle(
          fontFamily: family,
          fontFamilyFallback: const <String>['Cairo'],
          fontSize: fontSize ?? size,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontStyle: italic ? FontStyle.italic : FontStyle.normal,
          decoration: underline ? TextDecoration.underline : null,
          color: color ?? Colors.black,
          height: lineHeight,
        );

    Widget marked(String text, TextStyle base, {bool underline = false, TextAlign align = TextAlign.left}) {
      return Text.rich(
        TextSpan(children: <InlineSpan>[
          for (final (part, u) in ExamLayout.underlineRuns(text))
            TextSpan(
              text: part,
              style: base.copyWith(decoration: (u || underline) ? TextDecoration.underline : null),
            ),
        ]),
        textAlign: align,
      );
    }

    final h = paper.header;
    final headerStyle = style(bold: true, fontSize: size + 0.5);
    final title = withAnswers ? '${h.examTitle} — Answer Key' : h.examTitle;
    final children = <Widget>[
      Table(
        columnWidths: const <int, TableColumnWidth>{
          0: FlexColumnWidth(3061),
          1: FlexColumnWidth(4140),
          2: FlexColumnWidth(3061),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: <TableRow>[
          TableRow(children: <Widget>[
            Text(h.schoolLabel, style: headerStyle),
            Text(<String>[title, h.academicYear].where((t) => t.trim().isNotEmpty).join('\n'),
                style: headerStyle, textAlign: TextAlign.center),
            Text(h.gradeLine, style: headerStyle, textAlign: TextAlign.right),
          ]),
          TableRow(children: <Widget>[
            Text(h.dateLabel, style: headerStyle),
            const SizedBox.shrink(),
            Text(<String>[h.roleLine, h.timeLine].where((t) => t.trim().isNotEmpty).join('\n'),
                style: headerStyle, textAlign: TextAlign.right),
          ]),
        ],
      ),
      const SizedBox(height: 6),
    ];
    for (final block in ExamLayout.blocks(paper, withAnswers: withAnswers)) {
      switch (block.kind) {
        case LayoutBlockKind.heading:
          children.add(Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 5),
            child: marked(block.text, headerStyle, underline: true),
          ));
        case LayoutBlockKind.titleRow:
          children.add(Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 3),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                marked(block.text, style(bold: true), underline: block.underline),
                if (block.right.isNotEmpty)
                  Align(alignment: Alignment.centerRight, child: Text(block.right, style: style(bold: true))),
              ],
            ),
          ));
        case LayoutBlockKind.passage:
          children.add(Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: marked(block.text, style(), align: TextAlign.justify),
          ));
        case LayoutBlockKind.instruction:
          children.add(Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: marked(block.text, style(bold: true)),
          ));
        case LayoutBlockKind.wordBox:
          children.add(Padding(
            padding: const EdgeInsets.only(bottom: 3),
            child: Text(block.text, style: style(bold: true), textAlign: TextAlign.center),
          ));
        case LayoutBlockKind.item:
          children.add(Padding(
            padding: EdgeInsets.only(bottom: 1.5 + itemGap),
            child: marked(block.text, style()),
          ));
        case LayoutBlockKind.plainBold:
          children.add(Padding(
            padding: EdgeInsets.only(top: 1, bottom: 3 + itemGap),
            child: marked(block.text, style(bold: true)),
          ));
        case LayoutBlockKind.answer:
          children.add(Padding(
            padding: const EdgeInsets.only(left: 18, bottom: 2),
            child: marked('Answer: ${block.text}', style(italic: true, color: const Color(0xFF1F4E79))),
          ));
        case LayoutBlockKind.separator:
          children.add(Padding(
            padding: EdgeInsets.only(top: 3 + questionGap, bottom: 4 + questionGap),
            child: const Divider(height: 1, thickness: 1, color: Colors.black),
          ));
        case LayoutBlockKind.closing:
          children.add(Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(block.text, style: style(bold: true, fontSize: size + 1.5), textAlign: TextAlign.center),
          ));
      }
    }
    final names = h.teacherNames.isEmpty ? const <String>[''] : h.teacherNames;
    if (h.teacherTitle.trim().isNotEmpty || names.any((n) => n.trim().isNotEmpty)) {
      final arabic = TextStyle(fontFamily: 'Cairo', fontSize: size + 0.5, fontWeight: FontWeight.w700, color: Colors.black);
      children.add(Directionality(
        textDirection: TextDirection.rtl,
        child: Table(children: <TableRow>[
          TableRow(children: <Widget>[
            for (final _ in names) Text(h.teacherTitle, style: arabic, textAlign: TextAlign.center),
          ]),
          TableRow(children: <Widget>[
            for (final n in names) Text(n, style: arabic, textAlign: TextAlign.center),
          ]),
        ]),
      ));
    }
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DefaultTextStyle(
        style: style(),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
  }
}
