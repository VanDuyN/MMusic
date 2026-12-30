// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'song.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Song {

@JsonKey(name: '_id', fromJson: readId) String get id;@JsonKey(fromJson: readString) String get name;/// Path or URL of the audio file.
@JsonKey(name: 'song', fromJson: readString) String get audio;@JsonKey(fromJson: readString) String get image;@JsonKey(name: 'lirics', fromJson: readString) String get lyrics;/// The lyrics as an LRC text, with the time of each line. Often empty.
@JsonKey(fromJson: readString) String get syncedLyrics;@JsonKey(name: 'idAtrist', fromJson: readStringList) List<String> get artistIds;@JsonKey(name: 'idCastegory', fromJson: readStringList) List<String> get categoryIds;/// Display name of all artists, for example "An, Bình". Not part of the API
/// response; filled in by the catalogue repository.
@JsonKey(includeFromJson: false) String get artistName;
/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SongCopyWith<Song> get copyWith => _$SongCopyWithImpl<Song>(this as Song, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Song;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Song&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.audio, _this.audio) || other.audio == _this.audio)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.lyrics, _this.lyrics) || other.lyrics == _this.lyrics)&&(identical(other.syncedLyrics, _this.syncedLyrics) || other.syncedLyrics == _this.syncedLyrics)&&const DeepCollectionEquality().equals(other.artistIds, _this.artistIds)&&const DeepCollectionEquality().equals(other.categoryIds, _this.categoryIds)&&(identical(other.artistName, _this.artistName) || other.artistName == _this.artistName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Song;
  return Object.hash(runtimeType,_this.id,_this.name,_this.audio,_this.image,_this.lyrics,_this.syncedLyrics,const DeepCollectionEquality().hash(_this.artistIds),const DeepCollectionEquality().hash(_this.categoryIds),_this.artistName);
}

@override
String toString() {
  final _this = this as Song;
  return 'Song(id: ${_this.id}, name: ${_this.name}, audio: ${_this.audio}, image: ${_this.image}, lyrics: ${_this.lyrics}, syncedLyrics: ${_this.syncedLyrics}, artistIds: ${_this.artistIds}, categoryIds: ${_this.categoryIds}, artistName: ${_this.artistName})';
}


}

