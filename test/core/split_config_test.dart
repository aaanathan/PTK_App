import 'package:flutter_test/flutter_test.dart';
import 'package:ptk_app/core/domain/entities/split_config.dart';

void main() {
  group('SplitConfig subtypes', () {
    test('SplitByPageRanges stores ranges', () {
      const cfg = SplitByPageRanges([(1, 3), (4, 7)]);
      expect(cfg.ranges.length, 2);
      expect(cfg.ranges[0], (1, 3));
    });

    test('SplitEveryNPages stores n', () {
      const cfg = SplitEveryNPages(5);
      expect(cfg.n, 5);
    });

    test('SplitExtractPages stores page numbers', () {
      const cfg = SplitExtractPages([1, 3, 5]);
      expect(cfg.pageNumbers, [1, 3, 5]);
    });

    test('switch dispatch works for all subtypes', () {
      String label(SplitConfig c) => switch (c) {
            SplitByPageRanges() => 'ranges',
            SplitEveryNPages() => 'every_n',
            SplitExtractPages() => 'extract',
          };

      expect(label(const SplitByPageRanges([(1, 2)])), 'ranges');
      expect(label(const SplitEveryNPages(2)), 'every_n');
      expect(label(const SplitExtractPages([1])), 'extract');
    });
  });
}
