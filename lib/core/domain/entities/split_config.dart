sealed class SplitConfig {
  const SplitConfig();
}

final class SplitByPageRanges extends SplitConfig {
  const SplitByPageRanges(this.ranges);
  // Each entry is an inclusive [start, end] pair (1-indexed).
  final List<(int, int)> ranges;
}

final class SplitEveryNPages extends SplitConfig {
  const SplitEveryNPages(this.n);
  final int n;
}

final class SplitExtractPages extends SplitConfig {
  const SplitExtractPages(this.pageNumbers);
  // 1-indexed page numbers to extract into individual files.
  final List<int> pageNumbers;
}
