import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/widgets/common.dart';
import 'learn_store.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LearnStore>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('AgriLearn')),
      body: PageList(
        children: [
          SectionCard(
            title: 'Your progress',
            icon: Icons.school_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${store.completedCount} of ${store.totalLessons} lessons complete',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: store.totalLessons == 0
                      ? 0
                      : store.completedCount / store.totalLessons,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          for (final course in courseCatalog)
            Card(
              child: ExpansionTile(
                shape: const RoundedRectangleBorder(side: BorderSide.none),
                title: Text(course.title),
                subtitle: Text(course.summary),
                trailing: SizedBox(
                  width: 44,
                  child: Text(
                    '${(store.progressFor(course) * 100).round()}%',
                    textAlign: TextAlign.end,
                    style: theme.textTheme.labelLarge,
                  ),
                ),
                childrenPadding: const EdgeInsets.only(bottom: 8),
                children: [
                  for (final lesson in course.lessons)
                    CheckboxListTile(
                      value: store.isComplete(lesson.id),
                      title: Text(lesson.title),
                      controlAffinity: ListTileControlAffinity.leading,
                      secondary: IconButton(
                        tooltip: 'Read lesson',
                        icon: const Icon(Icons.menu_book_outlined),
                        onPressed: () => _readLesson(context, lesson),
                      ),
                      onChanged: (v) => context.read<LearnStore>().setComplete(
                        lesson.id,
                        v ?? false,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _readLesson(BuildContext context, Lesson lesson) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(lesson.title),
        content: SingleChildScrollView(child: Text(lesson.body)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          FilledButton(
            onPressed: () {
              context.read<LearnStore>().setComplete(lesson.id, true);
              Navigator.pop(ctx);
            },
            child: const Text('Mark complete'),
          ),
        ],
      ),
    );
  }
}
