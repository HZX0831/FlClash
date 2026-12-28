// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../profile_enhancement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ChainHop {

 ChainHopKind get kind; String get name;
/// Create a copy of ChainHop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChainHopCopyWith<ChainHop> get copyWith => _$ChainHopCopyWithImpl<ChainHop>(this as ChainHop, _$identity);

  /// Serializes this ChainHop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChainHop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChainHop&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.name, _this.name) || other.name == _this.name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChainHop;
  return Object.hash(runtimeType,_this.kind,_this.name);
}

@override
String toString() {
  final _this = this as ChainHop;
  return 'ChainHop(kind: ${_this.kind}, name: ${_this.name})';
}


}

/// @nodoc
abstract mixin class $ChainHopCopyWith<$Res>  {
  factory $ChainHopCopyWith(ChainHop value, $Res Function(ChainHop) _then) = _$ChainHopCopyWithImpl;
@useResult
$Res call({
 ChainHopKind kind, String name
});




}
/// @nodoc
class _$ChainHopCopyWithImpl<$Res>
    implements $ChainHopCopyWith<$Res> {
  _$ChainHopCopyWithImpl(this._self, this._then);

  final ChainHop _self;
  final $Res Function(ChainHop) _then;

/// Create a copy of ChainHop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? name = null,}) {
  return _then(ChainHop(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChainHopKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChainHop].
extension ChainHopPatterns on ChainHop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChainHop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChainHop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChainHop value)  $default,){
final _that = this;
switch (_that) {
case _ChainHop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChainHop value)?  $default,){
final _that = this;
switch (_that) {
case _ChainHop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ChainHopKind kind,  String name)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChainHop() when $default != null:
return $default(_that.kind,_that.name);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ChainHopKind kind,  String name)  $default,) {final _that = this;
switch (_that) {
case _ChainHop():
return $default(_that.kind,_that.name);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ChainHopKind kind,  String name)?  $default,) {final _that = this;
switch (_that) {
case _ChainHop() when $default != null:
return $default(_that.kind,_that.name);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChainHop implements ChainHop {
  const _ChainHop({required this.kind, required this.name});
  factory _ChainHop.fromJson(Map<String, dynamic> json) => _$ChainHopFromJson(json);

@override final  ChainHopKind kind;
@override final  String name;

/// Create a copy of ChainHop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChainHopCopyWith<_ChainHop> get copyWith => __$ChainHopCopyWithImpl<_ChainHop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChainHopToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChainHop&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.name, name) || other.name == name));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,name);
}

@override
String toString() {
    return 'ChainHop(kind: $kind, name: $name)';
}


}

/// @nodoc
abstract mixin class _$ChainHopCopyWith<$Res> implements $ChainHopCopyWith<$Res> {
  factory _$ChainHopCopyWith(_ChainHop value, $Res Function(_ChainHop) _then) = __$ChainHopCopyWithImpl;
@override @useResult
$Res call({
 ChainHopKind kind, String name
});




}
/// @nodoc
class __$ChainHopCopyWithImpl<$Res>
    implements _$ChainHopCopyWith<$Res> {
  __$ChainHopCopyWithImpl(this._self, this._then);

  final _ChainHop _self;
  final $Res Function(_ChainHop) _then;

/// Create a copy of ChainHop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? name = null,}) {
  return _then(_ChainHop(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as ChainHopKind,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ExtraProxyEntry {

 String get id; Map<String, dynamic> get definition; List<String> get attachGroups;
/// Create a copy of ExtraProxyEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExtraProxyEntryCopyWith<ExtraProxyEntry> get copyWith => _$ExtraProxyEntryCopyWithImpl<ExtraProxyEntry>(this as ExtraProxyEntry, _$identity);

  /// Serializes this ExtraProxyEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExtraProxyEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExtraProxyEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&const DeepCollectionEquality().equals(other.definition, _this.definition)&&const DeepCollectionEquality().equals(other.attachGroups, _this.attachGroups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExtraProxyEntry;
  return Object.hash(runtimeType,_this.id,const DeepCollectionEquality().hash(_this.definition),const DeepCollectionEquality().hash(_this.attachGroups));
}

@override
String toString() {
  final _this = this as ExtraProxyEntry;
  return 'ExtraProxyEntry(id: ${_this.id}, definition: ${_this.definition}, attachGroups: ${_this.attachGroups})';
}


}

/// @nodoc
abstract mixin class $ExtraProxyEntryCopyWith<$Res>  {
  factory $ExtraProxyEntryCopyWith(ExtraProxyEntry value, $Res Function(ExtraProxyEntry) _then) = _$ExtraProxyEntryCopyWithImpl;
@useResult
$Res call({
 String id, Map<String, dynamic> definition, List<String> attachGroups
});




}
/// @nodoc
class _$ExtraProxyEntryCopyWithImpl<$Res>
    implements $ExtraProxyEntryCopyWith<$Res> {
  _$ExtraProxyEntryCopyWithImpl(this._self, this._then);

  final ExtraProxyEntry _self;
  final $Res Function(ExtraProxyEntry) _then;

/// Create a copy of ExtraProxyEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? definition = null,Object? attachGroups = null,}) {
  return _then(ExtraProxyEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self.definition : definition // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,attachGroups: null == attachGroups ? _self.attachGroups : attachGroups // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ExtraProxyEntry].
extension ExtraProxyEntryPatterns on ExtraProxyEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExtraProxyEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExtraProxyEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExtraProxyEntry value)  $default,){
final _that = this;
switch (_that) {
case _ExtraProxyEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExtraProxyEntry value)?  $default,){
final _that = this;
switch (_that) {
case _ExtraProxyEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Map<String, dynamic> definition,  List<String> attachGroups)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExtraProxyEntry() when $default != null:
return $default(_that.id,_that.definition,_that.attachGroups);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Map<String, dynamic> definition,  List<String> attachGroups)  $default,) {final _that = this;
switch (_that) {
case _ExtraProxyEntry():
return $default(_that.id,_that.definition,_that.attachGroups);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Map<String, dynamic> definition,  List<String> attachGroups)?  $default,) {final _that = this;
switch (_that) {
case _ExtraProxyEntry() when $default != null:
return $default(_that.id,_that.definition,_that.attachGroups);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExtraProxyEntry implements ExtraProxyEntry {
  const _ExtraProxyEntry({required this.id,  Map<String, dynamic> definition = const {},  List<String> attachGroups = const []}): _definition = definition,_attachGroups = attachGroups;
  factory _ExtraProxyEntry.fromJson(Map<String, dynamic> json) => _$ExtraProxyEntryFromJson(json);

@override final  String id;
 final  Map<String, dynamic> _definition;
@override@JsonKey() Map<String, dynamic> get definition {
  if (_definition is EqualUnmodifiableMapView) return _definition;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_definition);
}

 final  List<String> _attachGroups;
@override@JsonKey() List<String> get attachGroups {
  if (_attachGroups is EqualUnmodifiableListView) return _attachGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachGroups);
}


/// Create a copy of ExtraProxyEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExtraProxyEntryCopyWith<_ExtraProxyEntry> get copyWith => __$ExtraProxyEntryCopyWithImpl<_ExtraProxyEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExtraProxyEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExtraProxyEntry&&(identical(other.id, id) || other.id == id)&&const DeepCollectionEquality().equals(other.definition, _definition)&&const DeepCollectionEquality().equals(other.attachGroups, _attachGroups));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,const DeepCollectionEquality().hash(_definition),const DeepCollectionEquality().hash(_attachGroups));
}

@override
String toString() {
    return 'ExtraProxyEntry(id: $id, definition: $definition, attachGroups: $attachGroups)';
}


}

/// @nodoc
abstract mixin class _$ExtraProxyEntryCopyWith<$Res> implements $ExtraProxyEntryCopyWith<$Res> {
  factory _$ExtraProxyEntryCopyWith(_ExtraProxyEntry value, $Res Function(_ExtraProxyEntry) _then) = __$ExtraProxyEntryCopyWithImpl;
@override @useResult
$Res call({
 String id, Map<String, dynamic> definition, List<String> attachGroups
});




}
/// @nodoc
class __$ExtraProxyEntryCopyWithImpl<$Res>
    implements _$ExtraProxyEntryCopyWith<$Res> {
  __$ExtraProxyEntryCopyWithImpl(this._self, this._then);

  final _ExtraProxyEntry _self;
  final $Res Function(_ExtraProxyEntry) _then;

/// Create a copy of ExtraProxyEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? definition = null,Object? attachGroups = null,}) {
  return _then(_ExtraProxyEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,definition: null == definition ? _self._definition : definition // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,attachGroups: null == attachGroups ? _self._attachGroups : attachGroups // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$ProxyGroupEdit {

 String get originalName; ProxyGroup get group; List<String> get addedProxies; List<String> get removedProxies; bool get replaceProxies;
/// Create a copy of ProxyGroupEdit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProxyGroupEditCopyWith<ProxyGroupEdit> get copyWith => _$ProxyGroupEditCopyWithImpl<ProxyGroupEdit>(this as ProxyGroupEdit, _$identity);

  /// Serializes this ProxyGroupEdit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProxyGroupEdit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProxyGroupEdit&&(identical(other.originalName, _this.originalName) || other.originalName == _this.originalName)&&(identical(other.group, _this.group) || other.group == _this.group)&&const DeepCollectionEquality().equals(other.addedProxies, _this.addedProxies)&&const DeepCollectionEquality().equals(other.removedProxies, _this.removedProxies)&&(identical(other.replaceProxies, _this.replaceProxies) || other.replaceProxies == _this.replaceProxies));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProxyGroupEdit;
  return Object.hash(runtimeType,_this.originalName,_this.group,const DeepCollectionEquality().hash(_this.addedProxies),const DeepCollectionEquality().hash(_this.removedProxies),_this.replaceProxies);
}

@override
String toString() {
  final _this = this as ProxyGroupEdit;
  return 'ProxyGroupEdit(originalName: ${_this.originalName}, group: ${_this.group}, addedProxies: ${_this.addedProxies}, removedProxies: ${_this.removedProxies}, replaceProxies: ${_this.replaceProxies})';
}


}

/// @nodoc
abstract mixin class $ProxyGroupEditCopyWith<$Res>  {
  factory $ProxyGroupEditCopyWith(ProxyGroupEdit value, $Res Function(ProxyGroupEdit) _then) = _$ProxyGroupEditCopyWithImpl;
@useResult
$Res call({
 String originalName, ProxyGroup group, List<String> addedProxies, List<String> removedProxies, bool replaceProxies
});


$ProxyGroupCopyWith<$Res> get group;

}
/// @nodoc
class _$ProxyGroupEditCopyWithImpl<$Res>
    implements $ProxyGroupEditCopyWith<$Res> {
  _$ProxyGroupEditCopyWithImpl(this._self, this._then);

  final ProxyGroupEdit _self;
  final $Res Function(ProxyGroupEdit) _then;

/// Create a copy of ProxyGroupEdit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? originalName = null,Object? group = null,Object? addedProxies = null,Object? removedProxies = null,Object? replaceProxies = null,}) {
  return _then(ProxyGroupEdit(
originalName: null == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as ProxyGroup,addedProxies: null == addedProxies ? _self.addedProxies : addedProxies // ignore: cast_nullable_to_non_nullable
as List<String>,removedProxies: null == removedProxies ? _self.removedProxies : removedProxies // ignore: cast_nullable_to_non_nullable
as List<String>,replaceProxies: null == replaceProxies ? _self.replaceProxies : replaceProxies // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of ProxyGroupEdit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProxyGroupCopyWith<$Res> get group {
  
  return $ProxyGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}


/// Adds pattern-matching-related methods to [ProxyGroupEdit].
extension ProxyGroupEditPatterns on ProxyGroupEdit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProxyGroupEdit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProxyGroupEdit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProxyGroupEdit value)  $default,){
final _that = this;
switch (_that) {
case _ProxyGroupEdit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProxyGroupEdit value)?  $default,){
final _that = this;
switch (_that) {
case _ProxyGroupEdit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String originalName,  ProxyGroup group,  List<String> addedProxies,  List<String> removedProxies,  bool replaceProxies)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProxyGroupEdit() when $default != null:
return $default(_that.originalName,_that.group,_that.addedProxies,_that.removedProxies,_that.replaceProxies);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String originalName,  ProxyGroup group,  List<String> addedProxies,  List<String> removedProxies,  bool replaceProxies)  $default,) {final _that = this;
switch (_that) {
case _ProxyGroupEdit():
return $default(_that.originalName,_that.group,_that.addedProxies,_that.removedProxies,_that.replaceProxies);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String originalName,  ProxyGroup group,  List<String> addedProxies,  List<String> removedProxies,  bool replaceProxies)?  $default,) {final _that = this;
switch (_that) {
case _ProxyGroupEdit() when $default != null:
return $default(_that.originalName,_that.group,_that.addedProxies,_that.removedProxies,_that.replaceProxies);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProxyGroupEdit implements ProxyGroupEdit {
  const _ProxyGroupEdit({required this.originalName, required this.group,  List<String> addedProxies = const [],  List<String> removedProxies = const [], this.replaceProxies = false}): _addedProxies = addedProxies,_removedProxies = removedProxies;
  factory _ProxyGroupEdit.fromJson(Map<String, dynamic> json) => _$ProxyGroupEditFromJson(json);

@override final  String originalName;
@override final  ProxyGroup group;
 final  List<String> _addedProxies;
@override@JsonKey() List<String> get addedProxies {
  if (_addedProxies is EqualUnmodifiableListView) return _addedProxies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addedProxies);
}

 final  List<String> _removedProxies;
@override@JsonKey() List<String> get removedProxies {
  if (_removedProxies is EqualUnmodifiableListView) return _removedProxies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_removedProxies);
}

@override@JsonKey() final  bool replaceProxies;

/// Create a copy of ProxyGroupEdit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProxyGroupEditCopyWith<_ProxyGroupEdit> get copyWith => __$ProxyGroupEditCopyWithImpl<_ProxyGroupEdit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProxyGroupEditToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProxyGroupEdit&&(identical(other.originalName, originalName) || other.originalName == originalName)&&(identical(other.group, group) || other.group == group)&&const DeepCollectionEquality().equals(other.addedProxies, _addedProxies)&&const DeepCollectionEquality().equals(other.removedProxies, _removedProxies)&&(identical(other.replaceProxies, replaceProxies) || other.replaceProxies == replaceProxies));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,originalName,group,const DeepCollectionEquality().hash(_addedProxies),const DeepCollectionEquality().hash(_removedProxies),replaceProxies);
}

