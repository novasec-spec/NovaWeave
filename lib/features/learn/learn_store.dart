import 'package:flutter/foundation.dart';

import '../../core/storage/local_store.dart';

class Lesson {
  const Lesson({required this.id, required this.title, required this.body});

  final String id;
  final String title;
  final String body;
}

class Course {
  const Course({
    required this.id,
    required this.title,
    required this.summary,
    required this.lessons,
  });

  final String id;
  final String title;
  final String summary;
  final List<Lesson> lessons;
}

const List<Course> courseCatalog = [
  Course(
    id: 'ipm',
    title: 'Integrated Pest Management',
    summary: 'Scout, threshold and choose the least-harmful control first.',
    lessons: [
      Lesson(
        id: 'ipm-1',
        title: 'Scouting basics',
        body:
            'Walk a zig-zag route through the field and inspect 20 plants per hectare '
            'at several heights. Record pest counts and damage on the same days each week '
            'so trends are visible.',
      ),
      Lesson(
        id: 'ipm-2',
        title: 'Action thresholds',
        body:
            'Spray only when pest numbers or damage pass the economic threshold for '
            'your crop. Below this level, natural enemies usually keep pests in check.',
      ),
      Lesson(
        id: 'ipm-3',
        title: 'Choosing controls',
        body:
            'Order your options: cultural practices (sanitation, rotation, resistant '
            'varieties), biological control, then selective pesticides. Rotate modes of '
            'action to slow resistance.',
      ),
    ],
  ),
  Course(
    id: 'postharvest',
    title: 'Post-Harvest Handling',
    summary: 'Cut losses between the field and the buyer.',
    lessons: [
      Lesson(
        id: 'ph-1',
        title: 'Harvest timing',
        body:
            'Harvest at the correct maturity stage for the product and the market. '
            'Early morning harvests keep field heat low and produce firmer.',
      ),
      Lesson(
        id: 'ph-2',
        title: 'Cooling and storage',
        body:
            'Remove field heat quickly with shade or cool water. Store perishables at '
            'their recommended temperature and humidity; each cooling step extends life.',
      ),
      Lesson(
        id: 'ph-3',
        title: 'Grain drying',
        body:
            'Dry grain to a safe moisture content before storage (commonly around 13 '
            'percent for maize, confirm for your crop). Damp grain quickly grows mould and '
            'toxins.',
      ),
    ],
  ),
  Course(
    id: 'value',
    title: 'Value Addition Fundamentals',
    summary: 'Turn surplus into products that sell for more.',
    lessons: [
      Lesson(
        id: 'va-1',
        title: 'Food safety first',
        body:
            'Use clean water, clean equipment and hygienic packaging. Keep batch records '
            'so any problem can be traced to its source.',
      ),
      Lesson(
        id: 'va-2',
        title: 'Costing a product',
        body:
            'Add raw material, processing, packaging and overheads per batch, then divide '
            'by saleable units. Use the NovaWeave processing calculator to test margins.',
      ),
      Lesson(
        id: 'va-3',
        title: 'Labelling and shelf life',
        body:
            'Label with product name, net weight, batch code and best-before date. Test '
            'shelf life with real storage trials before quoting it to buyers.',
      ),
    ],
  ),
  Course(
    id: 'soil',
    title: 'Soil Health',
    summary: 'Build fertile soil that resists pests and drought.',
    lessons: [
      Lesson(
        id: 'soil-1',
        title: 'Test before you feed',
        body:
            'A simple soil test shows pH, organic matter and key nutrients. Fertiliser '
            'applied without a test is often wasted or harmful.',
      ),
      Lesson(
        id: 'soil-2',
        title: 'Cover and organic matter',
        body:
            'Mulch and compost keep soil moist, cool and biologically active. Aim to '
            'keep the soil covered as much of the year as possible.',
      ),
    ],
  ),
];

/// Tracks lesson completion. Progress persists on-device.
class LearnStore extends ChangeNotifier {
  LearnStore(this._local);

  static const _key = 'learn.completed.v1';
  final LocalStore _local;
  final Set<String> _completed = {};

  Set<String> get completed => Set.unmodifiable(_completed);

  int get totalLessons =>
      courseCatalog.fold(0, (sum, c) => sum + c.lessons.length);

  int get completedCount => _completed.length;

  double progressFor(Course course) {
    if (course.lessons.isEmpty) return 0;
    final done = course.lessons.where((l) => _completed.contains(l.id)).length;
    return done / course.lessons.length;
  }

  bool isComplete(String lessonId) => _completed.contains(lessonId);

  Future<void> load() async {
    final raw = _local.readJson(_key);
    _completed
      ..clear()
      ..addAll(raw is List ? raw.whereType<String>() : const <String>[]);
    notifyListeners();
  }

  Future<void> setComplete(String lessonId, bool complete) async {
    if (complete) {
      _completed.add(lessonId);
    } else {
      _completed.remove(lessonId);
    }
    await _local.writeJson(_key, _completed.toList());
    notifyListeners();
  }
}
