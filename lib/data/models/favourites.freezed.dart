// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'favourites.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Favourites {

/// Song ids, newest first.
 List<String> get ids; bool get isLoading;/// Whether [ids] is the whole list. Before that it holds only what was
/// marked in the meantime.
 bool get isLoaded;/// Why the last load failed; null after a success.
 Object? get error;
/// Create a copy of Favourites
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FavouritesCopyWith<Favourites> get copyWith => _$FavouritesCopyWithImpl<Favourites>(this as Favourites, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Favourites;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Favourites&&const DeepCollectionEquality().equals(other.ids, _this.ids)&&(identical(other.isLoading, _this.isLoading) || other.isLoading == _this.isLoading)&&(identical(other.isLoaded, _this.isLoaded) || other.isLoaded == _this.isLoaded)&&const DeepCollectionEquality().equals(other.error, _this.error));
}


@override
int get hashCode {
  final _this = this as Favourites;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.ids),_this.isLoading,_this.isLoaded,const DeepCollectionEquality().hash(_this.error));
}

@override
String toString() {
  final _this = this as Favourites;
  return 'Favourites(ids: ${_this.ids}, isLoading: ${_this.isLoading}, isLoaded: ${_this.isLoaded}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $FavouritesCopyWith<$Res>  {
  factory $FavouritesCopyWith(Favourites value, $Res Function(Favourites) _then) = _$FavouritesCopyWithImpl;
@useResult
$Res call({
 List<String> ids, bool isLoading, bool isLoaded, Object? error
});




}
/// @nodoc
class _$FavouritesCopyWithImpl<$Res>
    implements $FavouritesCopyWith<$Res> {
  _$FavouritesCopyWithImpl(this._self, this._then);

  final Favourites _self;
  final $Res Function(Favourites) _then;

/// Create a copy of Favourites
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ids = null,Object? isLoading = null,Object? isLoaded = null,Object? error = freezed,}) {
  return _then(Favourites(
ids: null == ids ? _self.ids : ids // ignore: cast_nullable_to_non_nullable
as List<String>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoaded: null == isLoaded ? _self.isLoaded : isLoaded // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error ,
  ));
}

}


/// Adds pattern-matching-related methods to [Favourites].
extension FavouritesPatterns on Favourites {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Favourites value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Favourites() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Favourites value)  $default,){
final _that = this;
switch (_that) {
case _Favourites():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Favourites value)?  $default,){
final _that = this;
switch (_that) {
case _Favourites() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> ids,  bool isLoading,  bool isLoaded,  Object? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Favourites() when $default != null:
return $default(_that.ids,_that.isLoading,_that.isLoaded,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> ids,  bool isLoading,  bool isLoaded,  Object? error)  $default,) {final _that = this;
switch (_that) {
case _Favourites():
return $default(_that.ids,_that.isLoading,_that.isLoaded,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> ids,  bool isLoading,  bool isLoaded,  Object? error)?  $default,) {final _that = this;
switch (_that) {
case _Favourites() when $default != null:
return $default(_that.ids,_that.isLoading,_that.isLoaded,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _Favourites extends Favourites {
  const _Favourites({ List<String> ids = const <String>[], this.isLoading = false, this.isLoaded = false, this.error}): _ids = ids,super._();
  

/// Song ids, newest first.
 final  List<String> _ids;
/// Song ids, newest first.
@override@JsonKey() List<String> get ids {
  if (_ids is EqualUnmodifiableListView) return _ids;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ids);
}

@override@JsonKey() final  bool isLoading;
/// Whether [ids] is the whole list. Before that it holds only what was
/// marked in the meantime.
@override@JsonKey() final  bool isLoaded;
/// Why the last load failed; null after a success.
@override final  Object? error;

/// Create a copy of Favourites
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FavouritesCopyWith<_Favourites> get copyWith => __$FavouritesCopyWithImpl<_Favourites>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Favourites&&const DeepCollectionEquality().equals(other.ids, _ids)&&(identical(other.isLoading, isLoading) || other.isLoading == isLoading)&&(identical(other.isLoaded, isLoaded) || other.isLoaded == isLoaded)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_ids),isLoading,isLoaded,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'Favourites(ids: $ids, isLoading: $isLoading, isLoaded: $isLoaded, error: $error)';
}


}

/// @nodoc
abstract mixin class _$FavouritesCopyWith<$Res> implements $FavouritesCopyWith<$Res> {
  factory _$FavouritesCopyWith(_Favourites value, $Res Function(_Favourites) _then) = __$FavouritesCopyWithImpl;
@override @useResult
$Res call({
 List<String> ids, bool isLoading, bool isLoaded, Object? error
});




}
/// @nodoc
class __$FavouritesCopyWithImpl<$Res>
    implements _$FavouritesCopyWith<$Res> {
  __$FavouritesCopyWithImpl(this._self, this._then);

  final _Favourites _self;
  final $Res Function(_Favourites) _then;

/// Create a copy of Favourites
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ids = null,Object? isLoading = null,Object? isLoaded = null,Object? error = freezed,}) {
  return _then(_Favourites(
ids: null == ids ? _self._ids : ids // ignore: cast_nullable_to_non_nullable
as List<String>,isLoading: null == isLoading ? _self.isLoading : isLoading // ignore: cast_nullable_to_non_nullable
as bool,isLoaded: null == isLoaded ? _self.isLoaded : isLoaded // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error ,
  ));
}


}

// dart format on