@override
String toString() {
    return 'ProxyGroupEdit(originalName: $originalName, group: $group, addedProxies: $addedProxies, removedProxies: $removedProxies, replaceProxies: $replaceProxies)';
}


}

/// @nodoc
abstract mixin class _$ProxyGroupEditCopyWith<$Res> implements $ProxyGroupEditCopyWith<$Res> {
  factory _$ProxyGroupEditCopyWith(_ProxyGroupEdit value, $Res Function(_ProxyGroupEdit) _then) = __$ProxyGroupEditCopyWithImpl;
@override @useResult
$Res call({
 String originalName, ProxyGroup group, List<String> addedProxies, List<String> removedProxies, bool replaceProxies
});


@override $ProxyGroupCopyWith<$Res> get group;

}
/// @nodoc
class __$ProxyGroupEditCopyWithImpl<$Res>
    implements _$ProxyGroupEditCopyWith<$Res> {
  __$ProxyGroupEditCopyWithImpl(this._self, this._then);

  final _ProxyGroupEdit _self;
  final $Res Function(_ProxyGroupEdit) _then;

/// Create a copy of ProxyGroupEdit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? originalName = null,Object? group = null,Object? addedProxies = null,Object? removedProxies = null,Object? replaceProxies = null,}) {
  return _then(_ProxyGroupEdit(
originalName: null == originalName ? _self.originalName : originalName // ignore: cast_nullable_to_non_nullable
as String,group: null == group ? _self.group : group // ignore: cast_nullable_to_non_nullable
as ProxyGroup,addedProxies: null == addedProxies ? _self._addedProxies : addedProxies // ignore: cast_nullable_to_non_nullable
as List<String>,removedProxies: null == removedProxies ? _self._removedProxies : removedProxies // ignore: cast_nullable_to_non_nullable
as List<String>,replaceProxies: null == replaceProxies ? _self.replaceProxies : replaceProxies // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of ProxyGroupEdit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProxyGroupCopyWith<$Res> get group {
  
  return $ProxyGroupCopyWith<$Res>(_self.group, (value) {
    return _then(_self.copyWith(group: value));
  });
}
}


/// @nodoc
mixin _$ProfileEnhancement {

 int get profileId; bool get enableGlobalProxies; List<int> get excludedGlobalProxyIds; List<ExtraProxyEntry> get prependProxies; List<ExtraProxyEntry> get appendProxies; List<String> get deletedProxyNames; bool get autoAttachFirstSelect; List<ProxyGroup> get prependGroups; List<ProxyGroup> get appendGroups; Map<String, ProxyGroupEdit> get editedGroups; List<String> get deletedGroupNames; List<String>? get groupOrder;
/// Create a copy of ProfileEnhancement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileEnhancementCopyWith<ProfileEnhancement> get copyWith => _$ProfileEnhancementCopyWithImpl<ProfileEnhancement>(this as ProfileEnhancement, _$identity);

  /// Serializes this ProfileEnhancement to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProfileEnhancement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileEnhancement&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.enableGlobalProxies, _this.enableGlobalProxies) || other.enableGlobalProxies == _this.enableGlobalProxies)&&const DeepCollectionEquality().equals(other.excludedGlobalProxyIds, _this.excludedGlobalProxyIds)&&const DeepCollectionEquality().equals(other.prependProxies, _this.prependProxies)&&const DeepCollectionEquality().equals(other.appendProxies, _this.appendProxies)&&const DeepCollectionEquality().equals(other.deletedProxyNames, _this.deletedProxyNames)&&(identical(other.autoAttachFirstSelect, _this.autoAttachFirstSelect) || other.autoAttachFirstSelect == _this.autoAttachFirstSelect)&&const DeepCollectionEquality().equals(other.prependGroups, _this.prependGroups)&&const DeepCollectionEquality().equals(other.appendGroups, _this.appendGroups)&&const DeepCollectionEquality().equals(other.editedGroups, _this.editedGroups)&&const DeepCollectionEquality().equals(other.deletedGroupNames, _this.deletedGroupNames)&&const DeepCollectionEquality().equals(other.groupOrder, _this.groupOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProfileEnhancement;
  return Object.hash(runtimeType,_this.profileId,_this.enableGlobalProxies,const DeepCollectionEquality().hash(_this.excludedGlobalProxyIds),const DeepCollectionEquality().hash(_this.prependProxies),const DeepCollectionEquality().hash(_this.appendProxies),const DeepCollectionEquality().hash(_this.deletedProxyNames),_this.autoAttachFirstSelect,const DeepCollectionEquality().hash(_this.prependGroups),const DeepCollectionEquality().hash(_this.appendGroups),const DeepCollectionEquality().hash(_this.editedGroups),const DeepCollectionEquality().hash(_this.deletedGroupNames),const DeepCollectionEquality().hash(_this.groupOrder));
}

@override
String toString() {
  final _this = this as ProfileEnhancement;
  return 'ProfileEnhancement(profileId: ${_this.profileId}, enableGlobalProxies: ${_this.enableGlobalProxies}, excludedGlobalProxyIds: ${_this.excludedGlobalProxyIds}, prependProxies: ${_this.prependProxies}, appendProxies: ${_this.appendProxies}, deletedProxyNames: ${_this.deletedProxyNames}, autoAttachFirstSelect: ${_this.autoAttachFirstSelect}, prependGroups: ${_this.prependGroups}, appendGroups: ${_this.appendGroups}, editedGroups: ${_this.editedGroups}, deletedGroupNames: ${_this.deletedGroupNames}, groupOrder: ${_this.groupOrder})';
}


}

