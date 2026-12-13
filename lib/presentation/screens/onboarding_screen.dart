import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../state/app_state.dart';
import '../widgets/app_emblem.dart';

/// First-launch flow: select the supported grade, then enter the term and
/// teacher/school details used by the selected curriculum.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final TextEditingController _teacher = TextEditingController();
  final TextEditingController _school = TextEditingController();
  int _term = 1;
  int _grade = 1;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    final app = AppScope.read(context);
    _grade = app.activeGrade;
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

  void _showComingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('الصف الثالث المتوسط — قريبا')),
    );
  }

  void _continueToDetails() {
    final app = AppScope.read(context);
    if (!app.setActiveGrade(_grade)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محتوى هذا الصف غير متاح حاليا')),
      );
      return;
    }
    setState(() => _showDetails = true);
  }

  void _start() {
    final app = AppScope.read(context);
    if (!app.setActiveGrade(_grade)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('محتوى هذا الصف غير متاح حاليا')),
      );
      return;
    }
    app
      ..setActiveTerm(_term)
      ..setTeacherProfile(teacherName: _teacher.text.trim(), schoolName: _school.text.trim())
      ..completeOnboarding();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gradeTitle = _grade == 2 ? '2nd Int' : '1st Int';
    final gradeArabic = _grade == 2 ? 'الصف الثاني المتوسط' : 'الصف الأول المتوسط';
    final features = _grade == 2
        ? const <(IconData, String)>[
            (Icons.menu_book, 'دروس كتاب الطالب وكتاب النشاط للصف الثاني المتوسط'),
            (Icons.auto_awesome, 'محتوى وتمارين مرتبطان بوحدات المنهج'),
            (Icons.summarize_outlined, 'خطط دراسية وملخصات وأدوات للمدرس والطالب'),
            (Icons.translate, 'معجم وبحث واختبارات قصيرة من مادة الصف'),
          ]
        : const <(IconData, String)>[
            (Icons.menu_book, 'دروس الكتاب الثمانية مع حلول دليل المدرس'),
            (Icons.auto_awesome, 'مولّد أسئلة بنمط الامتحان الرسمي (70 درجة) إلى Word و PDF'),
            (Icons.summarize_outlined, 'ملخصات للطالب وخطط يومية وسنوية جاهزة للطباعة'),
            (Icons.translate, 'معجم المفردات بالعربي، بحث شامل، واختبارات قصيرة'),
          ];

    return Scaffold(
      appBar: _showDetails
          ? AppBar(
              leading: IconButton(
                tooltip: 'اختيار الصف',
                onPressed: () => setState(() => _showDetails = false),
                icon: const Icon(Icons.arrow_back),
              ),
              title: const Text('بيانات الصف'),
            )
          : null,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              children: <Widget>[
                const Center(child: AppEmblem(size: 84)),
                const SizedBox(height: AppSpacing.md),
                Text(
                  _showDetails ? gradeTitle : 'أهلا بك',
                  style: theme.textTheme.displaySmall,
                  textAlign: TextAlign.center,
                ),
                Text(
                  _showDetails ? 'اللغة الإنكليزية — $gradeArabic' : 'اللغة الإنكليزية للمرحلة المتوسطة',
                  style: theme.textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                if (!_showDetails) ...<Widget>[
                  Text('الخطوة الأولى: اختر الصف الدراسي', style: theme.textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  _GradeChoice(
                    title: 'الأول المتوسط',
                    subtitle: 'المحتوى الحالي في التطبيق',
                    icon: Icons.looks_one_outlined,
                    selected: _grade == 1,
                    onTap: () => setState(() => _grade = 1),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _GradeChoice(
                    title: 'الثاني المتوسط',
                    subtitle: 'كتاب الطالب وكتاب النشاط',
                    icon: Icons.looks_two_outlined,
                    selected: _grade == 2,
                    onTap: () => setState(() => _grade = 2),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.lock_clock_outlined),
                      title: const Text('الثالث المتوسط'),
                      subtitle: const Text('قريبا'),
                      trailing: const Text('قريبا'),
                      onTap: _showComingSoon,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  FilledButton(
                    onPressed: _continueToDetails,
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Text('متابعة'),
                    ),
                  ),
                ] else ...<Widget>[
                  for (final (icon, text) in features)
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
                      ButtonSegment<int>(
                        value: 1,
                        label: Text('الفصل الأول'),
                        icon: Icon(Icons.looks_one_outlined),
                      ),
                      ButtonSegment<int>(
                        value: 2,
                        label: Text('الفصل الثاني'),
                        icon: Icon(Icons.looks_two_outlined),
                      ),
                    ],
                    selected: <int>{_term},
                    onSelectionChanged: (selection) => setState(() => _term = selection.first),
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
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GradeChoice extends StatelessWidget {
  const _GradeChoice({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: selected ? theme.colorScheme.primaryContainer : null,
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
        selected: selected,
        onTap: onTap,
      ),
    );
  }
}
