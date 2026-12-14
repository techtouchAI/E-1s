import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../../core/utils/arabic_text.dart';
import '../../core/widgets/section_header.dart';
import '../screens/grade2_reference_screen.dart';

/// Shows the Grade 2 reference-study options (custom docs or booklet units)
/// as tappable cards so the content is visible in the app, not hidden behind a
/// single "open" button.
class Grade2ReferenceContent extends StatefulWidget {
  const Grade2ReferenceContent({super.key, required this.mode, this.showHeader = true});

  /// 1 = custom refs (non-booklet documents), 2 = booklet.
  final int mode;

  /// Whether to render the section header above the cards.
  final bool showHeader;

  @override
  State<Grade2ReferenceContent> createState() => _Grade2ReferenceContentState();
}

class _Grade2ReferenceContentState extends State<Grade2ReferenceContent> {
  late final Future<List<Grade2ReferenceDocInfo>> _docs = loadGrade2ReferenceDocs();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBooklet = widget.mode == 2;
    return FutureBuilder<List<Grade2ReferenceDocInfo>>(
      future: _docs,
      builder: (BuildContext context, AsyncSnapshot<List<Grade2ReferenceDocInfo>> snapshot) {
        final docs = snapshot.data ?? const <Grade2ReferenceDocInfo>[];
        final visibleDocs = docs
            .where((Grade2ReferenceDocInfo d) => isBooklet ? d.isHandout : !d.isHandout)
            .toList(growable: false);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.showHeader)
              SectionHeader(
                title: isBooklet ? 'ملزمة الثاني المتوسط' : 'المحتوى المخصص للثاني المتوسط',
                subtitle: isBooklet
                    ? 'الملزمة كاملة، مرتبة بحسب الوحدات والصفحات.'
                    : 'الإنشاءات وStory time وقطع الكتاب فقط، بالنص المستخرج كاملاً.',
                accent: scheme.secondary,
              ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (snapshot.hasError)
              _RefCard(
                icon: Icons.error_outline,
                title: 'تعذر تحميل المحتوى',
                subtitle: 'اضغط لفتح صفحة المحتوى والمحاولة من جديد.',
                onTap: () => Grade2ReferenceScreen.open(
                  context,
                  document: isBooklet ? 'handout' : null,
                  bookletOnly: isBooklet,
                ),
              )
            else if (isBooklet) ...<Widget>[
              _RefCard(
                icon: Icons.menu_book_outlined,
                title: 'فتح الملزمة كاملة',
                subtitle: _bookletSubtitle(docs),
                onTap: () => Grade2ReferenceScreen.open(
                  context,
                  document: 'handout',
                  bookletOnly: true,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text('حسب الوحدة', style: theme.textTheme.titleSmall),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (var unit = 1; unit <= 8; unit++)
                    ActionChip(
                      key: ValueKey<String>('grade2-booklet-unit-$unit'),
                      avatar: const Icon(Icons.bookmark_border, size: 17),
                      label: Text('الوحدة ${toArabicDigits(unit)}'),
                      onPressed: () => Grade2ReferenceScreen.open(
                        context,
                        document: 'handout',
                        bookletOnly: true,
                        initialUnit: unit,
                      ),
                    ),
                ],
              ),
            ] else ...<Widget>[
              for (final Grade2ReferenceDocInfo doc in visibleDocs) ...<Widget>[
                _RefCard(
                  icon: _iconForReferenceDoc(doc.id),
                  title: doc.title,
                  subtitle: 'النص المستخرج كاملاً • ${toArabicDigits(doc.pageCount)} صفحة',
                  onTap: () => Grade2ReferenceScreen.open(
                    context,
                    document: doc.id,
                    bookletOnly: false,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
              if (visibleDocs.isEmpty)
                _RefCard(
                  icon: Icons.chrome_reader_mode_outlined,
                  title: 'فتح المحتوى الدراسي',
                  subtitle: 'عرض المراجع المتاحة.',
                  onTap: () => Grade2ReferenceScreen.open(context, bookletOnly: false),
                ),
            ],
          ],
        );
      },
    );
  }

  static String _bookletSubtitle(List<Grade2ReferenceDocInfo> docs) {
    for (final Grade2ReferenceDocInfo doc in docs) {
      if (doc.isHandout && doc.pageCount > 0) {
        return 'عرض كل الصفحات بترتيبها الأصلي (${toArabicDigits(doc.pageCount)} صفحة).';
      }
    }
    return 'عرض كل الصفحات بترتيبها الأصلي.';
  }
}

IconData _iconForReferenceDoc(String id) {
  switch (id) {
    case 'reference_1':
      return Icons.edit_note_outlined;
    case 'reference_2':
      return Icons.auto_stories_outlined;
    case 'reference_3':
      return Icons.menu_book_outlined;
    case 'handout':
      return Icons.library_books_outlined;
    default:
      return Icons.description_outlined;
  }
}

class _RefCard extends StatelessWidget {
  const _RefCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      color: scheme.surface,
      borderRadius: BorderRadius.circular(AppRadii.md),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.md),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Row(
            children: <Widget>[
              Icon(icon, color: scheme.secondary),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: theme.textTheme.titleSmall),
                    Text(subtitle, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left),
            ],
          ),
        ),
      ),
    );
  }
}