/// @nodoc
abstract mixin class $ProfileEnhancementCopyWith<$Res>  {
  factory $ProfileEnhancementCopyWith(ProfileEnhancement value, $Res Function(ProfileEnhancement) _then) = _$ProfileEnhancementCopyWithImpl;
@useResult
$Res call({
 int profileId, bool enableGlobalProxies, List<int> excludedGlobalProxyIds, List<ExtraProxyEntry> prependProxies, List<ExtraProxyEntry> appendProxies, List<String> deletedProxyNames, bool autoAttachFirstSelect, List<ProxyGroup> prependGroups, List<ProxyGroup> appendGroups, Map<String, ProxyGroupEdit> editedGroups, List<String> deletedGroupNames, List<String>? groupOrder
});




}
/// @nodoc
class _$ProfileEnhancementCopyWithImpl<$Res>
    implements $ProfileEnhancementCopyWith<$Res> {
  _$ProfileEnhancementCopyWithImpl(this._self, this._then);

  final ProfileEnhancement _self;
  final $Res Function(ProfileEnhancement) _then;

/// Create a copy of ProfileEnhancement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profileId = null,Object? enableGlobalProxies = null,Object? excludedGlobalProxyIds = null,Object? prependProxies = null,Object? appendProxies = null,Object? deletedProxyNames = null,Object? autoAttachFirstSelect = null,Object? prependGroups = null,Object? appendGroups = null,Object? editedGroups = null,Object? deletedGroupNames = null,Object? groupOrder = freezed,}) {
  return _then(ProfileEnhancement(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int,enableGlobalProxies: null == enableGlobalProxies ? _self.enableGlobalProxies : enableGlobalProxies // ignore: cast_nullable_to_non_nullable
as bool,excludedGlobalProxyIds: null == excludedGlobalProxyIds ? _self.excludedGlobalProxyIds : excludedGlobalProxyIds // ignore: cast_nullable_to_non_nullable
as List<int>,prependProxies: null == prependProxies ? _self.prependProxies : prependProxies // ignore: cast_nullable_to_non_nullable
as List<ExtraProxyEntry>,appendProxies: null == appendProxies ? _self.appendProxies : appendProxies // ignore: cast_nullable_to_non_nullable
as List<ExtraProxyEntry>,deletedProxyNames: null == deletedProxyNames ? _self.deletedProxyNames : deletedProxyNames // ignore: cast_nullable_to_non_nullable
as List<String>,autoAttachFirstSelect: null == autoAttachFirstSelect ? _self.autoAttachFirstSelect : autoAttachFirstSelect // ignore: cast_nullable_to_non_nullable
as bool,prependGroups: null == prependGroups ? _self.prependGroups : prependGroups // ignore: cast_nullable_to_non_nullable
as List<ProxyGroup>,appendGroups: null == appendGroups ? _self.appendGroups : appendGroups // ignore: cast_nullable_to_non_nullable
as List<ProxyGroup>,editedGroups: null == editedGroups ? _self.editedGroups : editedGroups // ignore: cast_nullable_to_non_nullable
as Map<String, ProxyGroupEdit>,deletedGroupNames: null == deletedGroupNames ? _self.deletedGroupNames : deletedGroupNames // ignore: cast_nullable_to_non_nullable
as List<String>,groupOrder: freezed == groupOrder ? _self.groupOrder : groupOrder // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProfileEnhancement].
extension ProfileEnhancementPatterns on ProfileEnhancement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileEnhancement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileEnhancement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileEnhancement value)  $default,){
final _that = this;
switch (_that) {
case _ProfileEnhancement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileEnhancement value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileEnhancement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int profileId,  bool enableGlobalProxies,  List<int> excludedGlobalProxyIds,  List<ExtraProxyEntry> prependProxies,  List<ExtraProxyEntry> appendProxies,  List<String> deletedProxyNames,  bool autoAttachFirstSelect,  List<ProxyGroup> prependGroups,  List<ProxyGroup> appendGroups,  Map<String, ProxyGroupEdit> editedGroups,  List<String> deletedGroupNames,  List<String>? groupOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileEnhancement() when $default != null:
return $default(_that.profileId,_that.enableGlobalProxies,_that.excludedGlobalProxyIds,_that.prependProxies,_that.appendProxies,_that.deletedProxyNames,_that.autoAttachFirstSelect,_that.prependGroups,_that.appendGroups,_that.editedGroups,_that.deletedGroupNames,_that.groupOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int profileId,  bool enableGlobalProxies,  List<int> excludedGlobalProxyIds,  List<ExtraProxyEntry> prependProxies,  List<ExtraProxyEntry> appendProxies,  List<String> deletedProxyNames,  bool autoAttachFirstSelect,  List<ProxyGroup> prependGroups,  List<ProxyGroup> appendGroups,  Map<String, ProxyGroupEdit> editedGroups,  List<String> deletedGroupNames,  List<String>? groupOrder)  $default,) {final _that = this;
switch (_that) {
case _ProfileEnhancement():
return $default(_that.profileId,_that.enableGlobalProxies,_that.excludedGlobalProxyIds,_that.prependProxies,_that.appendProxies,_that.deletedProxyNames,_that.autoAttachFirstSelect,_that.prependGroups,_that.appendGroups,_that.editedGroups,_that.deletedGroupNames,_that.groupOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int profileId,  bool enableGlobalProxies,  List<int> excludedGlobalProxyIds,  List<ExtraProxyEntry> prependProxies,  List<ExtraProxyEntry> appendProxies,  List<String> deletedProxyNames,  bool autoAttachFirstSelect,  List<ProxyGroup> prependGroups,  List<ProxyGroup> appendGroups,  Map<String, ProxyGroupEdit> editedGroups,  List<String> deletedGroupNames,  List<String>? groupOrder)?  $default,) {final _that = this;
switch (_that) {
case _ProfileEnhancement() when $default != null:
return $default(_that.profileId,_that.enableGlobalProxies,_that.excludedGlobalProxyIds,_that.prependProxies,_that.appendProxies,_that.deletedProxyNames,_that.autoAttachFirstSelect,_that.prependGroups,_that.appendGroups,_that.editedGroups,_that.deletedGroupNames,_that.groupOrder);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProfileEnhancement implements ProfileEnhancement {
  const _ProfileEnhancement({required this.profileId, this.enableGlobalProxies = true,  List<int> excludedGlobalProxyIds = const [],  List<ExtraProxyEntry> prependProxies = const [],  List<ExtraProxyEntry> appendProxies = const [],  List<String> deletedProxyNames = const [], this.autoAttachFirstSelect = true,  List<ProxyGroup> prependGroups = const [],  List<ProxyGroup> appendGroups = const [],  Map<String, ProxyGroupEdit> editedGroups = const {},  List<String> deletedGroupNames = const [],  List<String>? groupOrder}): _excludedGlobalProxyIds = excludedGlobalProxyIds,_prependProxies = prependProxies,_appendProxies = appendProxies,_deletedProxyNames = deletedProxyNames,_prependGroups = prependGroups,_appendGroups = appendGroups,_editedGroups = editedGroups,_deletedGroupNames = deletedGroupNames,_groupOrder = groupOrder;
  factory _ProfileEnhancement.fromJson(Map<String, dynamic> json) => _$ProfileEnhancementFromJson(json);

@override final  int profileId;
@override@JsonKey() final  bool enableGlobalProxies;
 final  List<int> _excludedGlobalProxyIds;
@override@JsonKey() List<int> get excludedGlobalProxyIds {
  if (_excludedGlobalProxyIds is EqualUnmodifiableListView) return _excludedGlobalProxyIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_excludedGlobalProxyIds);
}

 final  List<ExtraProxyEntry> _prependProxies;
@override@JsonKey() List<ExtraProxyEntry> get prependProxies {
  if (_prependProxies is EqualUnmodifiableListView) return _prependProxies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prependProxies);
}

 final  List<ExtraProxyEntry> _appendProxies;
@override@JsonKey() List<ExtraProxyEntry> get appendProxies {
  if (_appendProxies is EqualUnmodifiableListView) return _appendProxies;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appendProxies);
}

 final  List<String> _deletedProxyNames;
@override@JsonKey() List<String> get deletedProxyNames {
  if (_deletedProxyNames is EqualUnmodifiableListView) return _deletedProxyNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deletedProxyNames);
}

@override@JsonKey() final  bool autoAttachFirstSelect;
 final  List<ProxyGroup> _prependGroups;
@override@JsonKey() List<ProxyGroup> get prependGroups {
  if (_prependGroups is EqualUnmodifiableListView) return _prependGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_prependGroups);
}

 final  List<ProxyGroup> _appendGroups;
@override@JsonKey() List<ProxyGroup> get appendGroups {
  if (_appendGroups is EqualUnmodifiableListView) return _appendGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_appendGroups);
}

 final  Map<String, ProxyGroupEdit> _editedGroups;
