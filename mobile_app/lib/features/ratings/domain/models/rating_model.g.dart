// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RatingModel _$RatingModelFromJson(Map<String, dynamic> json) => RatingModel(
  id: json['id'] as String,
  raterId: json['rater_id'] as String,
  rateeId: json['ratee_id'] as String,
  score: (json['score'] as num).toInt(),
  createdAt: DateTime.parse(json['created_at'] as String),
  deviceId: json['device_id'] as String?,
  comment: json['comment'] as String?,
  rater: json['rater'] == null
      ? null
      : RatingUserRef.fromJson(json['rater'] as Map<String, dynamic>),
);

Map<String, dynamic> _$RatingModelToJson(RatingModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'rater_id': instance.raterId,
      'ratee_id': instance.rateeId,
      'device_id': instance.deviceId,
      'score': instance.score,
      'comment': instance.comment,
      'created_at': instance.createdAt.toIso8601String(),
      'rater': instance.rater,
    };

RatingUserRef _$RatingUserRefFromJson(Map<String, dynamic> json) =>
    RatingUserRef(
      name: json['name'] as String?,
      avatarUrl: json['avatar_url'] as String?,
    );

Map<String, dynamic> _$RatingUserRefToJson(RatingUserRef instance) =>
    <String, dynamic>{'name': instance.name, 'avatar_url': instance.avatarUrl};
