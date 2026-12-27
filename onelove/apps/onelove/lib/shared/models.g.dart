// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LegalText _$LegalTextFromJson(Map<String, dynamic> json) => $checkedCreate('_LegalText', json, ($checkedConvert) {
  final val = _LegalText(
    kind: $checkedConvert('kind', (v) => v as String),
    version: $checkedConvert('version', (v) => v as String),
    language: $checkedConvert('language', (v) => v as String),
    body: $checkedConvert('body', (v) => v as String),
  );
  return val;
});

_VideoCard _$VideoCardFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_VideoCard',
  json,
  ($checkedConvert) {
    final val = _VideoCard(
      videoId: $checkedConvert('video_id', (v) => v as String),
      userId: $checkedConvert('user_id', (v) => v as String),
      displayName: $checkedConvert('display_name', (v) => v as String),
      age: $checkedConvert('age', (v) => (v as num).toInt()),
      videoUrl: $checkedConvert('video_url', (v) => v as String),
      posterUrl: $checkedConvert('poster_url', (v) => v as String),
      likedByMe: $checkedConvert('liked_by_me', (v) => v as bool),
      city: $checkedConvert('city', (v) => v as String?),
      job: $checkedConvert('job', (v) => v as String?),
      lookingFor: $checkedConvert('looking_for', (v) => v as String?),
      distanceKm: $checkedConvert('distance_km', (v) => (v as num?)?.toInt()),
      interests: $checkedConvert(
        'interests',
        (v) => (v as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'videoId': 'video_id',
    'userId': 'user_id',
    'displayName': 'display_name',
    'videoUrl': 'video_url',
    'posterUrl': 'poster_url',
    'likedByMe': 'liked_by_me',
    'lookingFor': 'looking_for',
    'distanceKm': 'distance_km',
  },
);

_ActiveMatch _$ActiveMatchFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_ActiveMatch',
  json,
  ($checkedConvert) {
    final val = _ActiveMatch(
      matchId: $checkedConvert('match_id', (v) => v as String),
      displayName: $checkedConvert('display_name', (v) => v as String),
      age: $checkedConvert('age', (v) => (v as num).toInt()),
      matchedVideos: $checkedConvert('matched_videos', (v) => (v as num).toInt()),
      posterUrl: $checkedConvert('poster_url', (v) => v as String?),
    );
    return val;
  },
  fieldKeyMap: const {
    'matchId': 'match_id',
    'displayName': 'display_name',
    'matchedVideos': 'matched_videos',
    'posterUrl': 'poster_url',
  },
);

_WaitingLine _$WaitingLineFromJson(Map<String, dynamic> json) =>
    $checkedCreate('_WaitingLine', json, ($checkedConvert) {
      final val = _WaitingLine(
        total: $checkedConvert('total', (v) => (v as num).toInt()),
        blurs: $checkedConvert('blurs', (v) => (v as List<dynamic>?)?.map((e) => e as String?).toList() ?? const []),
      );
      return val;
    });

_MyVideo _$MyVideoFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_MyVideo',
  json,
  ($checkedConvert) {
    final val = _MyVideo(
      videoId: $checkedConvert('video_id', (v) => v as String),
      status: $checkedConvert('status', (v) => v as String),
      views: $checkedConvert('views', (v) => (v as num).toInt()),
      likes: $checkedConvert('likes', (v) => (v as num).toInt()),
      videoUrl: $checkedConvert('video_url', (v) => v as String?),
      posterUrl: $checkedConvert('poster_url', (v) => v as String?),
      rejectReason: $checkedConvert('reject_reason', (v) => v as String?),
      score: $checkedConvert('score', (v) => (v as num?)?.toDouble()),
    );
    return val;
  },
  fieldKeyMap: const {
    'videoId': 'video_id',
    'videoUrl': 'video_url',
    'posterUrl': 'poster_url',
    'rejectReason': 'reject_reason',
  },
);

_MyProfile _$MyProfileFromJson(Map<String, dynamic> json) => $checkedCreate(
  '_MyProfile',
  json,
  ($checkedConvert) {
    final val = _MyProfile(
      displayName: $checkedConvert('display_name', (v) => v as String),
      birthdate: $checkedConvert('birthdate', (v) => DateTime.parse(v as String)),
      isPremium: $checkedConvert('is_premium', (v) => v as bool),
      premiumUntil: $checkedConvert('premium_until', (v) => v == null ? null : DateTime.parse(v as String)),
      city: $checkedConvert('city', (v) => v as String?),
      job: $checkedConvert('job', (v) => v as String?),
      lookingFor: $checkedConvert('looking_for', (v) => v as String?),
      interests: $checkedConvert(
        'interests',
        (v) => (v as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      ),
    );
    return val;
  },
  fieldKeyMap: const {
    'displayName': 'display_name',
    'isPremium': 'is_premium',
    'premiumUntil': 'premium_until',
    'lookingFor': 'looking_for',
  },
);
