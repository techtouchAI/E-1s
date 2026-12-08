/// Toolbox for the elements a teacher inserts into a plan sheet: pictures
/// picked from the device and the predefined shape palette (lines, rectangles,
/// arrows, flowchart symbols and teaching aids).
///
/// Every change is reported through [onChanged] with the complete list, which
/// the caller stores in the sheet settings, so the A4 preview, the PDF export
/// and the Word export all print the same elements.
library;

import 'dart:io';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/theme/dimens.dart';
import '../../data/sheet_insert_image_cache.dart';
import '../../domain/models/plan_sheet.dart';
import '../../domain/models/sheet_insert.dart';

/// The three starting sizes in PDF points: (width, height).
const List<(double, double)> sheetInsertSizes = <(double, double)>[
  (100, 44),
  (160, 64),
  (240, 96),
];

class SheetInsertControls extends StatelessWidget {
  const SheetInsertControls({
    super.key,
    required this.inserts,
    required this.onChanged,
    this.title = 'العناصر على الورقة',
    this.hint,
  });

  /// Current inserts of the sheet settings.
  final List<SheetInsert> inserts;

  /// Reports the whole list after any add/remove/resize.
  final ValueChanged<List<SheetInsert>> onChanged;

  final String title;

  /// Optional caption under the list (how to drag/resize on the sheet).
  final String? hint;

  /// Opens the system picture picker, copies the file into the app documents
  /// directory (the settings store paths, never bytes) and appends a picture
  /// insert.
  Future<void> _pickImage(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final picked = await openFile(
      acceptedTypeGroups: const <XTypeGroup>[
        XTypeGroup(
          label: 'صور',
          extensions: <String>['png', 'jpg', 'jpeg', 'webp'],
          mimeTypes: <String>['image/png', 'image/jpeg', 'image/webp'],
        ),
      ],
    );
    if (picked == null) return;
    try {
      final bytes = await picked.readAsBytes();
      final directory = await getApplicationDocumentsDirectory();
      // Pictures are copied into the app's own folder so the saved path keeps
      // working after the picker's temporary file is cleaned up.
      final id = 'img_${DateTime.now().microsecondsSinceEpoch}';
      final lowerName = picked.name.toLowerCase();
      final extension = lowerName.endsWith('.png')
          ? '.png'
          : lowerName.endsWith('.webp')
              ? '.webp'
              : lowerName.endsWith('.jpeg')
                  ? '.jpeg'
                  : '.jpg';
      final destination = '${directory.path}/plan_insert_$id$extension';
      await File(destination).writeAsBytes(bytes, flush: true);
      final insert = SheetInsert(
        id: id,
        kind: SheetInsertKind.image,
        imagePath: destination,
        widthPt: sheetInsertSizes[1].$1,
        heightPt: sheetInsertSizes[1].$2,
      );
      onChanged(<SheetInsert>[...inserts, insert]);
      // Decode immediately so the sheet swaps its placeholder for the picture
      // as soon as it repaints.
      await SheetInsertImageCache.warm(<SheetInsert>[insert]);
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('تعذّر إدراج الصورة: $error')));
    }
  }

  void _addShape(SheetShape shape) {
    final size = shape == SheetShape.line ? (160.0, 40.0) : sheetInsertSizes[1];
    onChanged(<SheetInsert>[
      ...inserts,
      SheetInsert(
        id: 'shape_${DateTime.now().microsecondsSinceEpoch}',
        kind: SheetInsertKind.shape,
        shape: shape,
        // A new element lands in the middle of the first page, so it is
        // visible on the sheet straight away and can be dragged from there.
        x: _centered(PlanSheetGeometry.pageWidth, size.$1),
        y: PlanSheetGeometry.pageHeight * 0.45,
        widthPt: size.$1,
        heightPt: size.$2,
      ),
    ]);
  }

  /// Left edge that centres an element [width] points wide on a page.
  static double _centered(double pageWidth, double width) =>
      ((pageWidth - width) / 2).roundToDouble();

  void _resize(SheetInsert insert, double width) {
    onChanged(<SheetInsert>[
      for (final item in inserts) item.id == insert.id ? item.resizedTo(width) : item,
    ]);
  }

  void _remove(SheetInsert insert) {
    SheetInsertImageCache.invalidate(insert.id);
    onChanged(<SheetInsert>[for (final item in inserts) if (item.id != insert.id) item]);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.add_photo_alternate_outlined,
                size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(title, style: theme.textTheme.titleSmall)),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: <Widget>[
            FilledButton.tonalIcon(
              key: const ValueKey<String>('sheet-insert-add-image'),
              onPressed: () => _pickImage(context),
              icon: const Icon(Icons.image_outlined, size: 18),
              label: const Text('إدراج صورة'),
            ),
            // PopupMenuButton has no `label` parameter: keep the caption next
            // to the icon so the action stays discoverable.
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                PopupMenuButton<SheetShape>(
                  key: const ValueKey<String>('sheet-insert-add-shape'),
                  tooltip: 'إدراج شكل',
                  onSelected: _addShape,
                  icon: const Icon(Icons.category_outlined),
                  itemBuilder: (BuildContext context) => <PopupMenuEntry<SheetShape>>[
                    for (final shape in SheetShape.values)
                      PopupMenuItem<SheetShape>(value: shape, child: Text(shape.label)),
                  ],
                ),
                const Text('إدراج شكل'),
              ],
            ),
          ],
        ),
        for (final insert in inserts) ...<Widget>[
          const SizedBox(height: AppSpacing.xs),
          _InsertRow(
            key: ValueKey<String>('sheet-insert-item-${insert.id}'),
            insert: insert,
            onResize: (double width) => _resize(insert, width),
            onRemove: () => _remove(insert),
          ),
        ],
        if (hint != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          Text(
            hint!,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class _InsertRow extends StatelessWidget {
  const _InsertRow({
    super.key,
    required this.insert,
    required this.onResize,
    required this.onRemove,
  });

  final SheetInsert insert;

  /// Reports a new width in PDF points; the row keeps the aspect ratio.
  final ValueChanged<double> onResize;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = insert.widthPt.clamp(SheetInsert.minWidthPt, SheetInsert.maxWidthPt).toDouble();
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const SizedBox(width: AppSpacing.sm),
              Icon(
                insert.kind == SheetInsertKind.image ? Icons.image_outlined : Icons.shape_line_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(insert.label, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
              ),
              Text(
                '${insert.widthPt.round()}×${insert.heightPt.round()} pt',
                key: ValueKey<String>('sheet-insert-size-${insert.id}'),
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(width: AppSpacing.xs),
              IconButton(
                key: ValueKey<String>('sheet-insert-remove-${insert.id}'),
                tooltip: 'حذف',
                onPressed: onRemove,
                icon: const Icon(Icons.delete_outline, size: 18),
              ),
            ],
          ),
          Slider(
            key: ValueKey<String>('sheet-insert-scale-${insert.id}'),
            value: width,
            min: SheetInsert.minWidthPt,
            max: SheetInsert.maxWidthPt,
            onChanged: onResize,
          ),
        ],
      ),
    );
  }
}