@override@JsonKey() Map<String, ProxyGroupEdit> get editedGroups {
  if (_editedGroups is EqualUnmodifiableMapView) return _editedGroups;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_editedGroups);
}

 final  List<String> _deletedGroupNames;
@override@JsonKey() List<String> get deletedGroupNames {
  if (_deletedGroupNames is EqualUnmodifiableListView) return _deletedGroupNames;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_deletedGroupNames);
}

 final  List<String>? _groupOrder;
@override List<String>? get groupOrder {
  final value = _groupOrder;
  if (value == null) return null;
  if (_groupOrder is EqualUnmodifiableListView) return _groupOrder;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}


/// Create a copy of ProfileEnhancement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileEnhancementCopyWith<_ProfileEnhancement> get copyWith => __$ProfileEnhancementCopyWithImpl<_ProfileEnhancement>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProfileEnhancementToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileEnhancement&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.enableGlobalProxies, enableGlobalProxies) || other.enableGlobalProxies == enableGlobalProxies)&&const DeepCollectionEquality().equals(other.excludedGlobalProxyIds, _excludedGlobalProxyIds)&&const DeepCollectionEquality().equals(other.prependProxies, _prependProxies)&&const DeepCollectionEquality().equals(other.appendProxies, _appendProxies)&&const DeepCollectionEquality().equals(other.deletedProxyNames, _deletedProxyNames)&&(identical(other.autoAttachFirstSelect, autoAttachFirstSelect) || other.autoAttachFirstSelect == autoAttachFirstSelect)&&const DeepCollectionEquality().equals(other.prependGroups, _prependGroups)&&const DeepCollectionEquality().equals(other.appendGroups, _appendGroups)&&const DeepCollectionEquality().equals(other.editedGroups, _editedGroups)&&const DeepCollectionEquality().equals(other.deletedGroupNames, _deletedGroupNames)&&const DeepCollectionEquality().equals(other.groupOrder, _groupOrder));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,profileId,enableGlobalProxies,const DeepCollectionEquality().hash(_excludedGlobalProxyIds),const DeepCollectionEquality().hash(_prependProxies),const DeepCollectionEquality().hash(_appendProxies),const DeepCollectionEquality().hash(_deletedProxyNames),autoAttachFirstSelect,const DeepCollectionEquality().hash(_prependGroups),const DeepCollectionEquality().hash(_appendGroups),const DeepCollectionEquality().hash(_editedGroups),const DeepCollectionEquality().hash(_deletedGroupNames),const DeepCollectionEquality().hash(_groupOrder));
}

