Map<String, Map<String, double>> normalizeMatrix(
    Map<String, Map<String, int>> matrix) {
  final normalizedMatrix = <String, Map<String, double>>{};
  final participants = matrix.keys.toList();

  for (final p1 in participants) {
    normalizedMatrix[p1] = {};
    final rowSum = matrix[p1]!.values.reduce((a, b) => a + b);

    for (final p2 in participants) {
      if (rowSum == 0) {
        normalizedMatrix[p1]![p2] = 0;
      } else {
        normalizedMatrix[p1]![p2] = (matrix[p1]![p2] ?? 0) / rowSum;
      }
    }
  }

  return normalizedMatrix;
}

double calculateGiniCoefficient(List<int> values) {
  if (values.isEmpty) return 0.0;

  // Sort values in ascending order
  values.sort();

  final n = values.length;
  double sumOfDifferences = 0;
  double sumOfValues = values.reduce((a, b) => a + b).toDouble();

  if (sumOfValues == 0) return 0.0; // Avoid division by zero if all values are zero

  for (int i = 0; i < n; i++) {
    for (int j = 0; j < n; j++) {
      sumOfDifferences += (values[i] - values[j]).abs();
    }
  }

  return sumOfDifferences / (2 * n * n * sumOfValues);
}
