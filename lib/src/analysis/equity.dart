/// How evenly something is shared: 1 when everyone has the same, 0 when a single person
/// has everything. Null when there is nothing to compare.
///
/// It is 1 minus the Gini index divided by its maximum, `(n - 1) / n`. Its bounds and
/// extreme cases are proved in `formal/ChatAnalyzer/Equity.lean`.
double? equity(Iterable<int> values) {
  final sorted = values.toList()..sort();
  final n = sorted.length;
  final total = sorted.fold(0, (a, b) => a + b);
  if (n < 2 || total == 0) return null;
  // Once sorted, Σ|x - y| over pairs is Σ (2i - n + 1) xᵢ.
  var pairSum = 0;
  for (var i = 0; i < n; i++) {
    pairSum += (2 * i - n + 1) * sorted[i];
  }
  return 1 - pairSum / ((n - 1) * total);
}