@override
String toString() {
    return 'ProfileEnhancement(profileId: $profileId, enableGlobalProxies: $enableGlobalProxies, excludedGlobalProxyIds: $excludedGlobalProxyIds, prependProxies: $prependProxies, appendProxies: $appendProxies, deletedProxyNames: $deletedProxyNames, autoAttachFirstSelect: $autoAttachFirstSelect, prependGroups: $prependGroups, appendGroups: $appendGroups, editedGroups: $editedGroups, deletedGroupNames: $deletedGroupNames, groupOrder: $groupOrder)';
}


}

/// @nodoc
abstract mixin class _$ProfileEnhancementCopyWith<$Res> implements $ProfileEnhancementCopyWith<$Res> {
  factory _$ProfileEnhancementCopyWith(_ProfileEnhancement value, $Res Function(_ProfileEnhancement) _then) = __$ProfileEnhancementCopyWithImpl;
@override @useResult
$Res call({
 int profileId, bool enableGlobalProxies, List<int> excludedGlobalProxyIds, List<ExtraProxyEntry> prependProxies, List<ExtraProxyEntry> appendProxies, List<String> deletedProxyNames, bool autoAttachFirstSelect, List<ProxyGroup> prependGroups, List<ProxyGroup> appendGroups, Map<String, ProxyGroupEdit> editedGroups, List<String> deletedGroupNames, List<String>? groupOrder
});




}
/// @nodoc
class __$ProfileEnhancementCopyWithImpl<$Res>
    implements _$ProfileEnhancementCopyWith<$Res> {
  __$ProfileEnhancementCopyWithImpl(this._self, this._then);

  final _ProfileEnhancement _self;
  final $Res Function(_ProfileEnhancement) _then;

/// Create a copy of ProfileEnhancement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profileId = null,Object? enableGlobalProxies = null,Object? excludedGlobalProxyIds = null,Object? prependProxies = null,Object? appendProxies = null,Object? deletedProxyNames = null,Object? autoAttachFirstSelect = null,Object? prependGroups = null,Object? appendGroups = null,Object? editedGroups = null,Object? deletedGroupNames = null,Object? groupOrder = freezed,}) {
  return _then(_ProfileEnhancement(
profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int,enableGlobalProxies: null == enableGlobalProxies ? _self.enableGlobalProxies : enableGlobalProxies // ignore: cast_nullable_to_non_nullable
as bool,excludedGlobalProxyIds: null == excludedGlobalProxyIds ? _self._excludedGlobalProxyIds : excludedGlobalProxyIds // ignore: cast_nullable_to_non_nullable
as List<int>,prependProxies: null == prependProxies ? _self._prependProxies : prependProxies // ignore: cast_nullable_to_non_nullable
as List<ExtraProxyEntry>,appendProxies: null == appendProxies ? _self._appendProxies : appendProxies // ignore: cast_nullable_to_non_nullable
as List<ExtraProxyEntry>,deletedProxyNames: null == deletedProxyNames ? _self._deletedProxyNames : deletedProxyNames // ignore: cast_nullable_to_non_nullable
as List<String>,autoAttachFirstSelect: null == autoAttachFirstSelect ? _self.autoAttachFirstSelect : autoAttachFirstSelect // ignore: cast_nullable_to_non_nullable
as bool,prependGroups: null == prependGroups ? _self._prependGroups : prependGroups // ignore: cast_nullable_to_non_nullable
as List<ProxyGroup>,appendGroups: null == appendGroups ? _self._appendGroups : appendGroups // ignore: cast_nullable_to_non_nullable
as List<ProxyGroup>,editedGroups: null == editedGroups ? _self._editedGroups : editedGroups // ignore: cast_nullable_to_non_nullable
as Map<String, ProxyGroupEdit>,deletedGroupNames: null == deletedGroupNames ? _self._deletedGroupNames : deletedGroupNames // ignore: cast_nullable_to_non_nullable
as List<String>,groupOrder: freezed == groupOrder ? _self._groupOrder : groupOrder // ignore: cast_nullable_to_non_nullable
as List<String>?,
  ));
}


}


