import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../state/app_state.dart';
import '../widgets/app_emblem.dart';

/// Single-page first launch: choose the current term, optionally enter the
/// teacher and school names (printed on papers and plans), then start.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _teacher = TextEditingController();
  final TextEditingController _school = TextEditingController();
  int _term = 1;

  static const List<(IconData, String)> _features = <(IconData, String)>[
    (Icons.menu_book, 'دروس الكتاب الثمانية مع حلول دليل المدرس'),
    (Icons.auto_awesome, 'مولّد أسئلة بنمط الامتحان الوزاري (70 درجة) إلى Word و PDF'),
    (Icons.summarize_outlined, 'ملخصات للطالب وخطط يومية وسنوية جاهزة للطباعة'),
    (Icons.translate, 'معجم المفردات بالعربي، بحث شامل، واختبارات قصيرة'),
  ];

  @override
  void initState() {
    super.initState();
    final app = AppScope.read(context);
    _term = app.activeTerm;
    _teacher.text = app.progress.teacherName;
    _school.text = app.progress.schoolName;
  }

  @override
  void dispose() {
    _teacher.dispose();
    _school.dispose();
    super.dispose();
  }

  void _start() {
    final app = AppScope.read(context);
    app
      ..setActiveTerm(_term)
      ..setTeacherProfile(teacherName: _teacher.text.trim(), schoolName: _school.text.trim())
      ..completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: <Widget>[
                const Center(child: AppEmblem(size: 84)),
                const SizedBox(height: AppSpacing.md),
                Text('1st Int', style: theme.textTheme.displaySmall, textAlign: TextAlign.center),
                Text('اللغة الإنكليزية — الصف الأول المتوسط',
                    style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.lg),
                for (final (icon, text) in _features)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon, color: theme.colorScheme.primary),
                    title: Text(text),
                  ),
                const SizedBox(height: AppSpacing.lg),
                Text('الفصل الدراسي الحالي', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                SegmentedButton<int>(
                  segments: const <ButtonSegment<int>>[
                    ButtonSegment<int>(value: 1, label: Text('الفصل الأول'), icon: Icon(Icons.looks_one_outlined)),
                    ButtonSegment<int>(value: 2, label: Text('الفصل الثاني'), icon: Icon(Icons.looks_two_outlined)),
                  ],
                  selected: <int>{_term},
                  onSelectionChanged: (s) => setState(() => _term = s.first),
                ),
                const SizedBox(height: 4),
                Text(
                  _term == 1 ? 'الوحدات 1 – 4' : 'الوحدات 5 – 8',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('بيانات المدرس (اختياري)', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _teacher,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'اسم المدرس',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: _school,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _start(),
                  decoration: const InputDecoration(
                    labelText: 'اسم المدرسة',
                    prefixIcon: Icon(Icons.school_outlined),
                    helperText: 'يُطبع في ترويسة أوراق الأسئلة والخطط ويمكن تغييره من الإعدادات',
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                FilledButton(
                  onPressed: _start,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Text('البدء'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
