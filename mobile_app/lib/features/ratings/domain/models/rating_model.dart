import 'package:json_annotation/json_annotation.dart';

part 'rating_model.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class RatingModel {
  const RatingModel({
    required this.id,
    required this.raterId,
    required this.rateeId,
    required this.score,
    required this.createdAt,
    this.deviceId,
    this.comment,
    this.rater,
  });

  final String id;
  final String raterId;
  final String rateeId;
  final String? deviceId;
  final int score;
  final String? comment;
  final DateTime createdAt;
  final RatingUserRef? rater;

  factory RatingModel.fromJson(Map<String, dynamic> json) =>
      _$RatingModelFromJson(json);

  Map<String, dynamic> toJson() => _$RatingModelToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class RatingUserRef {
  const RatingUserRef({this.name, this.avatarUrl});

  final String? name;
  final String? avatarUrl;

  factory RatingUserRef.fromJson(Map<String, dynamic> json) =>
      _$RatingUserRefFromJson(json);

  Map<String, dynamic> toJson() => _$RatingUserRefToJson(this);
}

class RatingSummary {
  const RatingSummary({
    required this.average,
    required this.count,
    required this.distribution,
  });

  const RatingSummary.empty()
      : average = 0,
        count = 0,
        distribution = const {1: 0, 2: 0, 3: 0, 4: 0, 5: 0};

  final double average;
  final int count;
  final Map<int, int> distribution;

  factory RatingSummary.fromRatings(List<RatingModel> ratings) {
    if (ratings.isEmpty) return const RatingSummary.empty();
    final dist = <int, int>{1: 0, 2: 0, 3: 0, 4: 0, 5: 0};
    var total = 0;
    for (final r in ratings) {
      total += r.score;
      dist[r.score] = (dist[r.score] ?? 0) + 1;
    }
    return RatingSummary(
      average: total / ratings.length,
      count: ratings.length,
      distribution: dist,
    );
  }
}
