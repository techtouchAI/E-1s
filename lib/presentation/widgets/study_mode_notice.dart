import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../domain/services/study_content_scope.dart';
import '../state/app_state.dart';

/// A card shown on the study screens when the selected mode narrows or
/// replaces the structured content.
///
/// * «الملزمة» (2nd grade) is always announced: the structured tools have no
///   content in that mode and the supplied booklet is the study source.
/// * «المحتوى المخصص» is announced only where [showFocused] is true.
class StudyModeNotice extends StatelessWidget {
  const StudyModeNotice({super.key, this.showFocused = false, this.onOpenReference});

  /// Also show the notice in «المحتوى المخصص».
  final bool showFocused;

  /// Opens the 2nd-grade reference reader for the current mode; the button is
  /// omitted when null.
  final VoidCallback? onOpenReference;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final mode = app.studyMode;
    if (mode == StudyMode.full) return const SizedBox.shrink();
    if (mode == StudyMode.focused && !showFocused) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isGrade2 = app.activeGrade == 2;
    final String message;
    switch (mode) {
      case StudyMode.handout:
        message = 'أدوات المنهج المهيكل (الوحدات والبحث والاختبار والمولّد والملخصات والخطط) فارغة في هذا الوضع؛ '
            'الملزمة المرفقة هي مصدر الدراسة. اقرأ صفحاتها كاملة من الزر أدناه أو غيّر النطاق من الإعدادات.';
      case StudyMode.focused:
        message = isGrade2
            ? 'يعرض النطاق وحدات 1 و2 و3 و5 و6 و7 من الكتابين دون وحدتي المراجعة 4 و8، '
                'مع مراجع الإنشاءات وStory time وقطع الكتاب المرفقة.'
            : 'يعرض النطاق وحدات 1 و2 و3 و5 و6 و7 والقطع والقصص وموضوعات الكتابة المحددة في نطاق الامتحان؛ '
                'تبقى بقية مواد المنهج محفوظة عند الرجوع إلى «كل المنهج».';
      case StudyMode.full:
        return const SizedBox.shrink();
    }
    final openLabel = mode == StudyMode.handout
        ? 'فتح الملزمة'
        : isGrade2
            ? 'فتح المراجع المرفقة'
            : '';
    final VoidCallback? action = openLabel.isEmpty ? null : onOpenReference;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: scheme.secondary.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(
                mode == StudyMode.handout ? Icons.library_books_outlined : Icons.fact_check_outlined,
                size: 20,
                color: scheme.secondary,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(child: Text(mode == StudyMode.handout ? 'وضع «الملزمة»' : 'نطاق «المحتوى المخصص»',
                  style: theme.textTheme.titleSmall)),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(message, style: theme.textTheme.bodySmall),
          if (action != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: OutlinedButton.icon(
                onPressed: action,
                icon: const Icon(Icons.chrome_reader_mode_outlined, size: 18),
                label: Text(openLabel),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
