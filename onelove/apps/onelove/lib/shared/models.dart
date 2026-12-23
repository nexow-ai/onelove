import 'package:freezed_annotation/freezed_annotation.dart';

part 'models.freezed.dart';
part 'models.g.dart';

/// What a signed-in person still has to do. The server decides; see `private.onboarding_step`.
enum OnboardingStep {
  birthdate('birthdate'),
  terms('terms'),
  biometricMatching('biometric_matching'),
  recording('recording'),
  processing('processing'),
  profile('profile'),
  done('done'),
  tooYoung('too_young'),
  suspended('suspended');

  new(this.key);

  factory fromKey(String key) => values.firstWhere((step) => step.key == key);

  final String key;
}

/// Something people are asked to agree to, in the exact version they see.
@Freezed(toJson: false)
abstract class LegalText with _$LegalText {
  const factory({required String kind, required String version, required String language, required String body}) =
      _LegalText;

  factory fromJson(Map<String, dynamic> json) => _$LegalTextFromJson(json);

  static const terms = 'terms';
  static const privacy = 'privacy';
  static const biometricMatching = 'biometric_matching';
}

int ageToday(DateTime birthdate) {
  final now = DateTime.now();
  final hadBirthday = now.month > birthdate.month || (now.month == birthdate.month && now.day >= birthdate.day);
  return now.year - birthdate.year - (hadBirthday ? 0 : 1);
}

/// A video and the person in it, as the feed and the Likes tab show them.
@Freezed(toJson: false)
abstract class VideoCard with _$VideoCard {
  const factory({
    required String videoId,
    required String userId,
    required String displayName,
    required int age,
    required String videoUrl,
    required String posterUrl,
    required bool likedByMe,
    String? city,
    String? job,
    String? lookingFor,
    int? distanceKm,
    @Default([]) List<String> interests,
  }) = _VideoCard;

  factory fromJson(Map<String, dynamic> json) => _$VideoCardFromJson(json);
}

@Freezed(toJson: false)
abstract class ActiveMatch with _$ActiveMatch {
  const factory({
    required String matchId,
    required String displayName,
    required int age,
    required int matchedVideos,
    String? posterUrl,
  }) = _ActiveMatch;

  factory fromJson(Map<String, dynamic> json) => _$ActiveMatchFromJson(json);
}

/// People who wait for a free slot. The server sends blurs, never who they are.
@Freezed(toJson: false)
abstract class WaitingLine with _$WaitingLine {
  const factory({required int total, @Default([]) List<String?> blurs}) = _WaitingLine;

  factory fromJson(Map<String, dynamic> json) => _$WaitingLineFromJson(json);
}

@Freezed(toJson: false)
abstract class MyVideo with _$MyVideo {
  const factory({
    required String videoId,
    required String status,
    required int views,
    required int likes,
    String? videoUrl,
    String? posterUrl,

    /// Why it was turned down: liveness, too_short, too_long, unreadable, expired, failed or review.
    String? rejectReason,

    /// 0 to 10. Null until enough people have watched.
    double? score,
  }) = _MyVideo;

  factory fromJson(Map<String, dynamic> json) => _$MyVideoFromJson(json);
}

@Freezed(toJson: false)
abstract class MyProfile with _$MyProfile {
  const factory({
    required String displayName,
    required DateTime birthdate,
    required bool isPremium,
    DateTime? premiumUntil,
    String? city,
    String? job,
    String? lookingFor,
    @Default([]) List<String> interests,
  }) = _MyProfile;

  const new _();

  factory fromJson(Map<String, dynamic> json) => _$MyProfileFromJson(json);

  /// For display only: the server decides what Premium allows.
  bool get hasPremium => isPremium && (premiumUntil?.isAfter(DateTime.now()) ?? true);

  int get age => ageToday(birthdate);
}
