import 'package:flutter_test/flutter_test.dart';
import 'package:cdlprep/core/data/question_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('question bank loads and searches within budget', () async {
    final repo = QuestionRepository();
    final sw = Stopwatch()..start();
    final cats = await repo.categories();
    final all = await repo.allQuestions();
    final loadMs = sw.elapsedMilliseconds;
    sw.reset();
    final hits = await repo.search('tiedown');
    final searchMs = sw.elapsedMilliseconds;
    // ignore: avoid_print
    print('PERF load=${loadMs}ms questions=${all.length} '
        'visibleCategories=${cats.length} search=${searchMs}ms hits=${hits.length}');
    expect(all.length, greaterThan(1000));
    expect(loadMs, lessThan(3000));
    expect(searchMs, lessThan(500));
    expect(hits, isNotEmpty);
  });
}
