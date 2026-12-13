import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import '../../data/docx/print_document_docx.dart';
import '../../data/local/file_exporter.dart';
import '../../data/pdf/print_document_pdf.dart';
import '../../domain/models/print_document.dart';
import 'snack.dart';

enum PrintDocumentAction {
  print('طباعة / معاينة', Icons.print_outlined),
  pdf('تصدير PDF', Icons.picture_as_pdf_outlined),
  docx('تصدير Word', Icons.description_outlined);

  const PrintDocumentAction(this.label, this.icon);

  final String label;
  final IconData icon;
}

Future<void> runPrintDocumentAction(
  BuildContext context, {
  required PrintDocument document,
  required PrintOptions options,
  required String baseName,
  required PrintDocumentAction action,
  String subject = '1st Int',
}) async {
  if (document.isEmpty) {
    showSnack(context, 'لا يوجد محتوى للطباعة بهذه الاختيارات');
    return;
  }
  switch (action) {
    case PrintDocumentAction.docx:
      await runWithProgress(context, () async {
        final bytes = await PrintDocumentDocx.build(document, options);
        final outcome = await FileExporter.save(
          bytes,
          baseName: baseName,
          format: ExportFormat.docx,
          subject: subject,
        );
        return outcome.message;
      });
    case PrintDocumentAction.pdf:
      await runWithProgress(context, () async {
        final bytes = await PrintDocumentPdf.build(document, options);
        final outcome = await FileExporter.save(
          bytes,
          baseName: baseName,
          format: ExportFormat.pdf,
          subject: subject,
        );
        return outcome.message;
      });
    case PrintDocumentAction.print:
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => PrintDocumentPreviewScreen(document: document, options: options, baseName: baseName),
      ));
  }
}

/// Popup with print / PDF / Word for a document built on demand.
class PrintDocumentMenu extends StatelessWidget {
  const PrintDocumentMenu({
    super.key,
    required this.documentBuilder,
    required this.baseName,
    this.options = const PrintOptions(),
    this.tooltip = 'طباعة وتصدير',
    this.icon = Icons.ios_share,
    this.subject = '1st Int',
  });

  final PrintDocument Function() documentBuilder;
  final String baseName;
  final PrintOptions options;
  final String tooltip;
  final IconData icon;
  final String subject;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<PrintDocumentAction>(
      tooltip: tooltip,
      icon: Icon(icon),
      onSelected: (action) => runPrintDocumentAction(
        context,
        document: documentBuilder(),
        options: options,
        baseName: baseName,
        action: action,
        subject: subject,
      ),
      itemBuilder: (_) => <PopupMenuEntry<PrintDocumentAction>>[
        for (final a in PrintDocumentAction.values)
          PopupMenuItem<PrintDocumentAction>(
            value: a,
            child: ListTile(leading: Icon(a.icon), title: Text(a.label), contentPadding: EdgeInsets.zero),
          ),
      ],
    );
  }
}

class PrintDocumentPreviewScreen extends StatelessWidget {
  const PrintDocumentPreviewScreen({
    super.key,
    required this.document,
    required this.options,
    required this.baseName,
  });

  final PrintDocument document;
  final PrintOptions options;
  final String baseName;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('معاينة الطباعة')),
      body: Directionality(
        textDirection: TextDirection.ltr,
        child: PdfPreview(
          build: (_) => PrintDocumentPdf.build(document, options),
          canChangeOrientation: false,
          canChangePageFormat: false,
          canDebug: false,
          pdfFileName: '$baseName.pdf',
        ),
      ),
    );
  }
}
