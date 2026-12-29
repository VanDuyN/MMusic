// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'album.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Album {

@JsonKey(name: '_id', fromJson: readId) String get id;@JsonKey(fromJson: readString) String get name;@JsonKey(fromJson: readString) String get title;@JsonKey(fromJson: readString) String get image;@JsonKey(name: 'idAtrist', fromJson: readString) String get artistId;@JsonKey(name: 'song', fromJson: readStringList) List<String> get songIds;/// How often its songs were listened to, by everyone.
@JsonKey(fromJson: readCount) int get plays;/// Not part of the API response; filled in by the catalogue repository.
@JsonKey(includeFromJson: false) String get artistName;
/// Create a copy of Album
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlbumCopyWith<Album> get copyWith => _$AlbumCopyWithImpl<Album>(this as Album, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Album;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Album&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.image, _this.image) || other.image == _this.image)&&(identical(other.artistId, _this.artistId) || other.artistId == _this.artistId)&&const DeepCollectionEquality().equals(other.songIds, _this.songIds)&&(identical(other.plays, _this.plays) || other.plays == _this.plays)&&(identical(other.artistName, _this.artistName) || other.artistName == _this.artistName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Album;
  return Object.hash(runtimeType,_this.id,_this.name,_this.title,_this.image,_this.artistId,const DeepCollectionEquality().hash(_this.songIds),_this.plays,_this.artistName);
}

@override
String toString() {
  final _this = this as Album;
  return 'Album(id: ${_this.id}, name: ${_this.name}, title: ${_this.title}, image: ${_this.image}, artistId: ${_this.artistId}, songIds: ${_this.songIds}, plays: ${_this.plays}, artistName: ${_this.artistName})';
}


}

