import 'package:flutter/material.dart';

import '../../core/theme/dimens.dart';
import '../state/app_state.dart';
import '../widgets/app_emblem.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _page = 0;

  static const List<(IconData, String, String)> _pages = <(IconData, String, String)>[
    (Icons.menu_book, 'المنهج كاملاً بين يديك',
        'وحدات كتاب English for Iraq للصف الأول المتوسط الثماني: الدروس، الحوارات، القواعد، القصص، وأجوبة كتاب الطالب وكتاب النشاط من دليل المدرس.'),
    (Icons.description, 'أسئلة بنمط الامتحان الوزاري',
        'مولّد ذكي يبني ورقة أسئلة بترتيب الأسئلة الوزارية وتوزيع درجاتها (70 درجة)، قابلة للتعديل والتصدير إلى Word وPDF مع ورقة الأجوبة.'),
    (Icons.translate, 'معجم وتدريب واختبارات',
        'معجم مفردات المنهج مع الترجمة العربية، بحث شامل، اختبارات قصيرة تفاعلية، وخطط يومية وسنوية باللغة العربية جاهزة للطباعة.'),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final last = _page == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                children: <Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const AppEmblem(size: 84),
                  const SizedBox(height: AppSpacing.md),
                  Text('1st Int', style: theme.textTheme.displaySmall),
                  Text('اللغة الإنكليزية — الصف الأول المتوسط', style: theme.textTheme.titleMedium),
                  Expanded(
                    child: PageView.builder(
                      controller: _controller,
                      itemCount: _pages.length,
                      onPageChanged: (i) => setState(() => _page = i),
                      itemBuilder: (context, i) {
                        final (icon, title, body) = _pages[i];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            CircleAvatar(
                              radius: 38,
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Icon(icon, size: 36, color: theme.colorScheme.primary),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                            Text(title, style: theme.textTheme.headlineMedium, textAlign: TextAlign.center),
                            const SizedBox(height: AppSpacing.sm),
                            Text(body, style: theme.textTheme.bodyLarge, textAlign: TextAlign.center),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      for (var i = 0; i < _pages.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.all(4),
                          width: i == _page ? 22 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: i == _page ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (last) {
                          AppScope.read(context).completeOnboarding();
                        } else {
                          _controller.nextPage(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOut,
                          );
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(last ? 'ابدأ الآن' : 'التالي'),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