/// @nodoc
abstract mixin class $SongCopyWith<$Res>  {
  factory $SongCopyWith(Song value, $Res Function(Song) _then) = _$SongCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: '_id', fromJson: readId) String id,@JsonKey(fromJson: readString) String name,@JsonKey(name: 'song', fromJson: readString) String audio,@JsonKey(fromJson: readString) String image,@JsonKey(name: 'lirics', fromJson: readString) String lyrics,@JsonKey(fromJson: readString) String syncedLyrics,@JsonKey(name: 'idAtrist', fromJson: readStringList) List<String> artistIds,@JsonKey(name: 'idCastegory', fromJson: readStringList) List<String> categoryIds,@JsonKey(includeFromJson: false) String artistName
});




}
/// @nodoc
class _$SongCopyWithImpl<$Res>
    implements $SongCopyWith<$Res> {
  _$SongCopyWithImpl(this._self, this._then);

  final Song _self;
  final $Res Function(Song) _then;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? audio = null,Object? image = null,Object? lyrics = null,Object? syncedLyrics = null,Object? artistIds = null,Object? categoryIds = null,Object? artistName = null,}) {
  return _then(Song(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,audio: null == audio ? _self.audio : audio // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,lyrics: null == lyrics ? _self.lyrics : lyrics // ignore: cast_nullable_to_non_nullable
as String,syncedLyrics: null == syncedLyrics ? _self.syncedLyrics : syncedLyrics // ignore: cast_nullable_to_non_nullable
as String,artistIds: null == artistIds ? _self.artistIds : artistIds // ignore: cast_nullable_to_non_nullable
as List<String>,categoryIds: null == categoryIds ? _self.categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Song].
extension SongPatterns on Song {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Song value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Song() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Song value)  $default,){
final _that = this;
switch (_that) {
case _Song():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Song value)?  $default,){
final _that = this;
switch (_that) {
case _Song() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(name: 'song', fromJson: readString)  String audio, @JsonKey(fromJson: readString)  String image, @JsonKey(name: 'lirics', fromJson: readString)  String lyrics, @JsonKey(fromJson: readString)  String syncedLyrics, @JsonKey(name: 'idAtrist', fromJson: readStringList)  List<String> artistIds, @JsonKey(name: 'idCastegory', fromJson: readStringList)  List<String> categoryIds, @JsonKey(includeFromJson: false)  String artistName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Song() when $default != null:
return $default(_that.id,_that.name,_that.audio,_that.image,_that.lyrics,_that.syncedLyrics,_that.artistIds,_that.categoryIds,_that.artistName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(name: 'song', fromJson: readString)  String audio, @JsonKey(fromJson: readString)  String image, @JsonKey(name: 'lirics', fromJson: readString)  String lyrics, @JsonKey(fromJson: readString)  String syncedLyrics, @JsonKey(name: 'idAtrist', fromJson: readStringList)  List<String> artistIds, @JsonKey(name: 'idCastegory', fromJson: readStringList)  List<String> categoryIds, @JsonKey(includeFromJson: false)  String artistName)  $default,) {final _that = this;
switch (_that) {
case _Song():
return $default(_that.id,_that.name,_that.audio,_that.image,_that.lyrics,_that.syncedLyrics,_that.artistIds,_that.categoryIds,_that.artistName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(name: 'song', fromJson: readString)  String audio, @JsonKey(fromJson: readString)  String image, @JsonKey(name: 'lirics', fromJson: readString)  String lyrics, @JsonKey(fromJson: readString)  String syncedLyrics, @JsonKey(name: 'idAtrist', fromJson: readStringList)  List<String> artistIds, @JsonKey(name: 'idCastegory', fromJson: readStringList)  List<String> categoryIds, @JsonKey(includeFromJson: false)  String artistName)?  $default,) {final _that = this;
switch (_that) {
case _Song() when $default != null:
return $default(_that.id,_that.name,_that.audio,_that.image,_that.lyrics,_that.syncedLyrics,_that.artistIds,_that.categoryIds,_that.artistName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _Song implements Song {
  const _Song({@JsonKey(name: '_id', fromJson: readId) required this.id, @JsonKey(fromJson: readString) required this.name, @JsonKey(name: 'song', fromJson: readString) required this.audio, @JsonKey(fromJson: readString) this.image = '', @JsonKey(name: 'lirics', fromJson: readString) this.lyrics = '', @JsonKey(fromJson: readString) this.syncedLyrics = '', @JsonKey(name: 'idAtrist', fromJson: readStringList)  List<String> artistIds = const <String>[], @JsonKey(name: 'idCastegory', fromJson: readStringList)  List<String> categoryIds = const <String>[], @JsonKey(includeFromJson: false) this.artistName = ''}): _artistIds = artistIds,_categoryIds = categoryIds;
  factory _Song.fromJson(Map<String, dynamic> json) => _$SongFromJson(json);

@override@JsonKey(name: '_id', fromJson: readId) final  String id;
@override@JsonKey(fromJson: readString) final  String name;
/// Path or URL of the audio file.
@override@JsonKey(name: 'song', fromJson: readString) final  String audio;
@override@JsonKey(fromJson: readString) final  String image;
@override@JsonKey(name: 'lirics', fromJson: readString) final  String lyrics;
/// The lyrics as an LRC text, with the time of each line. Often empty.
@override@JsonKey(fromJson: readString) final  String syncedLyrics;
 final  List<String> _artistIds;
@override@JsonKey(name: 'idAtrist', fromJson: readStringList) List<String> get artistIds {
  if (_artistIds is EqualUnmodifiableListView) return _artistIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_artistIds);
}

 final  List<String> _categoryIds;
@override@JsonKey(name: 'idCastegory', fromJson: readStringList) List<String> get categoryIds {
  if (_categoryIds is EqualUnmodifiableListView) return _categoryIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categoryIds);
}

/// Display name of all artists, for example "An, Bình". Not part of the API
/// response; filled in by the catalogue repository.
@override@JsonKey(includeFromJson: false) final  String artistName;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SongCopyWith<_Song> get copyWith => __$SongCopyWithImpl<_Song>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Song&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.audio, audio) || other.audio == audio)&&(identical(other.image, image) || other.image == image)&&(identical(other.lyrics, lyrics) || other.lyrics == lyrics)&&(identical(other.syncedLyrics, syncedLyrics) || other.syncedLyrics == syncedLyrics)&&const DeepCollectionEquality().equals(other.artistIds, _artistIds)&&const DeepCollectionEquality().equals(other.categoryIds, _categoryIds)&&(identical(other.artistName, artistName) || other.artistName == artistName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,audio,image,lyrics,syncedLyrics,const DeepCollectionEquality().hash(_artistIds),const DeepCollectionEquality().hash(_categoryIds),artistName);
}

@override
String toString() {
    return 'Song(id: $id, name: $name, audio: $audio, image: $image, lyrics: $lyrics, syncedLyrics: $syncedLyrics, artistIds: $artistIds, categoryIds: $categoryIds, artistName: $artistName)';
}


}

/// @nodoc
abstract mixin class _$SongCopyWith<$Res> implements $SongCopyWith<$Res> {
  factory _$SongCopyWith(_Song value, $Res Function(_Song) _then) = __$SongCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: '_id', fromJson: readId) String id,@JsonKey(fromJson: readString) String name,@JsonKey(name: 'song', fromJson: readString) String audio,@JsonKey(fromJson: readString) String image,@JsonKey(name: 'lirics', fromJson: readString) String lyrics,@JsonKey(fromJson: readString) String syncedLyrics,@JsonKey(name: 'idAtrist', fromJson: readStringList) List<String> artistIds,@JsonKey(name: 'idCastegory', fromJson: readStringList) List<String> categoryIds,@JsonKey(includeFromJson: false) String artistName
});




}
/// @nodoc
class __$SongCopyWithImpl<$Res>
    implements _$SongCopyWith<$Res> {
  __$SongCopyWithImpl(this._self, this._then);

  final _Song _self;
  final $Res Function(_Song) _then;

/// Create a copy of Song
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? audio = null,Object? image = null,Object? lyrics = null,Object? syncedLyrics = null,Object? artistIds = null,Object? categoryIds = null,Object? artistName = null,}) {
  return _then(_Song(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,audio: null == audio ? _self.audio : audio // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,lyrics: null == lyrics ? _self.lyrics : lyrics // ignore: cast_nullable_to_non_nullable
as String,syncedLyrics: null == syncedLyrics ? _self.syncedLyrics : syncedLyrics // ignore: cast_nullable_to_non_nullable
as String,artistIds: null == artistIds ? _self._artistIds : artistIds // ignore: cast_nullable_to_non_nullable
as List<String>,categoryIds: null == categoryIds ? _self._categoryIds : categoryIds // ignore: cast_nullable_to_non_nullable
as List<String>,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
