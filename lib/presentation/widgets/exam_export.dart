import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../data/docx/exam_docx_builder.dart';
import '../../data/local/file_exporter.dart';
import '../../data/pdf/exam_pdf.dart';
import '../../domain/models/exam.dart';
import 'snack.dart';

enum ExamExportAction {
  docx('ملف Word (ورقة الأسئلة)', Icons.description_outlined),
  docxAnswers('ملف Word مع الأجوبة', Icons.fact_check_outlined),
  pdf('ملف PDF (ورقة الأسئلة)', Icons.picture_as_pdf_outlined),
  pdfAnswers('ملف PDF مع الأجوبة', Icons.picture_as_pdf),
  print('طباعة / معاينة الطباعة', Icons.print_outlined);

  const ExamExportAction(this.label, this.icon);

  final String label;
  final IconData icon;
}

String examBaseName(ExamPaper paper, {bool answers = false}) {
  final units = List<int>.of(paper.units)..sort();
  final unitPart = units.isEmpty ? 'all_units' : 'units_${units.join('-')}';
  final role = paper.header.roleLine.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
  return 'English_1st_Int_${role}_$unitPart${answers ? '_answers' : ''}';
}

Future<void> runExamExport(BuildContext context, ExamPaper paper, ExamExportAction action) async {
  switch (action) {
    case ExamExportAction.docx:
    case ExamExportAction.docxAnswers:
      final answers = action == ExamExportAction.docxAnswers;
      await runWithProgress(context, () async {
        final bytes = ExamDocxBuilder.build(paper, withAnswers: answers);
        final outcome = await FileExporter.save(bytes,
            baseName: examBaseName(paper, answers: answers), format: ExportFormat.docx);
        return outcome.message;
      });
    case ExamExportAction.pdf:
    case ExamExportAction.pdfAnswers:
      final answers = action == ExamExportAction.pdfAnswers;
      await runWithProgress(context, () async {
        final bytes = await ExamPdf.build(paper, withAnswers: answers);
        final outcome = await FileExporter.save(bytes,
            baseName: examBaseName(paper, answers: answers), format: ExportFormat.pdf);
        return outcome.message;
      });
    case ExamExportAction.print:
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => ExamPrintPreviewScreen(paper: paper),
      ));
  }
}

class ExamPrintPreviewScreen extends StatefulWidget {
  const ExamPrintPreviewScreen({super.key, required this.paper});

  final ExamPaper paper;

  @override
  State<ExamPrintPreviewScreen> createState() => _ExamPrintPreviewScreenState();
}

class _ExamPrintPreviewScreenState extends State<ExamPrintPreviewScreen> {
  bool _answers = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('معاينة الطباعة'),
        actions: <Widget>[
          Row(
            children: <Widget>[
              const Text('الأجوبة'),
              Switch(value: _answers, onChanged: (v) => setState(() => _answers = v)),
            ],
          ),
        ],
      ),
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: PdfPreview(
          key: ValueKey<bool>(_answers),
          build: (_) => ExamPdf.build(widget.paper, withAnswers: _answers),
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          pdfFileName: '${examBaseName(widget.paper, answers: _answers)}.pdf',
        ),
      ),
    );
  }
}
