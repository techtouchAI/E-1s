/// Quick actions of the plan sheets, opened from the bottom «+» radial menu:
/// the page-frame style, the teacher-name watermark and the insert toolbox,
/// all live on the sheet behind the sheet.
library;

import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../domain/models/plan.dart';
import '../../domain/models/sheet_insert.dart';
import '../state/app_state.dart';
import 'sheet_insert_controls.dart';

/// Opens [SheetQuickActionsSheet] in a bottom sheet.
///
/// [onPersist] runs once the sheet closes — however it closes — so slider
/// ticks and the live frame preview are saved in one write.
Future<void> showSheetQuickActions(
  BuildContext context, {
  required String title,
  required PlanSheetSettings settings,
  required ValueChanged<PlanSheetSettings> onChanged,
  VoidCallback? onPersist,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    // A light barrier keeps the live page changes visible while adjusting.
    barrierColor: Colors.black12,
    constraints: const BoxConstraints(maxWidth: 640),
    builder: (BuildContext sheetContext) => SheetQuickActionsSheet(
      title: title,
      settings: settings,
      onChanged: onChanged,
    ),
  ).whenComplete(() => onPersist?.call());
}

/// Frame chips, the watermark switch and the insert toolbox, applied live.
class SheetQuickActionsSheet extends StatefulWidget {
  const SheetQuickActionsSheet({
    super.key,
    required this.title,
    required this.settings,
    required this.onChanged,
  });

  final String title;
  final PlanSheetSettings settings;
  final ValueChanged<PlanSheetSettings> onChanged;

  @override
  State<SheetQuickActionsSheet> createState() => _SheetQuickActionsSheetState();
}

class _SheetQuickActionsSheetState extends State<SheetQuickActionsSheet> {
  late PlanSheetSettings _settings = widget.settings;

