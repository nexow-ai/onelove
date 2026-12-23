// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LegalText {

 String get kind; String get version; String get language; String get body;
/// Create a copy of LegalText
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LegalTextCopyWith<LegalText> get copyWith => _$LegalTextCopyWithImpl<LegalText>(this as LegalText, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LegalText;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LegalText&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.body, _this.body) || other.body == _this.body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LegalText;
  return Object.hash(runtimeType,_this.kind,_this.version,_this.language,_this.body);
}

@override
String toString() {
  final _this = this as LegalText;
  return 'LegalText(kind: ${_this.kind}, version: ${_this.version}, language: ${_this.language}, body: ${_this.body})';
}


}

/// @nodoc
abstract mixin class $LegalTextCopyWith<$Res>  {
  factory $LegalTextCopyWith(LegalText value, $Res Function(LegalText) _then) = _$LegalTextCopyWithImpl;
@useResult
$Res call({
 String kind, String version, String language, String body
});




}
/// @nodoc
class _$LegalTextCopyWithImpl<$Res>
    implements $LegalTextCopyWith<$Res> {
  _$LegalTextCopyWithImpl(this._self, this._then);

  final LegalText _self;
  final $Res Function(LegalText) _then;

/// Create a copy of LegalText
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? version = null,Object? language = null,Object? body = null,}) {
  return _then(LegalText(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LegalText].
extension LegalTextPatterns on LegalText {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LegalText value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LegalText() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LegalText value)  $default,){
final _that = this;
switch (_that) {
case _LegalText():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LegalText value)?  $default,){
final _that = this;
switch (_that) {
case _LegalText() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  String version,  String language,  String body)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LegalText() when $default != null:
return $default(_that.kind,_that.version,_that.language,_that.body);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  String version,  String language,  String body)  $default,) {final _that = this;
switch (_that) {
case _LegalText():
return $default(_that.kind,_that.version,_that.language,_that.body);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  String version,  String language,  String body)?  $default,) {final _that = this;
switch (_that) {
case _LegalText() when $default != null:
return $default(_that.kind,_that.version,_that.language,_that.body);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _LegalText implements LegalText {
  const _LegalText({required this.kind, required this.version, required this.language, required this.body});
  factory _LegalText.fromJson(Map<String, dynamic> json) => _$LegalTextFromJson(json);

@override final  String kind;
@override final  String version;
@override final  String language;
@override final  String body;

/// Create a copy of LegalText
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LegalTextCopyWith<_LegalText> get copyWith => __$LegalTextCopyWithImpl<_LegalText>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LegalText&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.version, version) || other.version == version)&&(identical(other.language, language) || other.language == language)&&(identical(other.body, body) || other.body == body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,version,language,body);
}

@override
String toString() {
    return 'LegalText(kind: $kind, version: $version, language: $language, body: $body)';
}


}

