// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'music_category.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$MusicCategory {

@JsonKey(name: '_id', fromJson: readId) String get id;@JsonKey(fromJson: readString) String get name;@JsonKey(fromJson: readString) String get title;@JsonKey(fromJson: readString) String get image;
/// Create a copy of MusicCategory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MusicCategoryCopyWith<MusicCategory> get copyWith => _$MusicCategoryCopyWithImpl<MusicCategory>(this as MusicCategory, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MusicCategory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MusicCategory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.image, _this.image) || other.image == _this.image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as MusicCategory;
  return Object.hash(runtimeType,_this.id,_this.name,_this.title,_this.image);
}

@override
String toString() {
  final _this = this as MusicCategory;
  return 'MusicCategory(id: ${_this.id}, name: ${_this.name}, title: ${_this.title}, image: ${_this.image})';
}


}

/// @nodoc
abstract mixin class $MusicCategoryCopyWith<$Res>  {
  factory $MusicCategoryCopyWith(MusicCategory value, $Res Function(MusicCategory) _then) = _$MusicCategoryCopyWithImpl;
@useResult
$Res call({
@JsonKey(name: '_id', fromJson: readId) String id,@JsonKey(fromJson: readString) String name,@JsonKey(fromJson: readString) String title,@JsonKey(fromJson: readString) String image
});




}
/// @nodoc
class _$MusicCategoryCopyWithImpl<$Res>
    implements $MusicCategoryCopyWith<$Res> {
  _$MusicCategoryCopyWithImpl(this._self, this._then);

  final MusicCategory _self;
  final $Res Function(MusicCategory) _then;

/// Create a copy of MusicCategory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? title = null,Object? image = null,}) {
  return _then(MusicCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [MusicCategory].
extension MusicCategoryPatterns on MusicCategory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MusicCategory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MusicCategory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MusicCategory value)  $default,){
final _that = this;
switch (_that) {
case _MusicCategory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MusicCategory value)?  $default,){
final _that = this;
switch (_that) {
case _MusicCategory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(fromJson: readString)  String title, @JsonKey(fromJson: readString)  String image)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MusicCategory() when $default != null:
return $default(_that.id,_that.name,_that.title,_that.image);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(fromJson: readString)  String title, @JsonKey(fromJson: readString)  String image)  $default,) {final _that = this;
switch (_that) {
case _MusicCategory():
return $default(_that.id,_that.name,_that.title,_that.image);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(name: '_id', fromJson: readId)  String id, @JsonKey(fromJson: readString)  String name, @JsonKey(fromJson: readString)  String title, @JsonKey(fromJson: readString)  String image)?  $default,) {final _that = this;
switch (_that) {
case _MusicCategory() when $default != null:
return $default(_that.id,_that.name,_that.title,_that.image);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable(createToJson: false)

class _MusicCategory implements MusicCategory {
  const _MusicCategory({@JsonKey(name: '_id', fromJson: readId) required this.id, @JsonKey(fromJson: readString) required this.name, @JsonKey(fromJson: readString) this.title = '', @JsonKey(fromJson: readString) this.image = ''});
  factory _MusicCategory.fromJson(Map<String, dynamic> json) => _$MusicCategoryFromJson(json);

@override@JsonKey(name: '_id', fromJson: readId) final  String id;
@override@JsonKey(fromJson: readString) final  String name;
@override@JsonKey(fromJson: readString) final  String title;
@override@JsonKey(fromJson: readString) final  String image;

/// Create a copy of MusicCategory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MusicCategoryCopyWith<_MusicCategory> get copyWith => __$MusicCategoryCopyWithImpl<_MusicCategory>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MusicCategory&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.title, title) || other.title == title)&&(identical(other.image, image) || other.image == image));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,title,image);
}

@override
String toString() {
    return 'MusicCategory(id: $id, name: $name, title: $title, image: $image)';
}


}

/// @nodoc
abstract mixin class _$MusicCategoryCopyWith<$Res> implements $MusicCategoryCopyWith<$Res> {
  factory _$MusicCategoryCopyWith(_MusicCategory value, $Res Function(_MusicCategory) _then) = __$MusicCategoryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(name: '_id', fromJson: readId) String id,@JsonKey(fromJson: readString) String name,@JsonKey(fromJson: readString) String title,@JsonKey(fromJson: readString) String image
});




}
/// @nodoc
class __$MusicCategoryCopyWithImpl<$Res>
    implements _$MusicCategoryCopyWith<$Res> {
  __$MusicCategoryCopyWithImpl(this._self, this._then);

  final _MusicCategory _self;
  final $Res Function(_MusicCategory) _then;

/// Create a copy of MusicCategory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? title = null,Object? image = null,}) {
  return _then(_MusicCategory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