/// @nodoc
mixin _$ProxyChain {

@JsonKey(fromJson: Snowflake.buildId) int get id; int get profileId; String get targetGroup; String get name; List<ChainHop> get hops; bool get enabled; bool get pinGroupAsSelect; String? get previousSelection; String? get order;
/// Create a copy of ProxyChain
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProxyChainCopyWith<ProxyChain> get copyWith => _$ProxyChainCopyWithImpl<ProxyChain>(this as ProxyChain, _$identity);

  /// Serializes this ProxyChain to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ProxyChain;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProxyChain&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.profileId, _this.profileId) || other.profileId == _this.profileId)&&(identical(other.targetGroup, _this.targetGroup) || other.targetGroup == _this.targetGroup)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.hops, _this.hops)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.pinGroupAsSelect, _this.pinGroupAsSelect) || other.pinGroupAsSelect == _this.pinGroupAsSelect)&&(identical(other.previousSelection, _this.previousSelection) || other.previousSelection == _this.previousSelection)&&(identical(other.order, _this.order) || other.order == _this.order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ProxyChain;
  return Object.hash(runtimeType,_this.id,_this.profileId,_this.targetGroup,_this.name,const DeepCollectionEquality().hash(_this.hops),_this.enabled,_this.pinGroupAsSelect,_this.previousSelection,_this.order);
}

