// Explicit bindings for the original journal v1 identities. Never infer a
// completed group from a mutable catalog or reuse a retired identity.
enum Phase {
  breeze('brisa', [0, 1], 2),
  story('trama', [2, 3], 6);

  const Phase(this.key, this.chapters, this.seed);
  final String key;
  final List<int> chapters;
  final int seed;
  Phase get other => this == breeze ? story : breeze;
}

const groups = ['dawn', 'farewell', 'reading', 'rest'];
const recordedChapters = {0: 0, 1: 0, 2: 1, 3: 1, 4: 2, 5: 2, 6: 3, 7: 3};
Phase phaseOf(int id) => Phase.values.firstWhere(
  (p) => p.chapters.contains(recordedChapters[id]),
  orElse: () => throw ArgumentError.value(id),
);
