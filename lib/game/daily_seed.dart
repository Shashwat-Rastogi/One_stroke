/// Mulberry32 deterministic PRNG for daily shape selection.
/// Ensures every player gets the same shape on the same calendar day.
class DailySeed {
  /// Generate a deterministic seed from a date string
  static int seedFromDate(DateTime date) {
    final dateStr = '${date.year}${date.month.toString().padLeft(2, '0')}${date.day.toString().padLeft(2, '0')}';
    int hash = 0;
    for (int i = 0; i < dateStr.length; i++) {
      hash = dateStr.codeUnitAt(i) + ((hash << 5) - hash);
    }
    return hash.abs();
  }

  /// Mulberry32 PRNG - returns a function that generates random numbers
  static int Function() mulberry32(int seed) {
    int state = seed;
    return () {
      state += 0x6D2B79F5;
      int t = state;
      t = (t ^ (t >> 15)) * (t | 1);
      t ^= t + (t ^ (t >> 7)) * (t | 61);
      return ((t ^ (t >> 14)) & 0x7FFFFFFF);
    };
  }

  /// Get today's shape index from a list of available shapes
  static int getTodayShapeIndex(int totalShapes) {
    final now = DateTime.now();
    final seed = seedFromDate(now);
    final rng = mulberry32(seed);
    return rng() % totalShapes;
  }

  /// Get today's date string for comparison
  static String getTodayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }
}