  void _apply(PlanSheetSettings next) {
    setState(() => _settings = next);
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.78),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(Icons.add_to_photos_outlined, size: 20, color: theme.colorScheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(child: Text(widget.title, style: theme.textTheme.titleMedium)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('إطار الصفحة', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                key: const ValueKey<String>('quick-frame-style'),
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final style in SheetFrameStyle.values)
                    ChoiceChip(
                      label: Text(style.label),
                      selected: _settings.frameStyle == style,
                      onSelected: (bool selected) {
                        if (!selected) return;
                        _apply(_settings.copyWith(frameStyle: style));
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text('هوامش الصفحة', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                key: const ValueKey<String>('quick-margin-preset'),
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final preset in SheetMarginPreset.values)
                    ChoiceChip(
                      label: Text(preset.label),
                      selected: _settings.marginPreset == preset,
                      onSelected: (bool selected) {
                        if (!selected) return;
                        _apply(_settings.copyWith(marginPreset: preset));
                      },
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
              const SizedBox(height: AppSpacing.sm),
              Row(
                key: const ValueKey<String>('quick-watermark'),
                children: <Widget>[
                  const Icon(Icons.branding_watermark_outlined, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text('علامة مائية (اسم المدرس)', style: theme.textTheme.bodyMedium),
                  ),
                  Switch(
                    value: _settings.watermark,
                    onChanged: (bool value) => _apply(_settings.copyWith(watermark: value)),
                  ),
                ],
              ),
              Row(
                key: const ValueKey<String>('quick-teacher-line'),
                children: <Widget>[
                  const Icon(Icons.badge_outlined, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text('سطر المدرسة والمدرس', style: theme.textTheme.bodyMedium),
                  ),
                  Switch(
                    value: _settings.showTeacherLine,
                    onChanged: (bool value) => _apply(_settings.copyWith(showTeacherLine: value)),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              SheetInsertControls(
                inserts: _settings.inserts,
                hint: 'اسحب أي عنصر على الورقة لتحريكه، واسحب المقبض في زاويته '
                    'لتغيير حجمه بحرّية.',
                onChanged: (List<SheetInsert> next) => _apply(_settings.copyWith(inserts: next)),
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  key: const ValueKey<String>('quick-actions-done'),
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('تم'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The sheet-settings panel of the plans: typography, margins, frames, the
/// columns of the annual table and the inserted elements.
///
/// Every value applies live to the A4 pages and to the PDF and Word exports.
class PlanSheetSettingsPanel extends StatelessWidget {
  const PlanSheetSettingsPanel({super.key, required this.annual});

  /// Whether the panel edits the annual sheet (column list) or the daily one.
  final bool annual;

  static Future<void> show(BuildContext context, {required bool annual}) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 640),
      builder: (BuildContext context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: PlanSheetSettingsPanel(annual: annual),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final settings = app.planState.sheet;
    final theme = Theme.of(context);
    void update(PlanSheetSettings next) => app.setPlanSheet(next);
    Widget flag(String label, bool value, PlanSheetSettings Function(bool) next) => SwitchListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: value,
          onChanged: (bool changed) => update(next(changed)),
        );
    return ListView(
      key: const ValueKey<String>('plan-sheet-settings'),
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xl),
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(Icons.tune, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text('إعدادات الورقة', style: theme.textTheme.titleMedium)),
            TextButton.icon(
              onPressed: () => update(const PlanSheetSettings()),
              icon: const Icon(Icons.restart_alt, size: 18),
              label: const Text('الافتراضي'),
            ),
          ],
        ),
        Text(
          annual
              ? 'تُطبَّق على الورقة السنوية وملفَّي PDF وWord.'
              : 'تُطبَّق على الخطط اليومية وملفَّي PDF وWord.',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.md),
        _SettingSlider(
          sliderKey: const ValueKey<String>('plan-body-size'),
          icon: Icons.format_size,
          label: 'حجم خط النص',
          value: settings.fontSizePt,
          min: PlanSheetSettings.minFontSize,
          max: PlanSheetSettings.maxFontSize,
          divisions: ((PlanSheetSettings.maxFontSize - PlanSheetSettings.minFontSize) * 2).round(),
          onChanged: (double value) => update(settings.copyWith(fontSizePt: value)),
        ),
        _SettingSlider(
          sliderKey: const ValueKey<String>('plan-heading-size'),
          icon: Icons.title,
          label: 'حجم العنوان',
          value: settings.headingFontSizePt,
          min: PlanSheetSettings.minFontSize,
          max: PlanSheetSettings.maxFontSize,
          divisions: ((PlanSheetSettings.maxFontSize - PlanSheetSettings.minFontSize) * 2).round(),
          onChanged: (double value) => update(settings.copyWith(headingFontSizePt: value)),
        ),
        _SettingSlider(
          sliderKey: const ValueKey<String>('plan-line-spacing'),
          icon: Icons.format_line_spacing,
          label: 'تباعد الأسطر',
          value: settings.lineSpacingPt,
          min: PlanSheetSettings.minLineSpacing,
          max: PlanSheetSettings.maxLineSpacing,
          divisions: (PlanSheetSettings.maxLineSpacing - PlanSheetSettings.minLineSpacing).round(),
          onChanged: (double value) => update(settings.copyWith(lineSpacingPt: value)),
        ),
        _SettingSlider(
          sliderKey: const ValueKey<String>('plan-row-spacing'),
          icon: Icons.table_rows_outlined,
          label: 'حشوة الصفوف',
          value: settings.rowSpacingPt,
          min: PlanSheetSettings.minRowSpacing,
          max: PlanSheetSettings.maxRowSpacing,
          divisions: (PlanSheetSettings.maxRowSpacing - PlanSheetSettings.minRowSpacing).round(),
          onChanged: (double value) => update(settings.copyWith(rowSpacingPt: value)),
        ),
        const Divider(),
        if (annual) ...<Widget>[
          Row(
            children: <Widget>[
              Expanded(child: Text('أعمدة الجدول', style: theme.textTheme.titleSmall)),
              TextButton(
                onPressed: () =>
                    update(settings.copyWith(annualColumns: AnnualColumn.defaultIds)),
                child: const Text('أعمدة الدليل'),
              ),
              TextButton(
                onPressed: () => update(settings.copyWith(annualColumns: AnnualColumn.allIds)),
                child: const Text('إظهار الكل'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            key: const ValueKey<String>('plan-columns'),
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final column in AnnualColumn.values)
                FilterChip(
                  label: Text(column.arabicLabel),
                  selected: settings.showsColumn(column),
                  onSelected: (bool selected) {
                    final next = <String>{...settings.annualColumns};
                    if (selected) {
                      next.add(column.id);
                    } else {
                      next.remove(column.id);
                    }
                    update(settings.copyWith(annualColumns: next));
                  },
                ),
            ],
          ),
          const Divider(),
        ] else ...<Widget>[
          Text('أقسام الورقة اليومية', style: theme.textTheme.titleSmall),
          flag('المفردات', settings.showVocabulary, (v) => settings.copyWith(showVocabulary: v)),
          flag('التراكيب اللغوية', settings.showStructures, (v) => settings.copyWith(showStructures: v)),
          flag('الوسائل التعليمية', settings.showAids, (v) => settings.copyWith(showAids: v)),
          flag('التقويم', settings.showAssessment, (v) => settings.copyWith(showAssessment: v)),
          flag('الواجب', settings.showHomework, (v) => settings.copyWith(showHomework: v)),
          flag('الملاحظات', settings.showNotes, (v) => settings.copyWith(showNotes: v)),
          flag('سطور التوقيع', settings.showSignatures, (v) => settings.copyWith(showSignatures: v)),
          const Divider(),
        ],
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                'الإطار والعلامة المائية والعناصر المُدرجة في قائمة «+» على الورقة.',
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingSlider extends StatelessWidget {
  const _SettingSlider({
    required this.sliderKey,
    required this.icon,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final Key sliderKey;
  final IconData icon;
  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final clamped = value.clamp(min, max).toDouble();
    final rounded = clamped == clamped.roundToDouble()
        ? clamped.toInt().toString()
        : clamped.toStringAsFixed(1);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(label, style: theme.textTheme.labelLarge)),
              Text('$rounded نقطة', style: theme.textTheme.labelLarge),
            ],
          ),
          Slider(
            key: sliderKey,
            value: clamped,
            min: min,
            max: max,
            divisions: divisions,
            label: '$rounded نقطة',
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
