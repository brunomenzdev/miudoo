import 'catalog.dart';

class Assessment {
  const Assessment({
    this.score,
    this.leading,
    this.participation,
    this.useful,
    this.fun,
  });
  final int? score, leading, participation;
  final bool? useful, fun;
  bool get empty =>
      score == null &&
      leading == null &&
      participation == null &&
      useful == null &&
      fun == null;

  Json get shared => {'score': ?score, 'participation': ?participation};
  Json toJson() => {
    ...shared,
    'leading': ?leading,
    'useful': ?useful,
    'fun': ?fun,
  };
  factory Assessment.decode(Json raw) {
    final result = Assessment(
      score: raw['score'],
      leading: raw['leading'],
      participation: raw['participation'],
      useful: raw['useful'],
      fun: raw['fun'],
    );
    if ([result.score, result.leading].nonNulls.any((v) => v < 1 || v > 5) ||
        result.participation != null &&
            (result.participation! < 1 || result.participation! > 6)) {
      throw const FormatException('Invalid assessment');
    }
    return result;
  }
}