@override
String toString() {
  final _this = this as ProxyChain;
  return 'ProxyChain(id: ${_this.id}, profileId: ${_this.profileId}, targetGroup: ${_this.targetGroup}, name: ${_this.name}, hops: ${_this.hops}, enabled: ${_this.enabled}, pinGroupAsSelect: ${_this.pinGroupAsSelect}, previousSelection: ${_this.previousSelection}, order: ${_this.order})';
}


}

/// @nodoc
abstract mixin class $ProxyChainCopyWith<$Res>  {
  factory $ProxyChainCopyWith(ProxyChain value, $Res Function(ProxyChain) _then) = _$ProxyChainCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: Snowflake.buildId) int id, int profileId, String targetGroup, String name, List<ChainHop> hops, bool enabled, bool pinGroupAsSelect, String? previousSelection, String? order
});




}
/// @nodoc
class _$ProxyChainCopyWithImpl<$Res>
    implements $ProxyChainCopyWith<$Res> {
  _$ProxyChainCopyWithImpl(this._self, this._then);

  final ProxyChain _self;
  final $Res Function(ProxyChain) _then;

/// Create a copy of ProxyChain
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? profileId = null,Object? targetGroup = null,Object? name = null,Object? hops = null,Object? enabled = null,Object? pinGroupAsSelect = null,Object? previousSelection = freezed,Object? order = freezed,}) {
  return _then(ProxyChain(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int,targetGroup: null == targetGroup ? _self.targetGroup : targetGroup // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hops: null == hops ? _self.hops : hops // ignore: cast_nullable_to_non_nullable
as List<ChainHop>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,pinGroupAsSelect: null == pinGroupAsSelect ? _self.pinGroupAsSelect : pinGroupAsSelect // ignore: cast_nullable_to_non_nullable
as bool,previousSelection: freezed == previousSelection ? _self.previousSelection : previousSelection // ignore: cast_nullable_to_non_nullable
as String?,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProxyChain].
extension ProxyChainPatterns on ProxyChain {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProxyChain value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProxyChain() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProxyChain value)  $default,){
final _that = this;
switch (_that) {
case _ProxyChain():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProxyChain value)?  $default,){
final _that = this;
switch (_that) {
case _ProxyChain() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: Snowflake.buildId)  int id,  int profileId,  String targetGroup,  String name,  List<ChainHop> hops,  bool enabled,  bool pinGroupAsSelect,  String? previousSelection,  String? order)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProxyChain() when $default != null:
return $default(_that.id,_that.profileId,_that.targetGroup,_that.name,_that.hops,_that.enabled,_that.pinGroupAsSelect,_that.previousSelection,_that.order);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: Snowflake.buildId)  int id,  int profileId,  String targetGroup,  String name,  List<ChainHop> hops,  bool enabled,  bool pinGroupAsSelect,  String? previousSelection,  String? order)  $default,) {final _that = this;
switch (_that) {
case _ProxyChain():
return $default(_that.id,_that.profileId,_that.targetGroup,_that.name,_that.hops,_that.enabled,_that.pinGroupAsSelect,_that.previousSelection,_that.order);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: Snowflake.buildId)  int id,  int profileId,  String targetGroup,  String name,  List<ChainHop> hops,  bool enabled,  bool pinGroupAsSelect,  String? previousSelection,  String? order)?  $default,) {final _that = this;
switch (_that) {
case _ProxyChain() when $default != null:
return $default(_that.id,_that.profileId,_that.targetGroup,_that.name,_that.hops,_that.enabled,_that.pinGroupAsSelect,_that.previousSelection,_that.order);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ProxyChain implements ProxyChain {
  const _ProxyChain({@JsonKey(fromJson: Snowflake.buildId) required this.id, required this.profileId, required this.targetGroup, required this.name,  List<ChainHop> hops = const [], this.enabled = true, this.pinGroupAsSelect = true, this.previousSelection, this.order}): _hops = hops;
  factory _ProxyChain.fromJson(Map<String, dynamic> json) => _$ProxyChainFromJson(json);

@override@JsonKey(fromJson: Snowflake.buildId) final  int id;
@override final  int profileId;
@override final  String targetGroup;
@override final  String name;
 final  List<ChainHop> _hops;
@override@JsonKey() List<ChainHop> get hops {
  if (_hops is EqualUnmodifiableListView) return _hops;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_hops);
}

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  bool pinGroupAsSelect;
@override final  String? previousSelection;
@override final  String? order;

/// Create a copy of ProxyChain
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProxyChainCopyWith<_ProxyChain> get copyWith => __$ProxyChainCopyWithImpl<_ProxyChain>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProxyChainToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProxyChain&&(identical(other.id, id) || other.id == id)&&(identical(other.profileId, profileId) || other.profileId == profileId)&&(identical(other.targetGroup, targetGroup) || other.targetGroup == targetGroup)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.hops, _hops)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.pinGroupAsSelect, pinGroupAsSelect) || other.pinGroupAsSelect == pinGroupAsSelect)&&(identical(other.previousSelection, previousSelection) || other.previousSelection == previousSelection)&&(identical(other.order, order) || other.order == order));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,profileId,targetGroup,name,const DeepCollectionEquality().hash(_hops),enabled,pinGroupAsSelect,previousSelection,order);
}

