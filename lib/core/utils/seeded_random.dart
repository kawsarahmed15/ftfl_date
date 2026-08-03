import 'dart:math';

class SeededRandom {
  SeededRandom._();

  static double getDouble(String seedStr, int offset) {
    final hashCode = seedStr.hashCode;
    final random = Random(hashCode + offset);
    return random.nextDouble();
  }

  static int getInt(String seedStr, int offset, int min, int max) {
    final hashCode = seedStr.hashCode;
    final random = Random(hashCode + offset);
    if (min >= max) return min;
    return min + random.nextInt(max - min + 1);
  }

  static T pickOne<T>(String seedStr, int offset, List<T> list) {
    if (list.isEmpty) throw ArgumentError("List cannot be empty");
    final index = getInt(seedStr, offset, 0, list.length - 1);
    return list[index];
  }

  static bool getBool(String seedStr, int offset, double probability) {
    return getDouble(seedStr, offset) < probability;
  }
}