/// @nodoc
abstract mixin class _$LegalTextCopyWith<$Res> implements $LegalTextCopyWith<$Res> {
  factory _$LegalTextCopyWith(_LegalText value, $Res Function(_LegalText) _then) = __$LegalTextCopyWithImpl;
@override @useResult
$Res call({
 String kind, String version, String language, String body
});




}
/// @nodoc
class __$LegalTextCopyWithImpl<$Res>
    implements _$LegalTextCopyWith<$Res> {
  __$LegalTextCopyWithImpl(this._self, this._then);

  final _LegalText _self;
  final $Res Function(_LegalText) _then;

/// Create a copy of LegalText
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? version = null,Object? language = null,Object? body = null,}) {
  return _then(_LegalText(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$VideoCard {

 String get videoId; String get userId; String get displayName; int get age; String get videoUrl; String get posterUrl; bool get likedByMe; String? get city; String? get job; String? get lookingFor; int? get distanceKm; List<String> get interests;
/// Create a copy of VideoCard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VideoCardCopyWith<VideoCard> get copyWith => _$VideoCardCopyWithImpl<VideoCard>(this as VideoCard, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VideoCard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VideoCard&&(identical(other.videoId, _this.videoId) || other.videoId == _this.videoId)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.videoUrl, _this.videoUrl) || other.videoUrl == _this.videoUrl)&&(identical(other.posterUrl, _this.posterUrl) || other.posterUrl == _this.posterUrl)&&(identical(other.likedByMe, _this.likedByMe) || other.likedByMe == _this.likedByMe)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.lookingFor, _this.lookingFor) || other.lookingFor == _this.lookingFor)&&(identical(other.distanceKm, _this.distanceKm) || other.distanceKm == _this.distanceKm)&&const DeepCollectionEquality().equals(other.interests, _this.interests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VideoCard;
  return Object.hash(runtimeType,_this.videoId,_this.userId,_this.displayName,_this.age,_this.videoUrl,_this.posterUrl,_this.likedByMe,_this.city,_this.job,_this.lookingFor,_this.distanceKm,const DeepCollectionEquality().hash(_this.interests));
}

@override
String toString() {
  final _this = this as VideoCard;
  return 'VideoCard(videoId: ${_this.videoId}, userId: ${_this.userId}, displayName: ${_this.displayName}, age: ${_this.age}, videoUrl: ${_this.videoUrl}, posterUrl: ${_this.posterUrl}, likedByMe: ${_this.likedByMe}, city: ${_this.city}, job: ${_this.job}, lookingFor: ${_this.lookingFor}, distanceKm: ${_this.distanceKm}, interests: ${_this.interests})';
}


}

/// @nodoc
abstract mixin class $VideoCardCopyWith<$Res>  {
  factory $VideoCardCopyWith(VideoCard value, $Res Function(VideoCard) _then) = _$VideoCardCopyWithImpl;
@useResult
$Res call({
 String videoId, String userId, String displayName, int age, String videoUrl, String posterUrl, bool likedByMe, String? city, String? job, String? lookingFor, int? distanceKm, List<String> interests
});




}
/// @nodoc
class _$VideoCardCopyWithImpl<$Res>
    implements $VideoCardCopyWith<$Res> {
  _$VideoCardCopyWithImpl(this._self, this._then);

  final VideoCard _self;
  final $Res Function(VideoCard) _then;

/// Create a copy of VideoCard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? videoId = null,Object? userId = null,Object? displayName = null,Object? age = null,Object? videoUrl = null,Object? posterUrl = null,Object? likedByMe = null,Object? city = freezed,Object? job = freezed,Object? lookingFor = freezed,Object? distanceKm = freezed,Object? interests = null,}) {
  return _then(VideoCard(
videoId: null == videoId ? _self.videoId : videoId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,videoUrl: null == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String,posterUrl: null == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String,likedByMe: null == likedByMe ? _self.likedByMe : likedByMe // ignore: cast_nullable_to_non_nullable
as bool,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as String?,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as int?,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [VideoCard].
extension VideoCardPatterns on VideoCard {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VideoCard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VideoCard() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VideoCard value)  $default,){
final _that = this;
switch (_that) {
case _VideoCard():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VideoCard value)?  $default,){
final _that = this;
switch (_that) {
case _VideoCard() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String videoId,  String userId,  String displayName,  int age,  String videoUrl,  String posterUrl,  bool likedByMe,  String? city,  String? job,  String? lookingFor,  int? distanceKm,  List<String> interests)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VideoCard() when $default != null:
return $default(_that.videoId,_that.userId,_that.displayName,_that.age,_that.videoUrl,_that.posterUrl,_that.likedByMe,_that.city,_that.job,_that.lookingFor,_that.distanceKm,_that.interests);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String videoId,  String userId,  String displayName,  int age,  String videoUrl,  String posterUrl,  bool likedByMe,  String? city,  String? job,  String? lookingFor,  int? distanceKm,  List<String> interests)  $default,) {final _that = this;
switch (_that) {
case _VideoCard():
return $default(_that.videoId,_that.userId,_that.displayName,_that.age,_that.videoUrl,_that.posterUrl,_that.likedByMe,_that.city,_that.job,_that.lookingFor,_that.distanceKm,_that.interests);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String videoId,  String userId,  String displayName,  int age,  String videoUrl,  String posterUrl,  bool likedByMe,  String? city,  String? job,  String? lookingFor,  int? distanceKm,  List<String> interests)?  $default,) {final _that = this;
switch (_that) {
case _VideoCard() when $default != null:
return $default(_that.videoId,_that.userId,_that.displayName,_that.age,_that.videoUrl,_that.posterUrl,_that.likedByMe,_that.city,_that.job,_that.lookingFor,_that.distanceKm,_that.interests);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _VideoCard implements VideoCard {
  const _VideoCard({required this.videoId, required this.userId, required this.displayName, required this.age, required this.videoUrl, required this.posterUrl, required this.likedByMe, this.city, this.job, this.lookingFor, this.distanceKm,  List<String> interests = const []}): _interests = interests;
  factory _VideoCard.fromJson(Map<String, dynamic> json) => _$VideoCardFromJson(json);

@override final  String videoId;
@override final  String userId;
@override final  String displayName;
@override final  int age;
@override final  String videoUrl;
@override final  String posterUrl;
@override final  bool likedByMe;
@override final  String? city;
@override final  String? job;
@override final  String? lookingFor;
@override final  int? distanceKm;
 final  List<String> _interests;
@override@JsonKey() List<String> get interests {
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interests);
}


/// Create a copy of VideoCard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VideoCardCopyWith<_VideoCard> get copyWith => __$VideoCardCopyWithImpl<_VideoCard>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VideoCard&&(identical(other.videoId, videoId) || other.videoId == videoId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.age, age) || other.age == age)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.posterUrl, posterUrl) || other.posterUrl == posterUrl)&&(identical(other.likedByMe, likedByMe) || other.likedByMe == likedByMe)&&(identical(other.city, city) || other.city == city)&&(identical(other.job, job) || other.job == job)&&(identical(other.lookingFor, lookingFor) || other.lookingFor == lookingFor)&&(identical(other.distanceKm, distanceKm) || other.distanceKm == distanceKm)&&const DeepCollectionEquality().equals(other.interests, _interests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,videoId,userId,displayName,age,videoUrl,posterUrl,likedByMe,city,job,lookingFor,distanceKm,const DeepCollectionEquality().hash(_interests));
}

@override
String toString() {
    return 'VideoCard(videoId: $videoId, userId: $userId, displayName: $displayName, age: $age, videoUrl: $videoUrl, posterUrl: $posterUrl, likedByMe: $likedByMe, city: $city, job: $job, lookingFor: $lookingFor, distanceKm: $distanceKm, interests: $interests)';
}


}

/// @nodoc
abstract mixin class _$VideoCardCopyWith<$Res> implements $VideoCardCopyWith<$Res> {
  factory _$VideoCardCopyWith(_VideoCard value, $Res Function(_VideoCard) _then) = __$VideoCardCopyWithImpl;
@override @useResult
$Res call({
 String videoId, String userId, String displayName, int age, String videoUrl, String posterUrl, bool likedByMe, String? city, String? job, String? lookingFor, int? distanceKm, List<String> interests
});




}
/// @nodoc
class __$VideoCardCopyWithImpl<$Res>
    implements _$VideoCardCopyWith<$Res> {
  __$VideoCardCopyWithImpl(this._self, this._then);

  final _VideoCard _self;
  final $Res Function(_VideoCard) _then;

/// Create a copy of VideoCard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? videoId = null,Object? userId = null,Object? displayName = null,Object? age = null,Object? videoUrl = null,Object? posterUrl = null,Object? likedByMe = null,Object? city = freezed,Object? job = freezed,Object? lookingFor = freezed,Object? distanceKm = freezed,Object? interests = null,}) {
  return _then(_VideoCard(
videoId: null == videoId ? _self.videoId : videoId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,videoUrl: null == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String,posterUrl: null == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String,likedByMe: null == likedByMe ? _self.likedByMe : likedByMe // ignore: cast_nullable_to_non_nullable
as bool,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as String?,distanceKm: freezed == distanceKm ? _self.distanceKm : distanceKm // ignore: cast_nullable_to_non_nullable
as int?,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$ActiveMatch {

 String get matchId; String get displayName; int get age; int get matchedVideos; String? get posterUrl;
/// Create a copy of ActiveMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ActiveMatchCopyWith<ActiveMatch> get copyWith => _$ActiveMatchCopyWithImpl<ActiveMatch>(this as ActiveMatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ActiveMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ActiveMatch&&(identical(other.matchId, _this.matchId) || other.matchId == _this.matchId)&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.age, _this.age) || other.age == _this.age)&&(identical(other.matchedVideos, _this.matchedVideos) || other.matchedVideos == _this.matchedVideos)&&(identical(other.posterUrl, _this.posterUrl) || other.posterUrl == _this.posterUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ActiveMatch;
  return Object.hash(runtimeType,_this.matchId,_this.displayName,_this.age,_this.matchedVideos,_this.posterUrl);
}

@override
String toString() {
  final _this = this as ActiveMatch;
  return 'ActiveMatch(matchId: ${_this.matchId}, displayName: ${_this.displayName}, age: ${_this.age}, matchedVideos: ${_this.matchedVideos}, posterUrl: ${_this.posterUrl})';
}


}

/// @nodoc
abstract mixin class $ActiveMatchCopyWith<$Res>  {
  factory $ActiveMatchCopyWith(ActiveMatch value, $Res Function(ActiveMatch) _then) = _$ActiveMatchCopyWithImpl;
@useResult
$Res call({
 String matchId, String displayName, int age, int matchedVideos, String? posterUrl
});




}
/// @nodoc
class _$ActiveMatchCopyWithImpl<$Res>
    implements $ActiveMatchCopyWith<$Res> {
  _$ActiveMatchCopyWithImpl(this._self, this._then);

  final ActiveMatch _self;
  final $Res Function(ActiveMatch) _then;

/// Create a copy of ActiveMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matchId = null,Object? displayName = null,Object? age = null,Object? matchedVideos = null,Object? posterUrl = freezed,}) {
  return _then(ActiveMatch(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,matchedVideos: null == matchedVideos ? _self.matchedVideos : matchedVideos // ignore: cast_nullable_to_non_nullable
as int,posterUrl: freezed == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ActiveMatch].
extension ActiveMatchPatterns on ActiveMatch {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ActiveMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ActiveMatch() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ActiveMatch value)  $default,){
final _that = this;
switch (_that) {
case _ActiveMatch():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ActiveMatch value)?  $default,){
final _that = this;
switch (_that) {
case _ActiveMatch() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String matchId,  String displayName,  int age,  int matchedVideos,  String? posterUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ActiveMatch() when $default != null:
return $default(_that.matchId,_that.displayName,_that.age,_that.matchedVideos,_that.posterUrl);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String matchId,  String displayName,  int age,  int matchedVideos,  String? posterUrl)  $default,) {final _that = this;
switch (_that) {
case _ActiveMatch():
return $default(_that.matchId,_that.displayName,_that.age,_that.matchedVideos,_that.posterUrl);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String matchId,  String displayName,  int age,  int matchedVideos,  String? posterUrl)?  $default,) {final _that = this;
switch (_that) {
case _ActiveMatch() when $default != null:
return $default(_that.matchId,_that.displayName,_that.age,_that.matchedVideos,_that.posterUrl);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _ActiveMatch implements ActiveMatch {
  const _ActiveMatch({required this.matchId, required this.displayName, required this.age, required this.matchedVideos, this.posterUrl});
  factory _ActiveMatch.fromJson(Map<String, dynamic> json) => _$ActiveMatchFromJson(json);

@override final  String matchId;
@override final  String displayName;
@override final  int age;
@override final  int matchedVideos;
@override final  String? posterUrl;

/// Create a copy of ActiveMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ActiveMatchCopyWith<_ActiveMatch> get copyWith => __$ActiveMatchCopyWithImpl<_ActiveMatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ActiveMatch&&(identical(other.matchId, matchId) || other.matchId == matchId)&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.age, age) || other.age == age)&&(identical(other.matchedVideos, matchedVideos) || other.matchedVideos == matchedVideos)&&(identical(other.posterUrl, posterUrl) || other.posterUrl == posterUrl));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,matchId,displayName,age,matchedVideos,posterUrl);
}

@override
String toString() {
    return 'ActiveMatch(matchId: $matchId, displayName: $displayName, age: $age, matchedVideos: $matchedVideos, posterUrl: $posterUrl)';
}


}

/// @nodoc
abstract mixin class _$ActiveMatchCopyWith<$Res> implements $ActiveMatchCopyWith<$Res> {
  factory _$ActiveMatchCopyWith(_ActiveMatch value, $Res Function(_ActiveMatch) _then) = __$ActiveMatchCopyWithImpl;
@override @useResult
$Res call({
 String matchId, String displayName, int age, int matchedVideos, String? posterUrl
});




}
/// @nodoc
class __$ActiveMatchCopyWithImpl<$Res>
    implements _$ActiveMatchCopyWith<$Res> {
  __$ActiveMatchCopyWithImpl(this._self, this._then);

  final _ActiveMatch _self;
  final $Res Function(_ActiveMatch) _then;

/// Create a copy of ActiveMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchId = null,Object? displayName = null,Object? age = null,Object? matchedVideos = null,Object? posterUrl = freezed,}) {
  return _then(_ActiveMatch(
matchId: null == matchId ? _self.matchId : matchId // ignore: cast_nullable_to_non_nullable
as String,displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,age: null == age ? _self.age : age // ignore: cast_nullable_to_non_nullable
as int,matchedVideos: null == matchedVideos ? _self.matchedVideos : matchedVideos // ignore: cast_nullable_to_non_nullable
as int,posterUrl: freezed == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$WaitingLine {

 int get total; List<String?> get blurs;
/// Create a copy of WaitingLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WaitingLineCopyWith<WaitingLine> get copyWith => _$WaitingLineCopyWithImpl<WaitingLine>(this as WaitingLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WaitingLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WaitingLine&&(identical(other.total, _this.total) || other.total == _this.total)&&const DeepCollectionEquality().equals(other.blurs, _this.blurs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as WaitingLine;
  return Object.hash(runtimeType,_this.total,const DeepCollectionEquality().hash(_this.blurs));
}

@override
String toString() {
  final _this = this as WaitingLine;
  return 'WaitingLine(total: ${_this.total}, blurs: ${_this.blurs})';
}


}

/// @nodoc
abstract mixin class $WaitingLineCopyWith<$Res>  {
  factory $WaitingLineCopyWith(WaitingLine value, $Res Function(WaitingLine) _then) = _$WaitingLineCopyWithImpl;
@useResult
$Res call({
 int total, List<String?> blurs
});




}
/// @nodoc
class _$WaitingLineCopyWithImpl<$Res>
    implements $WaitingLineCopyWith<$Res> {
  _$WaitingLineCopyWithImpl(this._self, this._then);

  final WaitingLine _self;
  final $Res Function(WaitingLine) _then;

/// Create a copy of WaitingLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? blurs = null,}) {
  return _then(WaitingLine(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,blurs: null == blurs ? _self.blurs : blurs // ignore: cast_nullable_to_non_nullable
as List<String?>,
  ));
}

}


/// Adds pattern-matching-related methods to [WaitingLine].
extension WaitingLinePatterns on WaitingLine {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WaitingLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WaitingLine() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WaitingLine value)  $default,){
final _that = this;
switch (_that) {
case _WaitingLine():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WaitingLine value)?  $default,){
final _that = this;
switch (_that) {
case _WaitingLine() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  List<String?> blurs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WaitingLine() when $default != null:
return $default(_that.total,_that.blurs);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  List<String?> blurs)  $default,) {final _that = this;
switch (_that) {
case _WaitingLine():
return $default(_that.total,_that.blurs);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  List<String?> blurs)?  $default,) {final _that = this;
switch (_that) {
case _WaitingLine() when $default != null:
return $default(_that.total,_that.blurs);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _WaitingLine implements WaitingLine {
  const _WaitingLine({required this.total,  List<String?> blurs = const []}): _blurs = blurs;
  factory _WaitingLine.fromJson(Map<String, dynamic> json) => _$WaitingLineFromJson(json);

@override final  int total;
 final  List<String?> _blurs;
@override@JsonKey() List<String?> get blurs {
  if (_blurs is EqualUnmodifiableListView) return _blurs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blurs);
}


/// Create a copy of WaitingLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WaitingLineCopyWith<_WaitingLine> get copyWith => __$WaitingLineCopyWithImpl<_WaitingLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WaitingLine&&(identical(other.total, total) || other.total == total)&&const DeepCollectionEquality().equals(other.blurs, _blurs));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,total,const DeepCollectionEquality().hash(_blurs));
}

@override
String toString() {
    return 'WaitingLine(total: $total, blurs: $blurs)';
}


}

/// @nodoc
abstract mixin class _$WaitingLineCopyWith<$Res> implements $WaitingLineCopyWith<$Res> {
  factory _$WaitingLineCopyWith(_WaitingLine value, $Res Function(_WaitingLine) _then) = __$WaitingLineCopyWithImpl;
@override @useResult
$Res call({
 int total, List<String?> blurs
});




}
/// @nodoc
class __$WaitingLineCopyWithImpl<$Res>
    implements _$WaitingLineCopyWith<$Res> {
  __$WaitingLineCopyWithImpl(this._self, this._then);

  final _WaitingLine _self;
  final $Res Function(_WaitingLine) _then;

/// Create a copy of WaitingLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? blurs = null,}) {
  return _then(_WaitingLine(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,blurs: null == blurs ? _self._blurs : blurs // ignore: cast_nullable_to_non_nullable
as List<String?>,
  ));
}


}


/// @nodoc
mixin _$MyVideo {

 String get videoId; String get status; int get views; int get likes; String? get videoUrl; String? get posterUrl;/// Why it was turned down: liveness, too_short, too_long, unreadable, expired, failed or review.
 String? get rejectReason;/// 0 to 10. Null until enough people have watched.
 double? get score;
/// Create a copy of MyVideo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyVideoCopyWith<MyVideo> get copyWith => _$MyVideoCopyWithImpl<MyVideo>(this as MyVideo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyVideo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyVideo&&(identical(other.videoId, _this.videoId) || other.videoId == _this.videoId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.views, _this.views) || other.views == _this.views)&&(identical(other.likes, _this.likes) || other.likes == _this.likes)&&(identical(other.videoUrl, _this.videoUrl) || other.videoUrl == _this.videoUrl)&&(identical(other.posterUrl, _this.posterUrl) || other.posterUrl == _this.posterUrl)&&(identical(other.rejectReason, _this.rejectReason) || other.rejectReason == _this.rejectReason)&&(identical(other.score, _this.score) || other.score == _this.score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyVideo;
  return Object.hash(runtimeType,_this.videoId,_this.status,_this.views,_this.likes,_this.videoUrl,_this.posterUrl,_this.rejectReason,_this.score);
}

@override
String toString() {
  final _this = this as MyVideo;
  return 'MyVideo(videoId: ${_this.videoId}, status: ${_this.status}, views: ${_this.views}, likes: ${_this.likes}, videoUrl: ${_this.videoUrl}, posterUrl: ${_this.posterUrl}, rejectReason: ${_this.rejectReason}, score: ${_this.score})';
}


}

/// @nodoc
abstract mixin class $MyVideoCopyWith<$Res>  {
  factory $MyVideoCopyWith(MyVideo value, $Res Function(MyVideo) _then) = _$MyVideoCopyWithImpl;
@useResult
$Res call({
 String videoId, String status, int views, int likes, String? videoUrl, String? posterUrl, String? rejectReason, double? score
});




}
/// @nodoc
class _$MyVideoCopyWithImpl<$Res>
    implements $MyVideoCopyWith<$Res> {
  _$MyVideoCopyWithImpl(this._self, this._then);

  final MyVideo _self;
  final $Res Function(MyVideo) _then;

/// Create a copy of MyVideo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? videoId = null,Object? status = null,Object? views = null,Object? likes = null,Object? videoUrl = freezed,Object? posterUrl = freezed,Object? rejectReason = freezed,Object? score = freezed,}) {
  return _then(MyVideo(
videoId: null == videoId ? _self.videoId : videoId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,likes: null == likes ? _self.likes : likes // ignore: cast_nullable_to_non_nullable
as int,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,posterUrl: freezed == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [MyVideo].
extension MyVideoPatterns on MyVideo {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyVideo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyVideo() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyVideo value)  $default,){
final _that = this;
switch (_that) {
case _MyVideo():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyVideo value)?  $default,){
final _that = this;
switch (_that) {
case _MyVideo() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String videoId,  String status,  int views,  int likes,  String? videoUrl,  String? posterUrl,  String? rejectReason,  double? score)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyVideo() when $default != null:
return $default(_that.videoId,_that.status,_that.views,_that.likes,_that.videoUrl,_that.posterUrl,_that.rejectReason,_that.score);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String videoId,  String status,  int views,  int likes,  String? videoUrl,  String? posterUrl,  String? rejectReason,  double? score)  $default,) {final _that = this;
switch (_that) {
case _MyVideo():
return $default(_that.videoId,_that.status,_that.views,_that.likes,_that.videoUrl,_that.posterUrl,_that.rejectReason,_that.score);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String videoId,  String status,  int views,  int likes,  String? videoUrl,  String? posterUrl,  String? rejectReason,  double? score)?  $default,) {final _that = this;
switch (_that) {
case _MyVideo() when $default != null:
return $default(_that.videoId,_that.status,_that.views,_that.likes,_that.videoUrl,_that.posterUrl,_that.rejectReason,_that.score);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MyVideo implements MyVideo {
  const _MyVideo({required this.videoId, required this.status, required this.views, required this.likes, this.videoUrl, this.posterUrl, this.rejectReason, this.score});
  factory _MyVideo.fromJson(Map<String, dynamic> json) => _$MyVideoFromJson(json);

@override final  String videoId;
@override final  String status;
@override final  int views;
@override final  int likes;
@override final  String? videoUrl;
@override final  String? posterUrl;
/// Why it was turned down: liveness, too_short, too_long, unreadable, expired, failed or review.
@override final  String? rejectReason;
/// 0 to 10. Null until enough people have watched.
@override final  double? score;

/// Create a copy of MyVideo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyVideoCopyWith<_MyVideo> get copyWith => __$MyVideoCopyWithImpl<_MyVideo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyVideo&&(identical(other.videoId, videoId) || other.videoId == videoId)&&(identical(other.status, status) || other.status == status)&&(identical(other.views, views) || other.views == views)&&(identical(other.likes, likes) || other.likes == likes)&&(identical(other.videoUrl, videoUrl) || other.videoUrl == videoUrl)&&(identical(other.posterUrl, posterUrl) || other.posterUrl == posterUrl)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.score, score) || other.score == score));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,videoId,status,views,likes,videoUrl,posterUrl,rejectReason,score);
}

@override
String toString() {
    return 'MyVideo(videoId: $videoId, status: $status, views: $views, likes: $likes, videoUrl: $videoUrl, posterUrl: $posterUrl, rejectReason: $rejectReason, score: $score)';
}


}

/// @nodoc
abstract mixin class _$MyVideoCopyWith<$Res> implements $MyVideoCopyWith<$Res> {
  factory _$MyVideoCopyWith(_MyVideo value, $Res Function(_MyVideo) _then) = __$MyVideoCopyWithImpl;
@override @useResult
$Res call({
 String videoId, String status, int views, int likes, String? videoUrl, String? posterUrl, String? rejectReason, double? score
});




}
/// @nodoc
class __$MyVideoCopyWithImpl<$Res>
    implements _$MyVideoCopyWith<$Res> {
  __$MyVideoCopyWithImpl(this._self, this._then);

  final _MyVideo _self;
  final $Res Function(_MyVideo) _then;

/// Create a copy of MyVideo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? videoId = null,Object? status = null,Object? views = null,Object? likes = null,Object? videoUrl = freezed,Object? posterUrl = freezed,Object? rejectReason = freezed,Object? score = freezed,}) {
  return _then(_MyVideo(
videoId: null == videoId ? _self.videoId : videoId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,views: null == views ? _self.views : views // ignore: cast_nullable_to_non_nullable
as int,likes: null == likes ? _self.likes : likes // ignore: cast_nullable_to_non_nullable
as int,videoUrl: freezed == videoUrl ? _self.videoUrl : videoUrl // ignore: cast_nullable_to_non_nullable
as String?,posterUrl: freezed == posterUrl ? _self.posterUrl : posterUrl // ignore: cast_nullable_to_non_nullable
as String?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,score: freezed == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}


/// @nodoc
mixin _$MyProfile {

 String get displayName; DateTime get birthdate; bool get isPremium; DateTime? get premiumUntil; String? get city; String? get job; String? get lookingFor; List<String> get interests;
/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyProfileCopyWith<MyProfile> get copyWith => _$MyProfileCopyWithImpl<MyProfile>(this as MyProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyProfile&&(identical(other.displayName, _this.displayName) || other.displayName == _this.displayName)&&(identical(other.birthdate, _this.birthdate) || other.birthdate == _this.birthdate)&&(identical(other.isPremium, _this.isPremium) || other.isPremium == _this.isPremium)&&(identical(other.premiumUntil, _this.premiumUntil) || other.premiumUntil == _this.premiumUntil)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.lookingFor, _this.lookingFor) || other.lookingFor == _this.lookingFor)&&const DeepCollectionEquality().equals(other.interests, _this.interests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MyProfile;
  return Object.hash(runtimeType,_this.displayName,_this.birthdate,_this.isPremium,_this.premiumUntil,_this.city,_this.job,_this.lookingFor,const DeepCollectionEquality().hash(_this.interests));
}

@override
String toString() {
  final _this = this as MyProfile;
  return 'MyProfile(displayName: ${_this.displayName}, birthdate: ${_this.birthdate}, isPremium: ${_this.isPremium}, premiumUntil: ${_this.premiumUntil}, city: ${_this.city}, job: ${_this.job}, lookingFor: ${_this.lookingFor}, interests: ${_this.interests})';
}


}

/// @nodoc
abstract mixin class $MyProfileCopyWith<$Res>  {
  factory $MyProfileCopyWith(MyProfile value, $Res Function(MyProfile) _then) = _$MyProfileCopyWithImpl;
@useResult
$Res call({
 String displayName, DateTime birthdate, bool isPremium, DateTime? premiumUntil, String? city, String? job, String? lookingFor, List<String> interests
});




}
/// @nodoc
class _$MyProfileCopyWithImpl<$Res>
    implements $MyProfileCopyWith<$Res> {
  _$MyProfileCopyWithImpl(this._self, this._then);

  final MyProfile _self;
  final $Res Function(MyProfile) _then;

/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? displayName = null,Object? birthdate = null,Object? isPremium = null,Object? premiumUntil = freezed,Object? city = freezed,Object? job = freezed,Object? lookingFor = freezed,Object? interests = null,}) {
  return _then(MyProfile(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,birthdate: null == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as DateTime,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,premiumUntil: freezed == premiumUntil ? _self.premiumUntil : premiumUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as String?,interests: null == interests ? _self.interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [MyProfile].
extension MyProfilePatterns on MyProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyProfile value)  $default,){
final _that = this;
switch (_that) {
case _MyProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyProfile value)?  $default,){
final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String displayName,  DateTime birthdate,  bool isPremium,  DateTime? premiumUntil,  String? city,  String? job,  String? lookingFor,  List<String> interests)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
return $default(_that.displayName,_that.birthdate,_that.isPremium,_that.premiumUntil,_that.city,_that.job,_that.lookingFor,_that.interests);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String displayName,  DateTime birthdate,  bool isPremium,  DateTime? premiumUntil,  String? city,  String? job,  String? lookingFor,  List<String> interests)  $default,) {final _that = this;
switch (_that) {
case _MyProfile():
return $default(_that.displayName,_that.birthdate,_that.isPremium,_that.premiumUntil,_that.city,_that.job,_that.lookingFor,_that.interests);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String displayName,  DateTime birthdate,  bool isPremium,  DateTime? premiumUntil,  String? city,  String? job,  String? lookingFor,  List<String> interests)?  $default,) {final _that = this;
switch (_that) {
case _MyProfile() when $default != null:
return $default(_that.displayName,_that.birthdate,_that.isPremium,_that.premiumUntil,_that.city,_that.job,_that.lookingFor,_that.interests);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MyProfile extends MyProfile {
  const _MyProfile({required this.displayName, required this.birthdate, required this.isPremium, this.premiumUntil, this.city, this.job, this.lookingFor,  List<String> interests = const []}): _interests = interests,super._();
  factory _MyProfile.fromJson(Map<String, dynamic> json) => _$MyProfileFromJson(json);

@override final  String displayName;
@override final  DateTime birthdate;
@override final  bool isPremium;
@override final  DateTime? premiumUntil;
@override final  String? city;
@override final  String? job;
@override final  String? lookingFor;
 final  List<String> _interests;
@override@JsonKey() List<String> get interests {
  if (_interests is EqualUnmodifiableListView) return _interests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_interests);
}


/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyProfileCopyWith<_MyProfile> get copyWith => __$MyProfileCopyWithImpl<_MyProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyProfile&&(identical(other.displayName, displayName) || other.displayName == displayName)&&(identical(other.birthdate, birthdate) || other.birthdate == birthdate)&&(identical(other.isPremium, isPremium) || other.isPremium == isPremium)&&(identical(other.premiumUntil, premiumUntil) || other.premiumUntil == premiumUntil)&&(identical(other.city, city) || other.city == city)&&(identical(other.job, job) || other.job == job)&&(identical(other.lookingFor, lookingFor) || other.lookingFor == lookingFor)&&const DeepCollectionEquality().equals(other.interests, _interests));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,displayName,birthdate,isPremium,premiumUntil,city,job,lookingFor,const DeepCollectionEquality().hash(_interests));
}

@override
String toString() {
    return 'MyProfile(displayName: $displayName, birthdate: $birthdate, isPremium: $isPremium, premiumUntil: $premiumUntil, city: $city, job: $job, lookingFor: $lookingFor, interests: $interests)';
}


}

/// @nodoc
abstract mixin class _$MyProfileCopyWith<$Res> implements $MyProfileCopyWith<$Res> {
  factory _$MyProfileCopyWith(_MyProfile value, $Res Function(_MyProfile) _then) = __$MyProfileCopyWithImpl;
@override @useResult
$Res call({
 String displayName, DateTime birthdate, bool isPremium, DateTime? premiumUntil, String? city, String? job, String? lookingFor, List<String> interests
});




}
/// @nodoc
class __$MyProfileCopyWithImpl<$Res>
    implements _$MyProfileCopyWith<$Res> {
  __$MyProfileCopyWithImpl(this._self, this._then);

  final _MyProfile _self;
  final $Res Function(_MyProfile) _then;

/// Create a copy of MyProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? displayName = null,Object? birthdate = null,Object? isPremium = null,Object? premiumUntil = freezed,Object? city = freezed,Object? job = freezed,Object? lookingFor = freezed,Object? interests = null,}) {
  return _then(_MyProfile(
displayName: null == displayName ? _self.displayName : displayName // ignore: cast_nullable_to_non_nullable
as String,birthdate: null == birthdate ? _self.birthdate : birthdate // ignore: cast_nullable_to_non_nullable
as DateTime,isPremium: null == isPremium ? _self.isPremium : isPremium // ignore: cast_nullable_to_non_nullable
as bool,premiumUntil: freezed == premiumUntil ? _self.premiumUntil : premiumUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as String?,lookingFor: freezed == lookingFor ? _self.lookingFor : lookingFor // ignore: cast_nullable_to_non_nullable
as String?,interests: null == interests ? _self._interests : interests // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