/// @nodoc
abstract mixin class $AlbumCopyWith<$Res>  {
  factory $AlbumCopyWith(Album value, $Res Function(Album) _then) = _$AlbumCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: '_id', fromJson: readId) String id,@JsonKey(fromJson: readString) String name,@JsonKey(fromJson: readString) String title,@JsonKey(fromJson: readString) String image,@JsonKey(name: 'idAtrist', fromJson: readString) String artistId,@JsonKey(name: 'song', fromJson: readStringList) List<String> songIds,@JsonKey(fromJson: readCount) int plays,@JsonKey(includeFromJson: false) String artistName
});




}
/// @nodoc
class _$AlbumCopyWithImpl<$Res>
    implements $AlbumCopyWith<$Res> {
  _$AlbumCopyWithImpl(this._self, this._then);

  final Album _self;
  final $Res Function(Album) _then;

/// Create a copy of Album
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? title = null,Object? image = null,Object? artistId = null,Object? songIds = null,Object? plays = null,Object? artistName = null,}) {
  return _then(Album(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,artistId: null == artistId ? _self.artistId : artistId // ignore: cast_nullable_to_non_nullable
as String,songIds: null == songIds ? _self.songIds : songIds // ignore: cast_nullable_to_non_nullable
as List<String>,plays: null == plays ? _self.plays : plays // ignore: cast_nullable_to_non_nullable
as int,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Album].
extension AlbumPatterns on Album {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Album value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Album() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Album value)  $default,){
final _that = this;
switch (_that) {
case _Album():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Album value)?  $default,){
final _that = this;
switch (_that) {
case _Album() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(fromJson: readString)  String title, @JsonKey(fromJson: readString)  String image, @JsonKey(name: 'idAtrist', fromJson: readString)  String artistId, @JsonKey(name: 'song', fromJson: readStringList)  List<String> songIds, @JsonKey(fromJson: readCount)  int plays, @JsonKey(includeFromJson: false)  String artistName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Album() when $default != null:
return $default(_that.id,_that.name,_that.title,_that.image,_that.artistId,_that.songIds,_that.plays,_that.artistName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(fromJson: readString)  String title, @JsonKey(fromJson: readString)  String image, @JsonKey(name: 'idAtrist', fromJson: readString)  String artistId, @JsonKey(name: 'song', fromJson: readStringList)  List<String> songIds, @JsonKey(fromJson: readCount)  int plays, @JsonKey(includeFromJson: false)  String artistName)  $default,) {final _that = this;
switch (_that) {
case _Album():
return $default(_that.id,_that.name,_that.title,_that.image,_that.artistId,_that.songIds,_that.plays,_that.artistName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(fromJson: readString)  String title, @JsonKey(fromJson: readString)  String image, @JsonKey(name: 'idAtrist', fromJson: readString)  String artistId, @JsonKey(name: 'song', fromJson: readStringList)  List<String> songIds, @JsonKey(fromJson: readCount)  int plays, @JsonKey(includeFromJson: false)  String artistName)?  $default,) {final _that = this;
switch (_that) {
case _Album() when $default != null:
return $default(_that.id,_that.name,_that.title,_that.image,_that.artistId,_that.songIds,_that.plays,_that.artistName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _Album implements Album {
  const _Album({@JsonKey(name: '_id', fromJson: readId) required this.id, @JsonKey(fromJson: readString) required this.name, @JsonKey(fromJson: readString) this.title = '', @JsonKey(fromJson: readString) this.image = '', @JsonKey(name: 'idAtrist', fromJson: readString) this.artistId = '', @JsonKey(name: 'song', fromJson: readStringList)  List<String> songIds = const <String>[], @JsonKey(fromJson: readCount) this.plays = 0, @JsonKey(includeFromJson: false) this.artistName = ''}): _songIds = songIds;
  factory _Album.fromJson(Map<String, dynamic> json) => _$AlbumFromJson(json);

@override@JsonKey(name: '_id', fromJson: readId) final  String id;
@override@JsonKey(fromJson: readString) final  String name;
@override@JsonKey(fromJson: readString) final  String title;
@override@JsonKey(fromJson: readString) final  String image;
@override@JsonKey(name: 'idAtrist', fromJson: readString) final  String artistId;
 final  List<String> _songIds;
@override@JsonKey(name: 'song', fromJson: readStringList) List<String> get songIds {
  if (_songIds is EqualUnmodifiableListView) return _songIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_songIds);
}

/// How often its songs were listened to, by everyone.
@override@JsonKey(fromJson: readCount) final  int plays;
/// Not part of the API response; filled in by the catalogue repository.
@override@JsonKey(includeFromJson: false) final  String artistName;

/// Create a copy of Album
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlbumCopyWith<_Album> get copyWith => __$AlbumCopyWithImpl<_Album>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Album&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.title, title) || other.title == title)&&(identical(other.image, image) || other.image == image)&&(identical(other.artistId, artistId) || other.artistId == artistId)&&const DeepCollectionEquality().equals(other.songIds, _songIds)&&(identical(other.plays, plays) || other.plays == plays)&&(identical(other.artistName, artistName) || other.artistName == artistName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,title,image,artistId,const DeepCollectionEquality().hash(_songIds),plays,artistName);
}

@override
String toString() {
    return 'Album(id: $id, name: $name, title: $title, image: $image, artistId: $artistId, songIds: $songIds, plays: $plays, artistName: $artistName)';
}


}

/// @nodoc
abstract mixin class _$AlbumCopyWith<$Res> implements $AlbumCopyWith<$Res> {
  factory _$AlbumCopyWith(_Album value, $Res Function(_Album) _then) = __$AlbumCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: '_id', fromJson: readId) String id,@JsonKey(fromJson: readString) String name,@JsonKey(fromJson: readString) String title,@JsonKey(fromJson: readString) String image,@JsonKey(name: 'idAtrist', fromJson: readString) String artistId,@JsonKey(name: 'song', fromJson: readStringList) List<String> songIds,@JsonKey(fromJson: readCount) int plays,@JsonKey(includeFromJson: false) String artistName
});




}
/// @nodoc
class __$AlbumCopyWithImpl<$Res>
    implements _$AlbumCopyWith<$Res> {
  __$AlbumCopyWithImpl(this._self, this._then);

  final _Album _self;
  final $Res Function(_Album) _then;

/// Create a copy of Album
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? title = null,Object? image = null,Object? artistId = null,Object? songIds = null,Object? plays = null,Object? artistName = null,}) {
  return _then(_Album(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,artistId: null == artistId ? _self.artistId : artistId // ignore: cast_nullable_to_non_nullable
as String,songIds: null == songIds ? _self._songIds : songIds // ignore: cast_nullable_to_non_nullable
as List<String>,plays: null == plays ? _self.plays : plays // ignore: cast_nullable_to_non_nullable
as int,artistName: null == artistName ? _self.artistName : artistName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
