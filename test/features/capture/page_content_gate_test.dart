import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/domain/entities/page_check.dart';
import 'package:oktop_app/features/capture/domain/logic/page_content_gate.dart';

/// The labels ML Kit printed for the 13 photos tried on a Redmi Note 8 (task 1.1).
List<LabelScore> labels(Map<String, double> m) =>
    m.entries.map((e) => LabelScore(e.key, e.value)).toList();

void main() {
  group('real trials on the phone', () {
    test('a clear page (Paper 80-87%) is accepted without asking', () {
      expect(
          judgeContent(
              labels({'Paper': 0.87, 'Monochrome': 0.53, 'Bird': 0.25})),
          isNull); // 2
      expect(
          judgeContent(
              labels({'Paper': 0.84, 'Monochrome': 0.43, 'Pattern': 0.37})),
          isNull); // 3
      expect(
          judgeContent(labels({'Paper': 0.87, 'Pattern': 0.29, 'Flesh': 0.27})),
          isNull); // 6
      expect(
          judgeContent(
              labels({'Paper': 0.80, 'Bird': 0.66, 'Monochrome': 0.45})),
          isNull); // 8
      expect(judgeContent(labels({'Paper': 0.82, 'Monochrome': 0.43})),
          isNull); // 13
    });

    test('a hand holding a page is still a page (Hand 93%, Paper 81%)', () {
      expect(
        judgeContent(
            labels({'Hand': 0.93, 'Skin': 0.90, 'Paper': 0.81, 'Nail': 0.69})),
        isNull,
      ); // 9
    });

    test('a middling Paper (51-62%) with unrelated labels asks the user', () {
      expect(
        judgeContent(labels(
            {'Paper': 0.59, 'Jeans': 0.49, 'Pattern': 0.44, 'Tie': 0.42})),
        PageDoubt.maybeNotAPage,
      ); // 1
      expect(
        judgeContent(labels(
            {'Paper': 0.62, 'Boat': 0.57, 'Vehicle': 0.54, 'Chair': 0.40})),
        PageDoubt.maybeNotAPage,
      ); // 5
      expect(
        judgeContent(labels(
            {'Poster': 0.78, 'Pattern': 0.54, 'Paper': 0.51, 'Hat': 0.48})),
        PageDoubt.maybeNotAPage,
      ); // 7
    });

    test('a selfie, clothes and fabric are not pages', () {
      expect(
        judgeContent(labels(
            {'Cool': 0.90, 'Smile': 0.83, 'Jeans': 0.74, 'Selfie': 0.56})),
        PageDoubt.notAPage,
      ); // 4
      expect(
        judgeContent(labels(
            {'Jersey': 0.77, 'Jacket': 0.61, 'Pattern': 0.53, 'Poster': 0.51})),
        PageDoubt.notAPage,
      ); // 10
      expect(
        judgeContent(labels({
          'Product': 0.87,
          'Pattern': 0.70,
          'Jersey': 0.69,
          'Jacket': 0.62
        })),
        PageDoubt.notAPage,
      ); // 11
      expect(
        judgeContent(labels(
            {'Textile': 0.76, 'Wool': 0.70, 'Knitting': 0.69, 'Jeans': 0.65})),
        PageDoubt.notAPage,
      ); // 12: "Textile" must not count as "text"
    });
  });

  group('the rule', () {
    test('no labels at all is not a page', () {
      expect(judgeContent(const []), PageDoubt.notAPage);
    });

    test('label names are compared whole and without case', () {
      expect(judgeContent(labels({'PAPER': 0.9})), isNull);
      expect(judgeContent(labels({'Wallpaper': 0.9})), PageDoubt.notAPage);
    });

    test('the sure Paper wins over a people label', () {
      expect(judgeContent(labels({'Paper': 0.75, 'Smile': 0.9})), isNull);
    });

    test('a people label this sure vetoes a middling Paper', () {
      expect(judgeContent(labels({'Paper': 0.65, 'Selfie': 0.9})),
          PageDoubt.notAPage);
    });

    test('the boundaries: 0.70 is clear, 0.40 is still possible', () {
      expect(judgeContent(labels({'Paper': 0.70})), isNull);
      expect(judgeContent(labels({'Paper': 0.699})), PageDoubt.maybeNotAPage);
      expect(judgeContent(labels({'Paper': 0.40})), PageDoubt.maybeNotAPage);
      expect(judgeContent(labels({'Paper': 0.399})), PageDoubt.notAPage);
    });
  });
}