@override
String toString() {
    return 'ProxyChain(id: $id, profileId: $profileId, targetGroup: $targetGroup, name: $name, hops: $hops, enabled: $enabled, pinGroupAsSelect: $pinGroupAsSelect, previousSelection: $previousSelection, order: $order)';
}


}

/// @nodoc
abstract mixin class _$ProxyChainCopyWith<$Res> implements $ProxyChainCopyWith<$Res> {
  factory _$ProxyChainCopyWith(_ProxyChain value, $Res Function(_ProxyChain) _then) = __$ProxyChainCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: Snowflake.buildId) int id, int profileId, String targetGroup, String name, List<ChainHop> hops, bool enabled, bool pinGroupAsSelect, String? previousSelection, String? order
});




}
/// @nodoc
class __$ProxyChainCopyWithImpl<$Res>
    implements _$ProxyChainCopyWith<$Res> {
  __$ProxyChainCopyWithImpl(this._self, this._then);

  final _ProxyChain _self;
  final $Res Function(_ProxyChain) _then;

/// Create a copy of ProxyChain
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? profileId = null,Object? targetGroup = null,Object? name = null,Object? hops = null,Object? enabled = null,Object? pinGroupAsSelect = null,Object? previousSelection = freezed,Object? order = freezed,}) {
  return _then(_ProxyChain(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,profileId: null == profileId ? _self.profileId : profileId // ignore: cast_nullable_to_non_nullable
as int,targetGroup: null == targetGroup ? _self.targetGroup : targetGroup // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,hops: null == hops ? _self._hops : hops // ignore: cast_nullable_to_non_nullable
as List<ChainHop>,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,pinGroupAsSelect: null == pinGroupAsSelect ? _self.pinGroupAsSelect : pinGroupAsSelect // ignore: cast_nullable_to_non_nullable
as bool,previousSelection: freezed == previousSelection ? _self.previousSelection : previousSelection // ignore: cast_nullable_to_non_nullable
as String?,order: freezed == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
