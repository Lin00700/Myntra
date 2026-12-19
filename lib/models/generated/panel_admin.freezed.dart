// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of '../panel_admin.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PanelExitWireGuard {

 List<String> get addresses; String get peerPublicKey; bool get preSharedKey; List<int> get reserved; int get mtu; int get keepAlive; String get endpointName;
/// Create a copy of PanelExitWireGuard
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitWireGuardCopyWith<PanelExitWireGuard> get copyWith => _$PanelExitWireGuardCopyWithImpl<PanelExitWireGuard>(this as PanelExitWireGuard, _$identity);

  /// Serializes this PanelExitWireGuard to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitWireGuard;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitWireGuard&&const DeepCollectionEquality().equals(other.addresses, _this.addresses)&&(identical(other.peerPublicKey, _this.peerPublicKey) || other.peerPublicKey == _this.peerPublicKey)&&(identical(other.preSharedKey, _this.preSharedKey) || other.preSharedKey == _this.preSharedKey)&&const DeepCollectionEquality().equals(other.reserved, _this.reserved)&&(identical(other.mtu, _this.mtu) || other.mtu == _this.mtu)&&(identical(other.keepAlive, _this.keepAlive) || other.keepAlive == _this.keepAlive)&&(identical(other.endpointName, _this.endpointName) || other.endpointName == _this.endpointName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitWireGuard;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.addresses),_this.peerPublicKey,_this.preSharedKey,const DeepCollectionEquality().hash(_this.reserved),_this.mtu,_this.keepAlive,_this.endpointName);
}

@override
String toString() {
  final _this = this as PanelExitWireGuard;
  return 'PanelExitWireGuard(addresses: ${_this.addresses}, peerPublicKey: ${_this.peerPublicKey}, preSharedKey: ${_this.preSharedKey}, reserved: ${_this.reserved}, mtu: ${_this.mtu}, keepAlive: ${_this.keepAlive}, endpointName: ${_this.endpointName})';
}


}

/// @nodoc
abstract mixin class $PanelExitWireGuardCopyWith<$Res>  {
  factory $PanelExitWireGuardCopyWith(PanelExitWireGuard value, $Res Function(PanelExitWireGuard) _then) = _$PanelExitWireGuardCopyWithImpl;
@useResult
$Res call({
 List<String> addresses, String peerPublicKey, bool preSharedKey, List<int> reserved, int mtu, int keepAlive, String endpointName
});




}
/// @nodoc
class _$PanelExitWireGuardCopyWithImpl<$Res>
    implements $PanelExitWireGuardCopyWith<$Res> {
  _$PanelExitWireGuardCopyWithImpl(this._self, this._then);

  final PanelExitWireGuard _self;
  final $Res Function(PanelExitWireGuard) _then;

/// Create a copy of PanelExitWireGuard
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? addresses = null,Object? peerPublicKey = null,Object? preSharedKey = null,Object? reserved = null,Object? mtu = null,Object? keepAlive = null,Object? endpointName = null,}) {
  return _then(PanelExitWireGuard(
addresses: null == addresses ? _self.addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<String>,peerPublicKey: null == peerPublicKey ? _self.peerPublicKey : peerPublicKey // ignore: cast_nullable_to_non_nullable
as String,preSharedKey: null == preSharedKey ? _self.preSharedKey : preSharedKey // ignore: cast_nullable_to_non_nullable
as bool,reserved: null == reserved ? _self.reserved : reserved // ignore: cast_nullable_to_non_nullable
as List<int>,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,keepAlive: null == keepAlive ? _self.keepAlive : keepAlive // ignore: cast_nullable_to_non_nullable
as int,endpointName: null == endpointName ? _self.endpointName : endpointName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelExitWireGuard].
extension PanelExitWireGuardPatterns on PanelExitWireGuard {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitWireGuard value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitWireGuard() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitWireGuard value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitWireGuard():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitWireGuard value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitWireGuard() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> addresses,  String peerPublicKey,  bool preSharedKey,  List<int> reserved,  int mtu,  int keepAlive,  String endpointName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitWireGuard() when $default != null:
return $default(_that.addresses,_that.peerPublicKey,_that.preSharedKey,_that.reserved,_that.mtu,_that.keepAlive,_that.endpointName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> addresses,  String peerPublicKey,  bool preSharedKey,  List<int> reserved,  int mtu,  int keepAlive,  String endpointName)  $default,) {final _that = this;
switch (_that) {
case _PanelExitWireGuard():
return $default(_that.addresses,_that.peerPublicKey,_that.preSharedKey,_that.reserved,_that.mtu,_that.keepAlive,_that.endpointName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> addresses,  String peerPublicKey,  bool preSharedKey,  List<int> reserved,  int mtu,  int keepAlive,  String endpointName)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitWireGuard() when $default != null:
return $default(_that.addresses,_that.peerPublicKey,_that.preSharedKey,_that.reserved,_that.mtu,_that.keepAlive,_that.endpointName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitWireGuard implements PanelExitWireGuard {
  const _PanelExitWireGuard({ List<String> addresses = const [], this.peerPublicKey = '', this.preSharedKey = false,  List<int> reserved = const [], this.mtu = 0, this.keepAlive = 0, this.endpointName = ''}): _addresses = addresses,_reserved = reserved;
  factory _PanelExitWireGuard.fromJson(Map<String, dynamic> json) => _$PanelExitWireGuardFromJson(json);

 final  List<String> _addresses;
@override@JsonKey() List<String> get addresses {
  if (_addresses is EqualUnmodifiableListView) return _addresses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addresses);
}

@override@JsonKey() final  String peerPublicKey;
@override@JsonKey() final  bool preSharedKey;
 final  List<int> _reserved;
@override@JsonKey() List<int> get reserved {
  if (_reserved is EqualUnmodifiableListView) return _reserved;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reserved);
}

@override@JsonKey() final  int mtu;
@override@JsonKey() final  int keepAlive;
@override@JsonKey() final  String endpointName;

/// Create a copy of PanelExitWireGuard
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitWireGuardCopyWith<_PanelExitWireGuard> get copyWith => __$PanelExitWireGuardCopyWithImpl<_PanelExitWireGuard>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitWireGuardToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitWireGuard&&const DeepCollectionEquality().equals(other.addresses, _addresses)&&(identical(other.peerPublicKey, peerPublicKey) || other.peerPublicKey == peerPublicKey)&&(identical(other.preSharedKey, preSharedKey) || other.preSharedKey == preSharedKey)&&const DeepCollectionEquality().equals(other.reserved, _reserved)&&(identical(other.mtu, mtu) || other.mtu == mtu)&&(identical(other.keepAlive, keepAlive) || other.keepAlive == keepAlive)&&(identical(other.endpointName, endpointName) || other.endpointName == endpointName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_addresses),peerPublicKey,preSharedKey,const DeepCollectionEquality().hash(_reserved),mtu,keepAlive,endpointName);
}

@override
String toString() {
    return 'PanelExitWireGuard(addresses: $addresses, peerPublicKey: $peerPublicKey, preSharedKey: $preSharedKey, reserved: $reserved, mtu: $mtu, keepAlive: $keepAlive, endpointName: $endpointName)';
}


}

/// @nodoc
abstract mixin class _$PanelExitWireGuardCopyWith<$Res> implements $PanelExitWireGuardCopyWith<$Res> {
  factory _$PanelExitWireGuardCopyWith(_PanelExitWireGuard value, $Res Function(_PanelExitWireGuard) _then) = __$PanelExitWireGuardCopyWithImpl;
@override @useResult
$Res call({
 List<String> addresses, String peerPublicKey, bool preSharedKey, List<int> reserved, int mtu, int keepAlive, String endpointName
});




}
/// @nodoc
class __$PanelExitWireGuardCopyWithImpl<$Res>
    implements _$PanelExitWireGuardCopyWith<$Res> {
  __$PanelExitWireGuardCopyWithImpl(this._self, this._then);

  final _PanelExitWireGuard _self;
  final $Res Function(_PanelExitWireGuard) _then;

/// Create a copy of PanelExitWireGuard
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? addresses = null,Object? peerPublicKey = null,Object? preSharedKey = null,Object? reserved = null,Object? mtu = null,Object? keepAlive = null,Object? endpointName = null,}) {
  return _then(_PanelExitWireGuard(
addresses: null == addresses ? _self._addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<String>,peerPublicKey: null == peerPublicKey ? _self.peerPublicKey : peerPublicKey // ignore: cast_nullable_to_non_nullable
as String,preSharedKey: null == preSharedKey ? _self.preSharedKey : preSharedKey // ignore: cast_nullable_to_non_nullable
as bool,reserved: null == reserved ? _self._reserved : reserved // ignore: cast_nullable_to_non_nullable
as List<int>,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,keepAlive: null == keepAlive ? _self.keepAlive : keepAlive // ignore: cast_nullable_to_non_nullable
as int,endpointName: null == endpointName ? _self.endpointName : endpointName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelExitFreedom {

 String get sendThrough; String get interface; String get domainStrategy;
/// Create a copy of PanelExitFreedom
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitFreedomCopyWith<PanelExitFreedom> get copyWith => _$PanelExitFreedomCopyWithImpl<PanelExitFreedom>(this as PanelExitFreedom, _$identity);

  /// Serializes this PanelExitFreedom to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitFreedom;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitFreedom&&(identical(other.sendThrough, _this.sendThrough) || other.sendThrough == _this.sendThrough)&&(identical(other.interface, _this.interface) || other.interface == _this.interface)&&(identical(other.domainStrategy, _this.domainStrategy) || other.domainStrategy == _this.domainStrategy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitFreedom;
  return Object.hash(runtimeType,_this.sendThrough,_this.interface,_this.domainStrategy);
}

@override
String toString() {
  final _this = this as PanelExitFreedom;
  return 'PanelExitFreedom(sendThrough: ${_this.sendThrough}, interface: ${_this.interface}, domainStrategy: ${_this.domainStrategy})';
}


}

/// @nodoc
abstract mixin class $PanelExitFreedomCopyWith<$Res>  {
  factory $PanelExitFreedomCopyWith(PanelExitFreedom value, $Res Function(PanelExitFreedom) _then) = _$PanelExitFreedomCopyWithImpl;
@useResult
$Res call({
 String sendThrough, String interface, String domainStrategy
});




}
/// @nodoc
class _$PanelExitFreedomCopyWithImpl<$Res>
    implements $PanelExitFreedomCopyWith<$Res> {
  _$PanelExitFreedomCopyWithImpl(this._self, this._then);

  final PanelExitFreedom _self;
  final $Res Function(PanelExitFreedom) _then;

/// Create a copy of PanelExitFreedom
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sendThrough = null,Object? interface = null,Object? domainStrategy = null,}) {
  return _then(PanelExitFreedom(
sendThrough: null == sendThrough ? _self.sendThrough : sendThrough // ignore: cast_nullable_to_non_nullable
as String,interface: null == interface ? _self.interface : interface // ignore: cast_nullable_to_non_nullable
as String,domainStrategy: null == domainStrategy ? _self.domainStrategy : domainStrategy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelExitFreedom].
extension PanelExitFreedomPatterns on PanelExitFreedom {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitFreedom value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitFreedom() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitFreedom value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitFreedom():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitFreedom value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitFreedom() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sendThrough,  String interface,  String domainStrategy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitFreedom() when $default != null:
return $default(_that.sendThrough,_that.interface,_that.domainStrategy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sendThrough,  String interface,  String domainStrategy)  $default,) {final _that = this;
switch (_that) {
case _PanelExitFreedom():
return $default(_that.sendThrough,_that.interface,_that.domainStrategy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sendThrough,  String interface,  String domainStrategy)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitFreedom() when $default != null:
return $default(_that.sendThrough,_that.interface,_that.domainStrategy);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitFreedom implements PanelExitFreedom {
  const _PanelExitFreedom({this.sendThrough = '', this.interface = '', this.domainStrategy = ''});
  factory _PanelExitFreedom.fromJson(Map<String, dynamic> json) => _$PanelExitFreedomFromJson(json);

@override@JsonKey() final  String sendThrough;
@override@JsonKey() final  String interface;
@override@JsonKey() final  String domainStrategy;

/// Create a copy of PanelExitFreedom
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitFreedomCopyWith<_PanelExitFreedom> get copyWith => __$PanelExitFreedomCopyWithImpl<_PanelExitFreedom>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitFreedomToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitFreedom&&(identical(other.sendThrough, sendThrough) || other.sendThrough == sendThrough)&&(identical(other.interface, interface) || other.interface == interface)&&(identical(other.domainStrategy, domainStrategy) || other.domainStrategy == domainStrategy));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sendThrough,interface,domainStrategy);
}

@override
String toString() {
    return 'PanelExitFreedom(sendThrough: $sendThrough, interface: $interface, domainStrategy: $domainStrategy)';
}


}

/// @nodoc
abstract mixin class _$PanelExitFreedomCopyWith<$Res> implements $PanelExitFreedomCopyWith<$Res> {
  factory _$PanelExitFreedomCopyWith(_PanelExitFreedom value, $Res Function(_PanelExitFreedom) _then) = __$PanelExitFreedomCopyWithImpl;
@override @useResult
$Res call({
 String sendThrough, String interface, String domainStrategy
});




}
/// @nodoc
class __$PanelExitFreedomCopyWithImpl<$Res>
    implements _$PanelExitFreedomCopyWith<$Res> {
  __$PanelExitFreedomCopyWithImpl(this._self, this._then);

  final _PanelExitFreedom _self;
  final $Res Function(_PanelExitFreedom) _then;

/// Create a copy of PanelExitFreedom
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sendThrough = null,Object? interface = null,Object? domainStrategy = null,}) {
  return _then(_PanelExitFreedom(
sendThrough: null == sendThrough ? _self.sendThrough : sendThrough // ignore: cast_nullable_to_non_nullable
as String,interface: null == interface ? _self.interface : interface // ignore: cast_nullable_to_non_nullable
as String,domainStrategy: null == domainStrategy ? _self.domainStrategy : domainStrategy // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelExitSummary {

 String get protocol; String get host; int get port; String get network; String get security; String get serverName; String get flow; String get method; bool get auth; bool get obfs; bool get pinned; bool get plaintext; bool get udp; PanelExitWireGuard? get wireguard; PanelExitFreedom? get freedom;
/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<PanelExitSummary> get copyWith => _$PanelExitSummaryCopyWithImpl<PanelExitSummary>(this as PanelExitSummary, _$identity);

  /// Serializes this PanelExitSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitSummary&&(identical(other.protocol, _this.protocol) || other.protocol == _this.protocol)&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.security, _this.security) || other.security == _this.security)&&(identical(other.serverName, _this.serverName) || other.serverName == _this.serverName)&&(identical(other.flow, _this.flow) || other.flow == _this.flow)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.auth, _this.auth) || other.auth == _this.auth)&&(identical(other.obfs, _this.obfs) || other.obfs == _this.obfs)&&(identical(other.pinned, _this.pinned) || other.pinned == _this.pinned)&&(identical(other.plaintext, _this.plaintext) || other.plaintext == _this.plaintext)&&(identical(other.udp, _this.udp) || other.udp == _this.udp)&&(identical(other.wireguard, _this.wireguard) || other.wireguard == _this.wireguard)&&(identical(other.freedom, _this.freedom) || other.freedom == _this.freedom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitSummary;
  return Object.hash(runtimeType,_this.protocol,_this.host,_this.port,_this.network,_this.security,_this.serverName,_this.flow,_this.method,_this.auth,_this.obfs,_this.pinned,_this.plaintext,_this.udp,_this.wireguard,_this.freedom);
}

@override
String toString() {
  final _this = this as PanelExitSummary;
  return 'PanelExitSummary(protocol: ${_this.protocol}, host: ${_this.host}, port: ${_this.port}, network: ${_this.network}, security: ${_this.security}, serverName: ${_this.serverName}, flow: ${_this.flow}, method: ${_this.method}, auth: ${_this.auth}, obfs: ${_this.obfs}, pinned: ${_this.pinned}, plaintext: ${_this.plaintext}, udp: ${_this.udp}, wireguard: ${_this.wireguard}, freedom: ${_this.freedom})';
}


}

/// @nodoc
abstract mixin class $PanelExitSummaryCopyWith<$Res>  {
  factory $PanelExitSummaryCopyWith(PanelExitSummary value, $Res Function(PanelExitSummary) _then) = _$PanelExitSummaryCopyWithImpl;
@useResult
$Res call({
 String protocol, String host, int port, String network, String security, String serverName, String flow, String method, bool auth, bool obfs, bool pinned, bool plaintext, bool udp, PanelExitWireGuard? wireguard, PanelExitFreedom? freedom
});


$PanelExitWireGuardCopyWith<$Res>? get wireguard;$PanelExitFreedomCopyWith<$Res>? get freedom;

}
/// @nodoc
class _$PanelExitSummaryCopyWithImpl<$Res>
    implements $PanelExitSummaryCopyWith<$Res> {
  _$PanelExitSummaryCopyWithImpl(this._self, this._then);

  final PanelExitSummary _self;
  final $Res Function(PanelExitSummary) _then;

/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? protocol = null,Object? host = null,Object? port = null,Object? network = null,Object? security = null,Object? serverName = null,Object? flow = null,Object? method = null,Object? auth = null,Object? obfs = null,Object? pinned = null,Object? plaintext = null,Object? udp = null,Object? wireguard = freezed,Object? freedom = freezed,}) {
  return _then(PanelExitSummary(
protocol: null == protocol ? _self.protocol : protocol // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,security: null == security ? _self.security : security // ignore: cast_nullable_to_non_nullable
as String,serverName: null == serverName ? _self.serverName : serverName // ignore: cast_nullable_to_non_nullable
as String,flow: null == flow ? _self.flow : flow // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,auth: null == auth ? _self.auth : auth // ignore: cast_nullable_to_non_nullable
as bool,obfs: null == obfs ? _self.obfs : obfs // ignore: cast_nullable_to_non_nullable
as bool,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,plaintext: null == plaintext ? _self.plaintext : plaintext // ignore: cast_nullable_to_non_nullable
as bool,udp: null == udp ? _self.udp : udp // ignore: cast_nullable_to_non_nullable
as bool,wireguard: freezed == wireguard ? _self.wireguard : wireguard // ignore: cast_nullable_to_non_nullable
as PanelExitWireGuard?,freedom: freezed == freedom ? _self.freedom : freedom // ignore: cast_nullable_to_non_nullable
as PanelExitFreedom?,
  ));
}
/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitWireGuardCopyWith<$Res>? get wireguard {
    if (_self.wireguard == null) {
    return null;
  }

  return $PanelExitWireGuardCopyWith<$Res>(_self.wireguard!, (value) {
    return _then(_self.copyWith(wireguard: value));
  });
}/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitFreedomCopyWith<$Res>? get freedom {
    if (_self.freedom == null) {
    return null;
  }

  return $PanelExitFreedomCopyWith<$Res>(_self.freedom!, (value) {
    return _then(_self.copyWith(freedom: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelExitSummary].
extension PanelExitSummaryPatterns on PanelExitSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitSummary value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String protocol,  String host,  int port,  String network,  String security,  String serverName,  String flow,  String method,  bool auth,  bool obfs,  bool pinned,  bool plaintext,  bool udp,  PanelExitWireGuard? wireguard,  PanelExitFreedom? freedom)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitSummary() when $default != null:
return $default(_that.protocol,_that.host,_that.port,_that.network,_that.security,_that.serverName,_that.flow,_that.method,_that.auth,_that.obfs,_that.pinned,_that.plaintext,_that.udp,_that.wireguard,_that.freedom);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String protocol,  String host,  int port,  String network,  String security,  String serverName,  String flow,  String method,  bool auth,  bool obfs,  bool pinned,  bool plaintext,  bool udp,  PanelExitWireGuard? wireguard,  PanelExitFreedom? freedom)  $default,) {final _that = this;
switch (_that) {
case _PanelExitSummary():
return $default(_that.protocol,_that.host,_that.port,_that.network,_that.security,_that.serverName,_that.flow,_that.method,_that.auth,_that.obfs,_that.pinned,_that.plaintext,_that.udp,_that.wireguard,_that.freedom);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String protocol,  String host,  int port,  String network,  String security,  String serverName,  String flow,  String method,  bool auth,  bool obfs,  bool pinned,  bool plaintext,  bool udp,  PanelExitWireGuard? wireguard,  PanelExitFreedom? freedom)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitSummary() when $default != null:
return $default(_that.protocol,_that.host,_that.port,_that.network,_that.security,_that.serverName,_that.flow,_that.method,_that.auth,_that.obfs,_that.pinned,_that.plaintext,_that.udp,_that.wireguard,_that.freedom);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitSummary implements PanelExitSummary {
  const _PanelExitSummary({this.protocol = '', this.host = '', this.port = 0, this.network = '', this.security = '', this.serverName = '', this.flow = '', this.method = '', this.auth = false, this.obfs = false, this.pinned = false, this.plaintext = false, this.udp = false, this.wireguard, this.freedom});
  factory _PanelExitSummary.fromJson(Map<String, dynamic> json) => _$PanelExitSummaryFromJson(json);

@override@JsonKey() final  String protocol;
@override@JsonKey() final  String host;
@override@JsonKey() final  int port;
@override@JsonKey() final  String network;
@override@JsonKey() final  String security;
@override@JsonKey() final  String serverName;
@override@JsonKey() final  String flow;
@override@JsonKey() final  String method;
@override@JsonKey() final  bool auth;
@override@JsonKey() final  bool obfs;
@override@JsonKey() final  bool pinned;
@override@JsonKey() final  bool plaintext;
@override@JsonKey() final  bool udp;
@override final  PanelExitWireGuard? wireguard;
@override final  PanelExitFreedom? freedom;

/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitSummaryCopyWith<_PanelExitSummary> get copyWith => __$PanelExitSummaryCopyWithImpl<_PanelExitSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitSummary&&(identical(other.protocol, protocol) || other.protocol == protocol)&&(identical(other.host, host) || other.host == host)&&(identical(other.port, port) || other.port == port)&&(identical(other.network, network) || other.network == network)&&(identical(other.security, security) || other.security == security)&&(identical(other.serverName, serverName) || other.serverName == serverName)&&(identical(other.flow, flow) || other.flow == flow)&&(identical(other.method, method) || other.method == method)&&(identical(other.auth, auth) || other.auth == auth)&&(identical(other.obfs, obfs) || other.obfs == obfs)&&(identical(other.pinned, pinned) || other.pinned == pinned)&&(identical(other.plaintext, plaintext) || other.plaintext == plaintext)&&(identical(other.udp, udp) || other.udp == udp)&&(identical(other.wireguard, wireguard) || other.wireguard == wireguard)&&(identical(other.freedom, freedom) || other.freedom == freedom));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,protocol,host,port,network,security,serverName,flow,method,auth,obfs,pinned,plaintext,udp,wireguard,freedom);
}

@override
String toString() {
    return 'PanelExitSummary(protocol: $protocol, host: $host, port: $port, network: $network, security: $security, serverName: $serverName, flow: $flow, method: $method, auth: $auth, obfs: $obfs, pinned: $pinned, plaintext: $plaintext, udp: $udp, wireguard: $wireguard, freedom: $freedom)';
}


}

/// @nodoc
abstract mixin class _$PanelExitSummaryCopyWith<$Res> implements $PanelExitSummaryCopyWith<$Res> {
  factory _$PanelExitSummaryCopyWith(_PanelExitSummary value, $Res Function(_PanelExitSummary) _then) = __$PanelExitSummaryCopyWithImpl;
@override @useResult
$Res call({
 String protocol, String host, int port, String network, String security, String serverName, String flow, String method, bool auth, bool obfs, bool pinned, bool plaintext, bool udp, PanelExitWireGuard? wireguard, PanelExitFreedom? freedom
});


@override $PanelExitWireGuardCopyWith<$Res>? get wireguard;@override $PanelExitFreedomCopyWith<$Res>? get freedom;

}
/// @nodoc
class __$PanelExitSummaryCopyWithImpl<$Res>
    implements _$PanelExitSummaryCopyWith<$Res> {
  __$PanelExitSummaryCopyWithImpl(this._self, this._then);

  final _PanelExitSummary _self;
  final $Res Function(_PanelExitSummary) _then;

/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? protocol = null,Object? host = null,Object? port = null,Object? network = null,Object? security = null,Object? serverName = null,Object? flow = null,Object? method = null,Object? auth = null,Object? obfs = null,Object? pinned = null,Object? plaintext = null,Object? udp = null,Object? wireguard = freezed,Object? freedom = freezed,}) {
  return _then(_PanelExitSummary(
protocol: null == protocol ? _self.protocol : protocol // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,security: null == security ? _self.security : security // ignore: cast_nullable_to_non_nullable
as String,serverName: null == serverName ? _self.serverName : serverName // ignore: cast_nullable_to_non_nullable
as String,flow: null == flow ? _self.flow : flow // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as String,auth: null == auth ? _self.auth : auth // ignore: cast_nullable_to_non_nullable
as bool,obfs: null == obfs ? _self.obfs : obfs // ignore: cast_nullable_to_non_nullable
as bool,pinned: null == pinned ? _self.pinned : pinned // ignore: cast_nullable_to_non_nullable
as bool,plaintext: null == plaintext ? _self.plaintext : plaintext // ignore: cast_nullable_to_non_nullable
as bool,udp: null == udp ? _self.udp : udp // ignore: cast_nullable_to_non_nullable
as bool,wireguard: freezed == wireguard ? _self.wireguard : wireguard // ignore: cast_nullable_to_non_nullable
as PanelExitWireGuard?,freedom: freezed == freedom ? _self.freedom : freedom // ignore: cast_nullable_to_non_nullable
as PanelExitFreedom?,
  ));
}

/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitWireGuardCopyWith<$Res>? get wireguard {
    if (_self.wireguard == null) {
    return null;
  }

  return $PanelExitWireGuardCopyWith<$Res>(_self.wireguard!, (value) {
    return _then(_self.copyWith(wireguard: value));
  });
}/// Create a copy of PanelExitSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitFreedomCopyWith<$Res>? get freedom {
    if (_self.freedom == null) {
    return null;
  }

  return $PanelExitFreedomCopyWith<$Res>(_self.freedom!, (value) {
    return _then(_self.copyWith(freedom: value));
  });
}
}


/// @nodoc
mixin _$PanelSockopt {

 bool get tcpFastOpen; int get keepAliveIdle; int get keepAliveInterval; String get congestion;
/// Create a copy of PanelSockopt
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelSockoptCopyWith<PanelSockopt> get copyWith => _$PanelSockoptCopyWithImpl<PanelSockopt>(this as PanelSockopt, _$identity);

  /// Serializes this PanelSockopt to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelSockopt;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelSockopt&&(identical(other.tcpFastOpen, _this.tcpFastOpen) || other.tcpFastOpen == _this.tcpFastOpen)&&(identical(other.keepAliveIdle, _this.keepAliveIdle) || other.keepAliveIdle == _this.keepAliveIdle)&&(identical(other.keepAliveInterval, _this.keepAliveInterval) || other.keepAliveInterval == _this.keepAliveInterval)&&(identical(other.congestion, _this.congestion) || other.congestion == _this.congestion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelSockopt;
  return Object.hash(runtimeType,_this.tcpFastOpen,_this.keepAliveIdle,_this.keepAliveInterval,_this.congestion);
}

@override
String toString() {
  final _this = this as PanelSockopt;
  return 'PanelSockopt(tcpFastOpen: ${_this.tcpFastOpen}, keepAliveIdle: ${_this.keepAliveIdle}, keepAliveInterval: ${_this.keepAliveInterval}, congestion: ${_this.congestion})';
}


}

/// @nodoc
abstract mixin class $PanelSockoptCopyWith<$Res>  {
  factory $PanelSockoptCopyWith(PanelSockopt value, $Res Function(PanelSockopt) _then) = _$PanelSockoptCopyWithImpl;
@useResult
$Res call({
 bool tcpFastOpen, int keepAliveIdle, int keepAliveInterval, String congestion
});




}
/// @nodoc
class _$PanelSockoptCopyWithImpl<$Res>
    implements $PanelSockoptCopyWith<$Res> {
  _$PanelSockoptCopyWithImpl(this._self, this._then);

  final PanelSockopt _self;
  final $Res Function(PanelSockopt) _then;

/// Create a copy of PanelSockopt
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tcpFastOpen = null,Object? keepAliveIdle = null,Object? keepAliveInterval = null,Object? congestion = null,}) {
  return _then(PanelSockopt(
tcpFastOpen: null == tcpFastOpen ? _self.tcpFastOpen : tcpFastOpen // ignore: cast_nullable_to_non_nullable
as bool,keepAliveIdle: null == keepAliveIdle ? _self.keepAliveIdle : keepAliveIdle // ignore: cast_nullable_to_non_nullable
as int,keepAliveInterval: null == keepAliveInterval ? _self.keepAliveInterval : keepAliveInterval // ignore: cast_nullable_to_non_nullable
as int,congestion: null == congestion ? _self.congestion : congestion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelSockopt].
extension PanelSockoptPatterns on PanelSockopt {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelSockopt value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelSockopt() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelSockopt value)  $default,){
final _that = this;
switch (_that) {
case _PanelSockopt():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelSockopt value)?  $default,){
final _that = this;
switch (_that) {
case _PanelSockopt() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool tcpFastOpen,  int keepAliveIdle,  int keepAliveInterval,  String congestion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelSockopt() when $default != null:
return $default(_that.tcpFastOpen,_that.keepAliveIdle,_that.keepAliveInterval,_that.congestion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool tcpFastOpen,  int keepAliveIdle,  int keepAliveInterval,  String congestion)  $default,) {final _that = this;
switch (_that) {
case _PanelSockopt():
return $default(_that.tcpFastOpen,_that.keepAliveIdle,_that.keepAliveInterval,_that.congestion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool tcpFastOpen,  int keepAliveIdle,  int keepAliveInterval,  String congestion)?  $default,) {final _that = this;
switch (_that) {
case _PanelSockopt() when $default != null:
return $default(_that.tcpFastOpen,_that.keepAliveIdle,_that.keepAliveInterval,_that.congestion);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelSockopt implements PanelSockopt {
  const _PanelSockopt({this.tcpFastOpen = false, this.keepAliveIdle = 0, this.keepAliveInterval = 0, this.congestion = ''});
  factory _PanelSockopt.fromJson(Map<String, dynamic> json) => _$PanelSockoptFromJson(json);

@override@JsonKey() final  bool tcpFastOpen;
@override@JsonKey() final  int keepAliveIdle;
@override@JsonKey() final  int keepAliveInterval;
@override@JsonKey() final  String congestion;

/// Create a copy of PanelSockopt
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelSockoptCopyWith<_PanelSockopt> get copyWith => __$PanelSockoptCopyWithImpl<_PanelSockopt>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelSockoptToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelSockopt&&(identical(other.tcpFastOpen, tcpFastOpen) || other.tcpFastOpen == tcpFastOpen)&&(identical(other.keepAliveIdle, keepAliveIdle) || other.keepAliveIdle == keepAliveIdle)&&(identical(other.keepAliveInterval, keepAliveInterval) || other.keepAliveInterval == keepAliveInterval)&&(identical(other.congestion, congestion) || other.congestion == congestion));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tcpFastOpen,keepAliveIdle,keepAliveInterval,congestion);
}

@override
String toString() {
    return 'PanelSockopt(tcpFastOpen: $tcpFastOpen, keepAliveIdle: $keepAliveIdle, keepAliveInterval: $keepAliveInterval, congestion: $congestion)';
}


}

/// @nodoc
abstract mixin class _$PanelSockoptCopyWith<$Res> implements $PanelSockoptCopyWith<$Res> {
  factory _$PanelSockoptCopyWith(_PanelSockopt value, $Res Function(_PanelSockopt) _then) = __$PanelSockoptCopyWithImpl;
@override @useResult
$Res call({
 bool tcpFastOpen, int keepAliveIdle, int keepAliveInterval, String congestion
});




}
/// @nodoc
class __$PanelSockoptCopyWithImpl<$Res>
    implements _$PanelSockoptCopyWith<$Res> {
  __$PanelSockoptCopyWithImpl(this._self, this._then);

  final _PanelSockopt _self;
  final $Res Function(_PanelSockopt) _then;

/// Create a copy of PanelSockopt
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tcpFastOpen = null,Object? keepAliveIdle = null,Object? keepAliveInterval = null,Object? congestion = null,}) {
  return _then(_PanelSockopt(
tcpFastOpen: null == tcpFastOpen ? _self.tcpFastOpen : tcpFastOpen // ignore: cast_nullable_to_non_nullable
as bool,keepAliveIdle: null == keepAliveIdle ? _self.keepAliveIdle : keepAliveIdle // ignore: cast_nullable_to_non_nullable
as int,keepAliveInterval: null == keepAliveInterval ? _self.keepAliveInterval : keepAliveInterval // ignore: cast_nullable_to_non_nullable
as int,congestion: null == congestion ? _self.congestion : congestion // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelExit {

 int get id; String get name; String get region; int? get nextId; DateTime? get createdAt; PanelExitSummary get summary; PanelSockopt get sockopt;
/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitCopyWith<PanelExit> get copyWith => _$PanelExitCopyWithImpl<PanelExit>(this as PanelExit, _$identity);

  /// Serializes this PanelExit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExit&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.nextId, _this.nextId) || other.nextId == _this.nextId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.summary, _this.summary) || other.summary == _this.summary)&&(identical(other.sockopt, _this.sockopt) || other.sockopt == _this.sockopt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExit;
  return Object.hash(runtimeType,_this.id,_this.name,_this.region,_this.nextId,_this.createdAt,_this.summary,_this.sockopt);
}

@override
String toString() {
  final _this = this as PanelExit;
  return 'PanelExit(id: ${_this.id}, name: ${_this.name}, region: ${_this.region}, nextId: ${_this.nextId}, createdAt: ${_this.createdAt}, summary: ${_this.summary}, sockopt: ${_this.sockopt})';
}


}

/// @nodoc
abstract mixin class $PanelExitCopyWith<$Res>  {
  factory $PanelExitCopyWith(PanelExit value, $Res Function(PanelExit) _then) = _$PanelExitCopyWithImpl;
@useResult
$Res call({
 int id, String name, String region, int? nextId, DateTime? createdAt, PanelExitSummary summary, PanelSockopt sockopt
});


$PanelExitSummaryCopyWith<$Res> get summary;$PanelSockoptCopyWith<$Res> get sockopt;

}
/// @nodoc
class _$PanelExitCopyWithImpl<$Res>
    implements $PanelExitCopyWith<$Res> {
  _$PanelExitCopyWithImpl(this._self, this._then);

  final PanelExit _self;
  final $Res Function(PanelExit) _then;

/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? region = null,Object? nextId = freezed,Object? createdAt = freezed,Object? summary = null,Object? sockopt = null,}) {
  return _then(PanelExit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,nextId: freezed == nextId ? _self.nextId : nextId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PanelExitSummary,sockopt: null == sockopt ? _self.sockopt : sockopt // ignore: cast_nullable_to_non_nullable
as PanelSockopt,
  ));
}
/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<$Res> get summary {
  
  return $PanelExitSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelSockoptCopyWith<$Res> get sockopt {
  
  return $PanelSockoptCopyWith<$Res>(_self.sockopt, (value) {
    return _then(_self.copyWith(sockopt: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelExit].
extension PanelExitPatterns on PanelExit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExit value)  $default,){
final _that = this;
switch (_that) {
case _PanelExit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExit value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  String region,  int? nextId,  DateTime? createdAt,  PanelExitSummary summary,  PanelSockopt sockopt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExit() when $default != null:
return $default(_that.id,_that.name,_that.region,_that.nextId,_that.createdAt,_that.summary,_that.sockopt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  String region,  int? nextId,  DateTime? createdAt,  PanelExitSummary summary,  PanelSockopt sockopt)  $default,) {final _that = this;
switch (_that) {
case _PanelExit():
return $default(_that.id,_that.name,_that.region,_that.nextId,_that.createdAt,_that.summary,_that.sockopt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  String region,  int? nextId,  DateTime? createdAt,  PanelExitSummary summary,  PanelSockopt sockopt)?  $default,) {final _that = this;
switch (_that) {
case _PanelExit() when $default != null:
return $default(_that.id,_that.name,_that.region,_that.nextId,_that.createdAt,_that.summary,_that.sockopt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExit implements PanelExit {
  const _PanelExit({required this.id, this.name = '', this.region = '', this.nextId, this.createdAt, this.summary = const PanelExitSummary(), this.sockopt = const PanelSockopt()});
  factory _PanelExit.fromJson(Map<String, dynamic> json) => _$PanelExitFromJson(json);

@override final  int id;
@override@JsonKey() final  String name;
@override@JsonKey() final  String region;
@override final  int? nextId;
@override final  DateTime? createdAt;
@override@JsonKey() final  PanelExitSummary summary;
@override@JsonKey() final  PanelSockopt sockopt;

/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitCopyWith<_PanelExit> get copyWith => __$PanelExitCopyWithImpl<_PanelExit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExit&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.region, region) || other.region == region)&&(identical(other.nextId, nextId) || other.nextId == nextId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.summary, summary) || other.summary == summary)&&(identical(other.sockopt, sockopt) || other.sockopt == sockopt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,region,nextId,createdAt,summary,sockopt);
}

@override
String toString() {
    return 'PanelExit(id: $id, name: $name, region: $region, nextId: $nextId, createdAt: $createdAt, summary: $summary, sockopt: $sockopt)';
}


}

/// @nodoc
abstract mixin class _$PanelExitCopyWith<$Res> implements $PanelExitCopyWith<$Res> {
  factory _$PanelExitCopyWith(_PanelExit value, $Res Function(_PanelExit) _then) = __$PanelExitCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, String region, int? nextId, DateTime? createdAt, PanelExitSummary summary, PanelSockopt sockopt
});


@override $PanelExitSummaryCopyWith<$Res> get summary;@override $PanelSockoptCopyWith<$Res> get sockopt;

}
/// @nodoc
class __$PanelExitCopyWithImpl<$Res>
    implements _$PanelExitCopyWith<$Res> {
  __$PanelExitCopyWithImpl(this._self, this._then);

  final _PanelExit _self;
  final $Res Function(_PanelExit) _then;

/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? region = null,Object? nextId = freezed,Object? createdAt = freezed,Object? summary = null,Object? sockopt = null,}) {
  return _then(_PanelExit(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,nextId: freezed == nextId ? _self.nextId : nextId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PanelExitSummary,sockopt: null == sockopt ? _self.sockopt : sockopt // ignore: cast_nullable_to_non_nullable
as PanelSockopt,
  ));
}

/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<$Res> get summary {
  
  return $PanelExitSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}/// Create a copy of PanelExit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelSockoptCopyWith<$Res> get sockopt {
  
  return $PanelSockoptCopyWith<$Res>(_self.sockopt, (value) {
    return _then(_self.copyWith(sockopt: value));
  });
}
}


/// @nodoc
mixin _$PanelExitPreview {

 String get name; PanelExitSummary get summary;
/// Create a copy of PanelExitPreview
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitPreviewCopyWith<PanelExitPreview> get copyWith => _$PanelExitPreviewCopyWithImpl<PanelExitPreview>(this as PanelExitPreview, _$identity);

  /// Serializes this PanelExitPreview to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitPreview;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitPreview&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitPreview;
  return Object.hash(runtimeType,_this.name,_this.summary);
}

@override
String toString() {
  final _this = this as PanelExitPreview;
  return 'PanelExitPreview(name: ${_this.name}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $PanelExitPreviewCopyWith<$Res>  {
  factory $PanelExitPreviewCopyWith(PanelExitPreview value, $Res Function(PanelExitPreview) _then) = _$PanelExitPreviewCopyWithImpl;
@useResult
$Res call({
 String name, PanelExitSummary summary
});


$PanelExitSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$PanelExitPreviewCopyWithImpl<$Res>
    implements $PanelExitPreviewCopyWith<$Res> {
  _$PanelExitPreviewCopyWithImpl(this._self, this._then);

  final PanelExitPreview _self;
  final $Res Function(PanelExitPreview) _then;

/// Create a copy of PanelExitPreview
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? summary = null,}) {
  return _then(PanelExitPreview(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PanelExitSummary,
  ));
}
/// Create a copy of PanelExitPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<$Res> get summary {
  
  return $PanelExitSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelExitPreview].
extension PanelExitPreviewPatterns on PanelExitPreview {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitPreview value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitPreview() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitPreview value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitPreview():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitPreview value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitPreview() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  PanelExitSummary summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitPreview() when $default != null:
return $default(_that.name,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  PanelExitSummary summary)  $default,) {final _that = this;
switch (_that) {
case _PanelExitPreview():
return $default(_that.name,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  PanelExitSummary summary)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitPreview() when $default != null:
return $default(_that.name,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitPreview implements PanelExitPreview {
  const _PanelExitPreview({this.name = '', this.summary = const PanelExitSummary()});
  factory _PanelExitPreview.fromJson(Map<String, dynamic> json) => _$PanelExitPreviewFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  PanelExitSummary summary;

/// Create a copy of PanelExitPreview
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitPreviewCopyWith<_PanelExitPreview> get copyWith => __$PanelExitPreviewCopyWithImpl<_PanelExitPreview>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitPreviewToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitPreview&&(identical(other.name, name) || other.name == name)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,summary);
}

@override
String toString() {
    return 'PanelExitPreview(name: $name, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$PanelExitPreviewCopyWith<$Res> implements $PanelExitPreviewCopyWith<$Res> {
  factory _$PanelExitPreviewCopyWith(_PanelExitPreview value, $Res Function(_PanelExitPreview) _then) = __$PanelExitPreviewCopyWithImpl;
@override @useResult
$Res call({
 String name, PanelExitSummary summary
});


@override $PanelExitSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$PanelExitPreviewCopyWithImpl<$Res>
    implements _$PanelExitPreviewCopyWith<$Res> {
  __$PanelExitPreviewCopyWithImpl(this._self, this._then);

  final _PanelExitPreview _self;
  final $Res Function(_PanelExitPreview) _then;

/// Create a copy of PanelExitPreview
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? summary = null,}) {
  return _then(_PanelExitPreview(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PanelExitSummary,
  ));
}

/// Create a copy of PanelExitPreview
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<$Res> get summary {
  
  return $PanelExitSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// @nodoc
mixin _$PanelWireGuardInput {

 String get privateKey;@JsonKey(includeIfNull: false) String? get preSharedKey; List<String> get addresses; String get peerPublicKey; String get endpoint; List<int> get reserved; int get mtu; int get keepAlive;
/// Create a copy of PanelWireGuardInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelWireGuardInputCopyWith<PanelWireGuardInput> get copyWith => _$PanelWireGuardInputCopyWithImpl<PanelWireGuardInput>(this as PanelWireGuardInput, _$identity);

  /// Serializes this PanelWireGuardInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelWireGuardInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelWireGuardInput&&(identical(other.privateKey, _this.privateKey) || other.privateKey == _this.privateKey)&&(identical(other.preSharedKey, _this.preSharedKey) || other.preSharedKey == _this.preSharedKey)&&const DeepCollectionEquality().equals(other.addresses, _this.addresses)&&(identical(other.peerPublicKey, _this.peerPublicKey) || other.peerPublicKey == _this.peerPublicKey)&&(identical(other.endpoint, _this.endpoint) || other.endpoint == _this.endpoint)&&const DeepCollectionEquality().equals(other.reserved, _this.reserved)&&(identical(other.mtu, _this.mtu) || other.mtu == _this.mtu)&&(identical(other.keepAlive, _this.keepAlive) || other.keepAlive == _this.keepAlive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelWireGuardInput;
  return Object.hash(runtimeType,_this.privateKey,_this.preSharedKey,const DeepCollectionEquality().hash(_this.addresses),_this.peerPublicKey,_this.endpoint,const DeepCollectionEquality().hash(_this.reserved),_this.mtu,_this.keepAlive);
}

@override
String toString() {
  final _this = this as PanelWireGuardInput;
  return 'PanelWireGuardInput(privateKey: ${_this.privateKey}, preSharedKey: ${_this.preSharedKey}, addresses: ${_this.addresses}, peerPublicKey: ${_this.peerPublicKey}, endpoint: ${_this.endpoint}, reserved: ${_this.reserved}, mtu: ${_this.mtu}, keepAlive: ${_this.keepAlive})';
}


}

/// @nodoc
abstract mixin class $PanelWireGuardInputCopyWith<$Res>  {
  factory $PanelWireGuardInputCopyWith(PanelWireGuardInput value, $Res Function(PanelWireGuardInput) _then) = _$PanelWireGuardInputCopyWithImpl;
@useResult
$Res call({
 String privateKey,@JsonKey(includeIfNull: false) String? preSharedKey, List<String> addresses, String peerPublicKey, String endpoint, List<int> reserved, int mtu, int keepAlive
});




}
/// @nodoc
class _$PanelWireGuardInputCopyWithImpl<$Res>
    implements $PanelWireGuardInputCopyWith<$Res> {
  _$PanelWireGuardInputCopyWithImpl(this._self, this._then);

  final PanelWireGuardInput _self;
  final $Res Function(PanelWireGuardInput) _then;

/// Create a copy of PanelWireGuardInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? privateKey = null,Object? preSharedKey = freezed,Object? addresses = null,Object? peerPublicKey = null,Object? endpoint = null,Object? reserved = null,Object? mtu = null,Object? keepAlive = null,}) {
  return _then(PanelWireGuardInput(
privateKey: null == privateKey ? _self.privateKey : privateKey // ignore: cast_nullable_to_non_nullable
as String,preSharedKey: freezed == preSharedKey ? _self.preSharedKey : preSharedKey // ignore: cast_nullable_to_non_nullable
as String?,addresses: null == addresses ? _self.addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<String>,peerPublicKey: null == peerPublicKey ? _self.peerPublicKey : peerPublicKey // ignore: cast_nullable_to_non_nullable
as String,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as String,reserved: null == reserved ? _self.reserved : reserved // ignore: cast_nullable_to_non_nullable
as List<int>,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,keepAlive: null == keepAlive ? _self.keepAlive : keepAlive // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelWireGuardInput].
extension PanelWireGuardInputPatterns on PanelWireGuardInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelWireGuardInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelWireGuardInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelWireGuardInput value)  $default,){
final _that = this;
switch (_that) {
case _PanelWireGuardInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelWireGuardInput value)?  $default,){
final _that = this;
switch (_that) {
case _PanelWireGuardInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String privateKey, @JsonKey(includeIfNull: false)  String? preSharedKey,  List<String> addresses,  String peerPublicKey,  String endpoint,  List<int> reserved,  int mtu,  int keepAlive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelWireGuardInput() when $default != null:
return $default(_that.privateKey,_that.preSharedKey,_that.addresses,_that.peerPublicKey,_that.endpoint,_that.reserved,_that.mtu,_that.keepAlive);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String privateKey, @JsonKey(includeIfNull: false)  String? preSharedKey,  List<String> addresses,  String peerPublicKey,  String endpoint,  List<int> reserved,  int mtu,  int keepAlive)  $default,) {final _that = this;
switch (_that) {
case _PanelWireGuardInput():
return $default(_that.privateKey,_that.preSharedKey,_that.addresses,_that.peerPublicKey,_that.endpoint,_that.reserved,_that.mtu,_that.keepAlive);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String privateKey, @JsonKey(includeIfNull: false)  String? preSharedKey,  List<String> addresses,  String peerPublicKey,  String endpoint,  List<int> reserved,  int mtu,  int keepAlive)?  $default,) {final _that = this;
switch (_that) {
case _PanelWireGuardInput() when $default != null:
return $default(_that.privateKey,_that.preSharedKey,_that.addresses,_that.peerPublicKey,_that.endpoint,_that.reserved,_that.mtu,_that.keepAlive);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelWireGuardInput implements PanelWireGuardInput {
  const _PanelWireGuardInput({this.privateKey = '', @JsonKey(includeIfNull: false) this.preSharedKey,  List<String> addresses = const [], this.peerPublicKey = '', this.endpoint = '',  List<int> reserved = const [], this.mtu = 0, this.keepAlive = 0}): _addresses = addresses,_reserved = reserved;
  factory _PanelWireGuardInput.fromJson(Map<String, dynamic> json) => _$PanelWireGuardInputFromJson(json);

@override@JsonKey() final  String privateKey;
@override@JsonKey(includeIfNull: false) final  String? preSharedKey;
 final  List<String> _addresses;
@override@JsonKey() List<String> get addresses {
  if (_addresses is EqualUnmodifiableListView) return _addresses;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_addresses);
}

@override@JsonKey() final  String peerPublicKey;
@override@JsonKey() final  String endpoint;
 final  List<int> _reserved;
@override@JsonKey() List<int> get reserved {
  if (_reserved is EqualUnmodifiableListView) return _reserved;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_reserved);
}

@override@JsonKey() final  int mtu;
@override@JsonKey() final  int keepAlive;

/// Create a copy of PanelWireGuardInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelWireGuardInputCopyWith<_PanelWireGuardInput> get copyWith => __$PanelWireGuardInputCopyWithImpl<_PanelWireGuardInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelWireGuardInputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelWireGuardInput&&(identical(other.privateKey, privateKey) || other.privateKey == privateKey)&&(identical(other.preSharedKey, preSharedKey) || other.preSharedKey == preSharedKey)&&const DeepCollectionEquality().equals(other.addresses, _addresses)&&(identical(other.peerPublicKey, peerPublicKey) || other.peerPublicKey == peerPublicKey)&&(identical(other.endpoint, endpoint) || other.endpoint == endpoint)&&const DeepCollectionEquality().equals(other.reserved, _reserved)&&(identical(other.mtu, mtu) || other.mtu == mtu)&&(identical(other.keepAlive, keepAlive) || other.keepAlive == keepAlive));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,privateKey,preSharedKey,const DeepCollectionEquality().hash(_addresses),peerPublicKey,endpoint,const DeepCollectionEquality().hash(_reserved),mtu,keepAlive);
}

@override
String toString() {
    return 'PanelWireGuardInput(privateKey: $privateKey, preSharedKey: $preSharedKey, addresses: $addresses, peerPublicKey: $peerPublicKey, endpoint: $endpoint, reserved: $reserved, mtu: $mtu, keepAlive: $keepAlive)';
}


}

/// @nodoc
abstract mixin class _$PanelWireGuardInputCopyWith<$Res> implements $PanelWireGuardInputCopyWith<$Res> {
  factory _$PanelWireGuardInputCopyWith(_PanelWireGuardInput value, $Res Function(_PanelWireGuardInput) _then) = __$PanelWireGuardInputCopyWithImpl;
@override @useResult
$Res call({
 String privateKey,@JsonKey(includeIfNull: false) String? preSharedKey, List<String> addresses, String peerPublicKey, String endpoint, List<int> reserved, int mtu, int keepAlive
});




}
/// @nodoc
class __$PanelWireGuardInputCopyWithImpl<$Res>
    implements _$PanelWireGuardInputCopyWith<$Res> {
  __$PanelWireGuardInputCopyWithImpl(this._self, this._then);

  final _PanelWireGuardInput _self;
  final $Res Function(_PanelWireGuardInput) _then;

/// Create a copy of PanelWireGuardInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? privateKey = null,Object? preSharedKey = freezed,Object? addresses = null,Object? peerPublicKey = null,Object? endpoint = null,Object? reserved = null,Object? mtu = null,Object? keepAlive = null,}) {
  return _then(_PanelWireGuardInput(
privateKey: null == privateKey ? _self.privateKey : privateKey // ignore: cast_nullable_to_non_nullable
as String,preSharedKey: freezed == preSharedKey ? _self.preSharedKey : preSharedKey // ignore: cast_nullable_to_non_nullable
as String?,addresses: null == addresses ? _self._addresses : addresses // ignore: cast_nullable_to_non_nullable
as List<String>,peerPublicKey: null == peerPublicKey ? _self.peerPublicKey : peerPublicKey // ignore: cast_nullable_to_non_nullable
as String,endpoint: null == endpoint ? _self.endpoint : endpoint // ignore: cast_nullable_to_non_nullable
as String,reserved: null == reserved ? _self._reserved : reserved // ignore: cast_nullable_to_non_nullable
as List<int>,mtu: null == mtu ? _self.mtu : mtu // ignore: cast_nullable_to_non_nullable
as int,keepAlive: null == keepAlive ? _self.keepAlive : keepAlive // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelExitInput {

 String get name; String get region;@JsonKey(includeIfNull: false) String? get link;@JsonKey(includeIfNull: false) PanelWireGuardInput? get wireguard;@JsonKey(includeIfNull: false) PanelExitFreedom? get freedom;@JsonKey(includeIfNull: false) PanelSockopt? get sockopt;
/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitInputCopyWith<PanelExitInput> get copyWith => _$PanelExitInputCopyWithImpl<PanelExitInput>(this as PanelExitInput, _$identity);

  /// Serializes this PanelExitInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitInput&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.region, _this.region) || other.region == _this.region)&&(identical(other.link, _this.link) || other.link == _this.link)&&(identical(other.wireguard, _this.wireguard) || other.wireguard == _this.wireguard)&&(identical(other.freedom, _this.freedom) || other.freedom == _this.freedom)&&(identical(other.sockopt, _this.sockopt) || other.sockopt == _this.sockopt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitInput;
  return Object.hash(runtimeType,_this.name,_this.region,_this.link,_this.wireguard,_this.freedom,_this.sockopt);
}

@override
String toString() {
  final _this = this as PanelExitInput;
  return 'PanelExitInput(name: ${_this.name}, region: ${_this.region}, link: ${_this.link}, wireguard: ${_this.wireguard}, freedom: ${_this.freedom}, sockopt: ${_this.sockopt})';
}


}

/// @nodoc
abstract mixin class $PanelExitInputCopyWith<$Res>  {
  factory $PanelExitInputCopyWith(PanelExitInput value, $Res Function(PanelExitInput) _then) = _$PanelExitInputCopyWithImpl;
@useResult
$Res call({
 String name, String region,@JsonKey(includeIfNull: false) String? link,@JsonKey(includeIfNull: false) PanelWireGuardInput? wireguard,@JsonKey(includeIfNull: false) PanelExitFreedom? freedom,@JsonKey(includeIfNull: false) PanelSockopt? sockopt
});


$PanelWireGuardInputCopyWith<$Res>? get wireguard;$PanelExitFreedomCopyWith<$Res>? get freedom;$PanelSockoptCopyWith<$Res>? get sockopt;

}
/// @nodoc
class _$PanelExitInputCopyWithImpl<$Res>
    implements $PanelExitInputCopyWith<$Res> {
  _$PanelExitInputCopyWithImpl(this._self, this._then);

  final PanelExitInput _self;
  final $Res Function(PanelExitInput) _then;

/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? region = null,Object? link = freezed,Object? wireguard = freezed,Object? freedom = freezed,Object? sockopt = freezed,}) {
  return _then(PanelExitInput(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,wireguard: freezed == wireguard ? _self.wireguard : wireguard // ignore: cast_nullable_to_non_nullable
as PanelWireGuardInput?,freedom: freezed == freedom ? _self.freedom : freedom // ignore: cast_nullable_to_non_nullable
as PanelExitFreedom?,sockopt: freezed == sockopt ? _self.sockopt : sockopt // ignore: cast_nullable_to_non_nullable
as PanelSockopt?,
  ));
}
/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelWireGuardInputCopyWith<$Res>? get wireguard {
    if (_self.wireguard == null) {
    return null;
  }

  return $PanelWireGuardInputCopyWith<$Res>(_self.wireguard!, (value) {
    return _then(_self.copyWith(wireguard: value));
  });
}/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitFreedomCopyWith<$Res>? get freedom {
    if (_self.freedom == null) {
    return null;
  }

  return $PanelExitFreedomCopyWith<$Res>(_self.freedom!, (value) {
    return _then(_self.copyWith(freedom: value));
  });
}/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelSockoptCopyWith<$Res>? get sockopt {
    if (_self.sockopt == null) {
    return null;
  }

  return $PanelSockoptCopyWith<$Res>(_self.sockopt!, (value) {
    return _then(_self.copyWith(sockopt: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelExitInput].
extension PanelExitInputPatterns on PanelExitInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitInput value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitInput value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String region, @JsonKey(includeIfNull: false)  String? link, @JsonKey(includeIfNull: false)  PanelWireGuardInput? wireguard, @JsonKey(includeIfNull: false)  PanelExitFreedom? freedom, @JsonKey(includeIfNull: false)  PanelSockopt? sockopt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitInput() when $default != null:
return $default(_that.name,_that.region,_that.link,_that.wireguard,_that.freedom,_that.sockopt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String region, @JsonKey(includeIfNull: false)  String? link, @JsonKey(includeIfNull: false)  PanelWireGuardInput? wireguard, @JsonKey(includeIfNull: false)  PanelExitFreedom? freedom, @JsonKey(includeIfNull: false)  PanelSockopt? sockopt)  $default,) {final _that = this;
switch (_that) {
case _PanelExitInput():
return $default(_that.name,_that.region,_that.link,_that.wireguard,_that.freedom,_that.sockopt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String region, @JsonKey(includeIfNull: false)  String? link, @JsonKey(includeIfNull: false)  PanelWireGuardInput? wireguard, @JsonKey(includeIfNull: false)  PanelExitFreedom? freedom, @JsonKey(includeIfNull: false)  PanelSockopt? sockopt)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitInput() when $default != null:
return $default(_that.name,_that.region,_that.link,_that.wireguard,_that.freedom,_that.sockopt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PanelExitInput implements PanelExitInput {
  const _PanelExitInput({this.name = '', this.region = '', @JsonKey(includeIfNull: false) this.link, @JsonKey(includeIfNull: false) this.wireguard, @JsonKey(includeIfNull: false) this.freedom, @JsonKey(includeIfNull: false) this.sockopt});
  factory _PanelExitInput.fromJson(Map<String, dynamic> json) => _$PanelExitInputFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  String region;
@override@JsonKey(includeIfNull: false) final  String? link;
@override@JsonKey(includeIfNull: false) final  PanelWireGuardInput? wireguard;
@override@JsonKey(includeIfNull: false) final  PanelExitFreedom? freedom;
@override@JsonKey(includeIfNull: false) final  PanelSockopt? sockopt;

/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitInputCopyWith<_PanelExitInput> get copyWith => __$PanelExitInputCopyWithImpl<_PanelExitInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitInputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitInput&&(identical(other.name, name) || other.name == name)&&(identical(other.region, region) || other.region == region)&&(identical(other.link, link) || other.link == link)&&(identical(other.wireguard, wireguard) || other.wireguard == wireguard)&&(identical(other.freedom, freedom) || other.freedom == freedom)&&(identical(other.sockopt, sockopt) || other.sockopt == sockopt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,region,link,wireguard,freedom,sockopt);
}

@override
String toString() {
    return 'PanelExitInput(name: $name, region: $region, link: $link, wireguard: $wireguard, freedom: $freedom, sockopt: $sockopt)';
}


}

/// @nodoc
abstract mixin class _$PanelExitInputCopyWith<$Res> implements $PanelExitInputCopyWith<$Res> {
  factory _$PanelExitInputCopyWith(_PanelExitInput value, $Res Function(_PanelExitInput) _then) = __$PanelExitInputCopyWithImpl;
@override @useResult
$Res call({
 String name, String region,@JsonKey(includeIfNull: false) String? link,@JsonKey(includeIfNull: false) PanelWireGuardInput? wireguard,@JsonKey(includeIfNull: false) PanelExitFreedom? freedom,@JsonKey(includeIfNull: false) PanelSockopt? sockopt
});


@override $PanelWireGuardInputCopyWith<$Res>? get wireguard;@override $PanelExitFreedomCopyWith<$Res>? get freedom;@override $PanelSockoptCopyWith<$Res>? get sockopt;

}
/// @nodoc
class __$PanelExitInputCopyWithImpl<$Res>
    implements _$PanelExitInputCopyWith<$Res> {
  __$PanelExitInputCopyWithImpl(this._self, this._then);

  final _PanelExitInput _self;
  final $Res Function(_PanelExitInput) _then;

/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? region = null,Object? link = freezed,Object? wireguard = freezed,Object? freedom = freezed,Object? sockopt = freezed,}) {
  return _then(_PanelExitInput(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,region: null == region ? _self.region : region // ignore: cast_nullable_to_non_nullable
as String,link: freezed == link ? _self.link : link // ignore: cast_nullable_to_non_nullable
as String?,wireguard: freezed == wireguard ? _self.wireguard : wireguard // ignore: cast_nullable_to_non_nullable
as PanelWireGuardInput?,freedom: freezed == freedom ? _self.freedom : freedom // ignore: cast_nullable_to_non_nullable
as PanelExitFreedom?,sockopt: freezed == sockopt ? _self.sockopt : sockopt // ignore: cast_nullable_to_non_nullable
as PanelSockopt?,
  ));
}

/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelWireGuardInputCopyWith<$Res>? get wireguard {
    if (_self.wireguard == null) {
    return null;
  }

  return $PanelWireGuardInputCopyWith<$Res>(_self.wireguard!, (value) {
    return _then(_self.copyWith(wireguard: value));
  });
}/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitFreedomCopyWith<$Res>? get freedom {
    if (_self.freedom == null) {
    return null;
  }

  return $PanelExitFreedomCopyWith<$Res>(_self.freedom!, (value) {
    return _then(_self.copyWith(freedom: value));
  });
}/// Create a copy of PanelExitInput
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelSockoptCopyWith<$Res>? get sockopt {
    if (_self.sockopt == null) {
    return null;
  }

  return $PanelSockoptCopyWith<$Res>(_self.sockopt!, (value) {
    return _then(_self.copyWith(sockopt: value));
  });
}
}


/// @nodoc
mixin _$PanelLineRoute {

 int get id; int? get exitId;
/// Create a copy of PanelLineRoute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelLineRouteCopyWith<PanelLineRoute> get copyWith => _$PanelLineRouteCopyWithImpl<PanelLineRoute>(this as PanelLineRoute, _$identity);

  /// Serializes this PanelLineRoute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelLineRoute;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelLineRoute&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.exitId, _this.exitId) || other.exitId == _this.exitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelLineRoute;
  return Object.hash(runtimeType,_this.id,_this.exitId);
}

@override
String toString() {
  final _this = this as PanelLineRoute;
  return 'PanelLineRoute(id: ${_this.id}, exitId: ${_this.exitId})';
}


}

/// @nodoc
abstract mixin class $PanelLineRouteCopyWith<$Res>  {
  factory $PanelLineRouteCopyWith(PanelLineRoute value, $Res Function(PanelLineRoute) _then) = _$PanelLineRouteCopyWithImpl;
@useResult
$Res call({
 int id, int? exitId
});




}
/// @nodoc
class _$PanelLineRouteCopyWithImpl<$Res>
    implements $PanelLineRouteCopyWith<$Res> {
  _$PanelLineRouteCopyWithImpl(this._self, this._then);

  final PanelLineRoute _self;
  final $Res Function(PanelLineRoute) _then;

/// Create a copy of PanelLineRoute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? exitId = freezed,}) {
  return _then(PanelLineRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,exitId: freezed == exitId ? _self.exitId : exitId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelLineRoute].
extension PanelLineRoutePatterns on PanelLineRoute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelLineRoute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelLineRoute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelLineRoute value)  $default,){
final _that = this;
switch (_that) {
case _PanelLineRoute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelLineRoute value)?  $default,){
final _that = this;
switch (_that) {
case _PanelLineRoute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? exitId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelLineRoute() when $default != null:
return $default(_that.id,_that.exitId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? exitId)  $default,) {final _that = this;
switch (_that) {
case _PanelLineRoute():
return $default(_that.id,_that.exitId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? exitId)?  $default,) {final _that = this;
switch (_that) {
case _PanelLineRoute() when $default != null:
return $default(_that.id,_that.exitId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelLineRoute implements PanelLineRoute {
  const _PanelLineRoute({required this.id, this.exitId});
  factory _PanelLineRoute.fromJson(Map<String, dynamic> json) => _$PanelLineRouteFromJson(json);

@override final  int id;
@override final  int? exitId;

/// Create a copy of PanelLineRoute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelLineRouteCopyWith<_PanelLineRoute> get copyWith => __$PanelLineRouteCopyWithImpl<_PanelLineRoute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelLineRouteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelLineRoute&&(identical(other.id, id) || other.id == id)&&(identical(other.exitId, exitId) || other.exitId == exitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,exitId);
}

@override
String toString() {
    return 'PanelLineRoute(id: $id, exitId: $exitId)';
}


}

/// @nodoc
abstract mixin class _$PanelLineRouteCopyWith<$Res> implements $PanelLineRouteCopyWith<$Res> {
  factory _$PanelLineRouteCopyWith(_PanelLineRoute value, $Res Function(_PanelLineRoute) _then) = __$PanelLineRouteCopyWithImpl;
@override @useResult
$Res call({
 int id, int? exitId
});




}
/// @nodoc
class __$PanelLineRouteCopyWithImpl<$Res>
    implements _$PanelLineRouteCopyWith<$Res> {
  __$PanelLineRouteCopyWithImpl(this._self, this._then);

  final _PanelLineRoute _self;
  final $Res Function(_PanelLineRoute) _then;

/// Create a copy of PanelLineRoute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? exitId = freezed,}) {
  return _then(_PanelLineRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,exitId: freezed == exitId ? _self.exitId : exitId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PanelExitRoute {

 int get id; int? get nextId;
/// Create a copy of PanelExitRoute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitRouteCopyWith<PanelExitRoute> get copyWith => _$PanelExitRouteCopyWithImpl<PanelExitRoute>(this as PanelExitRoute, _$identity);

  /// Serializes this PanelExitRoute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitRoute;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitRoute&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.nextId, _this.nextId) || other.nextId == _this.nextId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitRoute;
  return Object.hash(runtimeType,_this.id,_this.nextId);
}

@override
String toString() {
  final _this = this as PanelExitRoute;
  return 'PanelExitRoute(id: ${_this.id}, nextId: ${_this.nextId})';
}


}

/// @nodoc
abstract mixin class $PanelExitRouteCopyWith<$Res>  {
  factory $PanelExitRouteCopyWith(PanelExitRoute value, $Res Function(PanelExitRoute) _then) = _$PanelExitRouteCopyWithImpl;
@useResult
$Res call({
 int id, int? nextId
});




}
/// @nodoc
class _$PanelExitRouteCopyWithImpl<$Res>
    implements $PanelExitRouteCopyWith<$Res> {
  _$PanelExitRouteCopyWithImpl(this._self, this._then);

  final PanelExitRoute _self;
  final $Res Function(PanelExitRoute) _then;

/// Create a copy of PanelExitRoute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? nextId = freezed,}) {
  return _then(PanelExitRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nextId: freezed == nextId ? _self.nextId : nextId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelExitRoute].
extension PanelExitRoutePatterns on PanelExitRoute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitRoute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitRoute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitRoute value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitRoute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitRoute value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitRoute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  int? nextId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitRoute() when $default != null:
return $default(_that.id,_that.nextId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  int? nextId)  $default,) {final _that = this;
switch (_that) {
case _PanelExitRoute():
return $default(_that.id,_that.nextId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  int? nextId)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitRoute() when $default != null:
return $default(_that.id,_that.nextId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitRoute implements PanelExitRoute {
  const _PanelExitRoute({required this.id, this.nextId});
  factory _PanelExitRoute.fromJson(Map<String, dynamic> json) => _$PanelExitRouteFromJson(json);

@override final  int id;
@override final  int? nextId;

/// Create a copy of PanelExitRoute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitRouteCopyWith<_PanelExitRoute> get copyWith => __$PanelExitRouteCopyWithImpl<_PanelExitRoute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitRouteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitRoute&&(identical(other.id, id) || other.id == id)&&(identical(other.nextId, nextId) || other.nextId == nextId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,nextId);
}

@override
String toString() {
    return 'PanelExitRoute(id: $id, nextId: $nextId)';
}


}

/// @nodoc
abstract mixin class _$PanelExitRouteCopyWith<$Res> implements $PanelExitRouteCopyWith<$Res> {
  factory _$PanelExitRouteCopyWith(_PanelExitRoute value, $Res Function(_PanelExitRoute) _then) = __$PanelExitRouteCopyWithImpl;
@override @useResult
$Res call({
 int id, int? nextId
});




}
/// @nodoc
class __$PanelExitRouteCopyWithImpl<$Res>
    implements _$PanelExitRouteCopyWith<$Res> {
  __$PanelExitRouteCopyWithImpl(this._self, this._then);

  final _PanelExitRoute _self;
  final $Res Function(_PanelExitRoute) _then;

/// Create a copy of PanelExitRoute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? nextId = freezed,}) {
  return _then(_PanelExitRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,nextId: freezed == nextId ? _self.nextId : nextId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PanelRouting {

 List<PanelLineRoute> get lines; List<PanelExitRoute> get exits;
/// Create a copy of PanelRouting
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelRoutingCopyWith<PanelRouting> get copyWith => _$PanelRoutingCopyWithImpl<PanelRouting>(this as PanelRouting, _$identity);

  /// Serializes this PanelRouting to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelRouting;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelRouting&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&const DeepCollectionEquality().equals(other.exits, _this.exits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelRouting;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.lines),const DeepCollectionEquality().hash(_this.exits));
}

@override
String toString() {
  final _this = this as PanelRouting;
  return 'PanelRouting(lines: ${_this.lines}, exits: ${_this.exits})';
}


}

/// @nodoc
abstract mixin class $PanelRoutingCopyWith<$Res>  {
  factory $PanelRoutingCopyWith(PanelRouting value, $Res Function(PanelRouting) _then) = _$PanelRoutingCopyWithImpl;
@useResult
$Res call({
 List<PanelLineRoute> lines, List<PanelExitRoute> exits
});




}
/// @nodoc
class _$PanelRoutingCopyWithImpl<$Res>
    implements $PanelRoutingCopyWith<$Res> {
  _$PanelRoutingCopyWithImpl(this._self, this._then);

  final PanelRouting _self;
  final $Res Function(PanelRouting) _then;

/// Create a copy of PanelRouting
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lines = null,Object? exits = null,}) {
  return _then(PanelRouting(
lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<PanelLineRoute>,exits: null == exits ? _self.exits : exits // ignore: cast_nullable_to_non_nullable
as List<PanelExitRoute>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelRouting].
extension PanelRoutingPatterns on PanelRouting {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelRouting value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelRouting() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelRouting value)  $default,){
final _that = this;
switch (_that) {
case _PanelRouting():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelRouting value)?  $default,){
final _that = this;
switch (_that) {
case _PanelRouting() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PanelLineRoute> lines,  List<PanelExitRoute> exits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelRouting() when $default != null:
return $default(_that.lines,_that.exits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PanelLineRoute> lines,  List<PanelExitRoute> exits)  $default,) {final _that = this;
switch (_that) {
case _PanelRouting():
return $default(_that.lines,_that.exits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PanelLineRoute> lines,  List<PanelExitRoute> exits)?  $default,) {final _that = this;
switch (_that) {
case _PanelRouting() when $default != null:
return $default(_that.lines,_that.exits);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PanelRouting implements PanelRouting {
  const _PanelRouting({ List<PanelLineRoute> lines = const [],  List<PanelExitRoute> exits = const []}): _lines = lines,_exits = exits;
  factory _PanelRouting.fromJson(Map<String, dynamic> json) => _$PanelRoutingFromJson(json);

 final  List<PanelLineRoute> _lines;
@override@JsonKey() List<PanelLineRoute> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

 final  List<PanelExitRoute> _exits;
@override@JsonKey() List<PanelExitRoute> get exits {
  if (_exits is EqualUnmodifiableListView) return _exits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exits);
}


/// Create a copy of PanelRouting
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelRoutingCopyWith<_PanelRouting> get copyWith => __$PanelRoutingCopyWithImpl<_PanelRouting>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelRoutingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelRouting&&const DeepCollectionEquality().equals(other.lines, _lines)&&const DeepCollectionEquality().equals(other.exits, _exits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_lines),const DeepCollectionEquality().hash(_exits));
}

@override
String toString() {
    return 'PanelRouting(lines: $lines, exits: $exits)';
}


}

/// @nodoc
abstract mixin class _$PanelRoutingCopyWith<$Res> implements $PanelRoutingCopyWith<$Res> {
  factory _$PanelRoutingCopyWith(_PanelRouting value, $Res Function(_PanelRouting) _then) = __$PanelRoutingCopyWithImpl;
@override @useResult
$Res call({
 List<PanelLineRoute> lines, List<PanelExitRoute> exits
});




}
/// @nodoc
class __$PanelRoutingCopyWithImpl<$Res>
    implements _$PanelRoutingCopyWith<$Res> {
  __$PanelRoutingCopyWithImpl(this._self, this._then);

  final _PanelRouting _self;
  final $Res Function(_PanelRouting) _then;

/// Create a copy of PanelRouting
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lines = null,Object? exits = null,}) {
  return _then(_PanelRouting(
lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<PanelLineRoute>,exits: null == exits ? _self._exits : exits // ignore: cast_nullable_to_non_nullable
as List<PanelExitRoute>,
  ));
}


}


/// @nodoc
mixin _$PanelExitLatency {

 int get id; double? get rttMs; DateTime? get measuredAt; String get unmeasured; String get error;
/// Create a copy of PanelExitLatency
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitLatencyCopyWith<PanelExitLatency> get copyWith => _$PanelExitLatencyCopyWithImpl<PanelExitLatency>(this as PanelExitLatency, _$identity);

  /// Serializes this PanelExitLatency to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitLatency;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitLatency&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.rttMs, _this.rttMs) || other.rttMs == _this.rttMs)&&(identical(other.measuredAt, _this.measuredAt) || other.measuredAt == _this.measuredAt)&&(identical(other.unmeasured, _this.unmeasured) || other.unmeasured == _this.unmeasured)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitLatency;
  return Object.hash(runtimeType,_this.id,_this.rttMs,_this.measuredAt,_this.unmeasured,_this.error);
}

@override
String toString() {
  final _this = this as PanelExitLatency;
  return 'PanelExitLatency(id: ${_this.id}, rttMs: ${_this.rttMs}, measuredAt: ${_this.measuredAt}, unmeasured: ${_this.unmeasured}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $PanelExitLatencyCopyWith<$Res>  {
  factory $PanelExitLatencyCopyWith(PanelExitLatency value, $Res Function(PanelExitLatency) _then) = _$PanelExitLatencyCopyWithImpl;
@useResult
$Res call({
 int id, double? rttMs, DateTime? measuredAt, String unmeasured, String error
});




}
/// @nodoc
class _$PanelExitLatencyCopyWithImpl<$Res>
    implements $PanelExitLatencyCopyWith<$Res> {
  _$PanelExitLatencyCopyWithImpl(this._self, this._then);

  final PanelExitLatency _self;
  final $Res Function(PanelExitLatency) _then;

/// Create a copy of PanelExitLatency
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? rttMs = freezed,Object? measuredAt = freezed,Object? unmeasured = null,Object? error = null,}) {
  return _then(PanelExitLatency(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,rttMs: freezed == rttMs ? _self.rttMs : rttMs // ignore: cast_nullable_to_non_nullable
as double?,measuredAt: freezed == measuredAt ? _self.measuredAt : measuredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unmeasured: null == unmeasured ? _self.unmeasured : unmeasured // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelExitLatency].
extension PanelExitLatencyPatterns on PanelExitLatency {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitLatency value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitLatency() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitLatency value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitLatency():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitLatency value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitLatency() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  double? rttMs,  DateTime? measuredAt,  String unmeasured,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitLatency() when $default != null:
return $default(_that.id,_that.rttMs,_that.measuredAt,_that.unmeasured,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  double? rttMs,  DateTime? measuredAt,  String unmeasured,  String error)  $default,) {final _that = this;
switch (_that) {
case _PanelExitLatency():
return $default(_that.id,_that.rttMs,_that.measuredAt,_that.unmeasured,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  double? rttMs,  DateTime? measuredAt,  String unmeasured,  String error)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitLatency() when $default != null:
return $default(_that.id,_that.rttMs,_that.measuredAt,_that.unmeasured,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitLatency implements PanelExitLatency {
  const _PanelExitLatency({required this.id, this.rttMs, this.measuredAt, this.unmeasured = '', this.error = ''});
  factory _PanelExitLatency.fromJson(Map<String, dynamic> json) => _$PanelExitLatencyFromJson(json);

@override final  int id;
@override final  double? rttMs;
@override final  DateTime? measuredAt;
@override@JsonKey() final  String unmeasured;
@override@JsonKey() final  String error;

/// Create a copy of PanelExitLatency
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitLatencyCopyWith<_PanelExitLatency> get copyWith => __$PanelExitLatencyCopyWithImpl<_PanelExitLatency>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitLatencyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitLatency&&(identical(other.id, id) || other.id == id)&&(identical(other.rttMs, rttMs) || other.rttMs == rttMs)&&(identical(other.measuredAt, measuredAt) || other.measuredAt == measuredAt)&&(identical(other.unmeasured, unmeasured) || other.unmeasured == unmeasured)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,rttMs,measuredAt,unmeasured,error);
}

@override
String toString() {
    return 'PanelExitLatency(id: $id, rttMs: $rttMs, measuredAt: $measuredAt, unmeasured: $unmeasured, error: $error)';
}


}

/// @nodoc
abstract mixin class _$PanelExitLatencyCopyWith<$Res> implements $PanelExitLatencyCopyWith<$Res> {
  factory _$PanelExitLatencyCopyWith(_PanelExitLatency value, $Res Function(_PanelExitLatency) _then) = __$PanelExitLatencyCopyWithImpl;
@override @useResult
$Res call({
 int id, double? rttMs, DateTime? measuredAt, String unmeasured, String error
});




}
/// @nodoc
class __$PanelExitLatencyCopyWithImpl<$Res>
    implements _$PanelExitLatencyCopyWith<$Res> {
  __$PanelExitLatencyCopyWithImpl(this._self, this._then);

  final _PanelExitLatency _self;
  final $Res Function(_PanelExitLatency) _then;

/// Create a copy of PanelExitLatency
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? rttMs = freezed,Object? measuredAt = freezed,Object? unmeasured = null,Object? error = null,}) {
  return _then(_PanelExitLatency(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,rttMs: freezed == rttMs ? _self.rttMs : rttMs // ignore: cast_nullable_to_non_nullable
as double?,measuredAt: freezed == measuredAt ? _self.measuredAt : measuredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unmeasured: null == unmeasured ? _self.unmeasured : unmeasured // ignore: cast_nullable_to_non_nullable
as String,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelExitLatencies {

 bool get refreshing; List<PanelExitLatency> get exits;
/// Create a copy of PanelExitLatencies
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelExitLatenciesCopyWith<PanelExitLatencies> get copyWith => _$PanelExitLatenciesCopyWithImpl<PanelExitLatencies>(this as PanelExitLatencies, _$identity);

  /// Serializes this PanelExitLatencies to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelExitLatencies;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelExitLatencies&&(identical(other.refreshing, _this.refreshing) || other.refreshing == _this.refreshing)&&const DeepCollectionEquality().equals(other.exits, _this.exits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelExitLatencies;
  return Object.hash(runtimeType,_this.refreshing,const DeepCollectionEquality().hash(_this.exits));
}

@override
String toString() {
  final _this = this as PanelExitLatencies;
  return 'PanelExitLatencies(refreshing: ${_this.refreshing}, exits: ${_this.exits})';
}


}

/// @nodoc
abstract mixin class $PanelExitLatenciesCopyWith<$Res>  {
  factory $PanelExitLatenciesCopyWith(PanelExitLatencies value, $Res Function(PanelExitLatencies) _then) = _$PanelExitLatenciesCopyWithImpl;
@useResult
$Res call({
 bool refreshing, List<PanelExitLatency> exits
});




}
/// @nodoc
class _$PanelExitLatenciesCopyWithImpl<$Res>
    implements $PanelExitLatenciesCopyWith<$Res> {
  _$PanelExitLatenciesCopyWithImpl(this._self, this._then);

  final PanelExitLatencies _self;
  final $Res Function(PanelExitLatencies) _then;

/// Create a copy of PanelExitLatencies
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? refreshing = null,Object? exits = null,}) {
  return _then(PanelExitLatencies(
refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,exits: null == exits ? _self.exits : exits // ignore: cast_nullable_to_non_nullable
as List<PanelExitLatency>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelExitLatencies].
extension PanelExitLatenciesPatterns on PanelExitLatencies {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelExitLatencies value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelExitLatencies() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelExitLatencies value)  $default,){
final _that = this;
switch (_that) {
case _PanelExitLatencies():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelExitLatencies value)?  $default,){
final _that = this;
switch (_that) {
case _PanelExitLatencies() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool refreshing,  List<PanelExitLatency> exits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelExitLatencies() when $default != null:
return $default(_that.refreshing,_that.exits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool refreshing,  List<PanelExitLatency> exits)  $default,) {final _that = this;
switch (_that) {
case _PanelExitLatencies():
return $default(_that.refreshing,_that.exits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool refreshing,  List<PanelExitLatency> exits)?  $default,) {final _that = this;
switch (_that) {
case _PanelExitLatencies() when $default != null:
return $default(_that.refreshing,_that.exits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelExitLatencies implements PanelExitLatencies {
  const _PanelExitLatencies({this.refreshing = false,  List<PanelExitLatency> exits = const []}): _exits = exits;
  factory _PanelExitLatencies.fromJson(Map<String, dynamic> json) => _$PanelExitLatenciesFromJson(json);

@override@JsonKey() final  bool refreshing;
 final  List<PanelExitLatency> _exits;
@override@JsonKey() List<PanelExitLatency> get exits {
  if (_exits is EqualUnmodifiableListView) return _exits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_exits);
}


/// Create a copy of PanelExitLatencies
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelExitLatenciesCopyWith<_PanelExitLatencies> get copyWith => __$PanelExitLatenciesCopyWithImpl<_PanelExitLatencies>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelExitLatenciesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelExitLatencies&&(identical(other.refreshing, refreshing) || other.refreshing == refreshing)&&const DeepCollectionEquality().equals(other.exits, _exits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,refreshing,const DeepCollectionEquality().hash(_exits));
}

@override
String toString() {
    return 'PanelExitLatencies(refreshing: $refreshing, exits: $exits)';
}


}

/// @nodoc
abstract mixin class _$PanelExitLatenciesCopyWith<$Res> implements $PanelExitLatenciesCopyWith<$Res> {
  factory _$PanelExitLatenciesCopyWith(_PanelExitLatencies value, $Res Function(_PanelExitLatencies) _then) = __$PanelExitLatenciesCopyWithImpl;
@override @useResult
$Res call({
 bool refreshing, List<PanelExitLatency> exits
});




}
/// @nodoc
class __$PanelExitLatenciesCopyWithImpl<$Res>
    implements _$PanelExitLatenciesCopyWith<$Res> {
  __$PanelExitLatenciesCopyWithImpl(this._self, this._then);

  final _PanelExitLatencies _self;
  final $Res Function(_PanelExitLatencies) _then;

/// Create a copy of PanelExitLatencies
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? refreshing = null,Object? exits = null,}) {
  return _then(_PanelExitLatencies(
refreshing: null == refreshing ? _self.refreshing : refreshing // ignore: cast_nullable_to_non_nullable
as bool,exits: null == exits ? _self._exits : exits // ignore: cast_nullable_to_non_nullable
as List<PanelExitLatency>,
  ));
}


}


/// @nodoc
mixin _$PanelRule {

 int get id; String get name; bool get enabled; List<int>? get clientIds; List<int>? get lineIds; List<String> get domains; List<String> get ips; String get network; List<String> get protocols; List<String> get sources; String get action; int? get exitId; DateTime? get createdAt;
/// Create a copy of PanelRule
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelRuleCopyWith<PanelRule> get copyWith => _$PanelRuleCopyWithImpl<PanelRule>(this as PanelRule, _$identity);

  /// Serializes this PanelRule to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelRule;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelRule&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.clientIds, _this.clientIds)&&const DeepCollectionEquality().equals(other.lineIds, _this.lineIds)&&const DeepCollectionEquality().equals(other.domains, _this.domains)&&const DeepCollectionEquality().equals(other.ips, _this.ips)&&(identical(other.network, _this.network) || other.network == _this.network)&&const DeepCollectionEquality().equals(other.protocols, _this.protocols)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.exitId, _this.exitId) || other.exitId == _this.exitId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelRule;
  return Object.hash(runtimeType,_this.id,_this.name,_this.enabled,const DeepCollectionEquality().hash(_this.clientIds),const DeepCollectionEquality().hash(_this.lineIds),const DeepCollectionEquality().hash(_this.domains),const DeepCollectionEquality().hash(_this.ips),_this.network,const DeepCollectionEquality().hash(_this.protocols),const DeepCollectionEquality().hash(_this.sources),_this.action,_this.exitId,_this.createdAt);
}

@override
String toString() {
  final _this = this as PanelRule;
  return 'PanelRule(id: ${_this.id}, name: ${_this.name}, enabled: ${_this.enabled}, clientIds: ${_this.clientIds}, lineIds: ${_this.lineIds}, domains: ${_this.domains}, ips: ${_this.ips}, network: ${_this.network}, protocols: ${_this.protocols}, sources: ${_this.sources}, action: ${_this.action}, exitId: ${_this.exitId}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $PanelRuleCopyWith<$Res>  {
  factory $PanelRuleCopyWith(PanelRule value, $Res Function(PanelRule) _then) = _$PanelRuleCopyWithImpl;
@useResult
$Res call({
 int id, String name, bool enabled, List<int>? clientIds, List<int>? lineIds, List<String> domains, List<String> ips, String network, List<String> protocols, List<String> sources, String action, int? exitId, DateTime? createdAt
});




}
/// @nodoc
class _$PanelRuleCopyWithImpl<$Res>
    implements $PanelRuleCopyWith<$Res> {
  _$PanelRuleCopyWithImpl(this._self, this._then);

  final PanelRule _self;
  final $Res Function(PanelRule) _then;

/// Create a copy of PanelRule
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? clientIds = freezed,Object? lineIds = freezed,Object? domains = null,Object? ips = null,Object? network = null,Object? protocols = null,Object? sources = null,Object? action = null,Object? exitId = freezed,Object? createdAt = freezed,}) {
  return _then(PanelRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,clientIds: freezed == clientIds ? _self.clientIds : clientIds // ignore: cast_nullable_to_non_nullable
as List<int>?,lineIds: freezed == lineIds ? _self.lineIds : lineIds // ignore: cast_nullable_to_non_nullable
as List<int>?,domains: null == domains ? _self.domains : domains // ignore: cast_nullable_to_non_nullable
as List<String>,ips: null == ips ? _self.ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,protocols: null == protocols ? _self.protocols : protocols // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,exitId: freezed == exitId ? _self.exitId : exitId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelRule].
extension PanelRulePatterns on PanelRule {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelRule value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelRule() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelRule value)  $default,){
final _that = this;
switch (_that) {
case _PanelRule():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelRule value)?  $default,){
final _that = this;
switch (_that) {
case _PanelRule() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  bool enabled,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains,  List<String> ips,  String network,  List<String> protocols,  List<String> sources,  String action,  int? exitId,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelRule() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.clientIds,_that.lineIds,_that.domains,_that.ips,_that.network,_that.protocols,_that.sources,_that.action,_that.exitId,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  bool enabled,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains,  List<String> ips,  String network,  List<String> protocols,  List<String> sources,  String action,  int? exitId,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _PanelRule():
return $default(_that.id,_that.name,_that.enabled,_that.clientIds,_that.lineIds,_that.domains,_that.ips,_that.network,_that.protocols,_that.sources,_that.action,_that.exitId,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  bool enabled,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains,  List<String> ips,  String network,  List<String> protocols,  List<String> sources,  String action,  int? exitId,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PanelRule() when $default != null:
return $default(_that.id,_that.name,_that.enabled,_that.clientIds,_that.lineIds,_that.domains,_that.ips,_that.network,_that.protocols,_that.sources,_that.action,_that.exitId,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelRule implements PanelRule {
  const _PanelRule({required this.id, this.name = '', this.enabled = true,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains = const [],  List<String> ips = const [], this.network = '',  List<String> protocols = const [],  List<String> sources = const [], this.action = 'direct', this.exitId, this.createdAt}): _clientIds = clientIds,_lineIds = lineIds,_domains = domains,_ips = ips,_protocols = protocols,_sources = sources;
  factory _PanelRule.fromJson(Map<String, dynamic> json) => _$PanelRuleFromJson(json);

@override final  int id;
@override@JsonKey() final  String name;
@override@JsonKey() final  bool enabled;
 final  List<int>? _clientIds;
@override List<int>? get clientIds {
  final value = _clientIds;
  if (value == null) return null;
  if (_clientIds is EqualUnmodifiableListView) return _clientIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int>? _lineIds;
@override List<int>? get lineIds {
  final value = _lineIds;
  if (value == null) return null;
  if (_lineIds is EqualUnmodifiableListView) return _lineIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String> _domains;
@override@JsonKey() List<String> get domains {
  if (_domains is EqualUnmodifiableListView) return _domains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_domains);
}

 final  List<String> _ips;
@override@JsonKey() List<String> get ips {
  if (_ips is EqualUnmodifiableListView) return _ips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ips);
}

@override@JsonKey() final  String network;
 final  List<String> _protocols;
@override@JsonKey() List<String> get protocols {
  if (_protocols is EqualUnmodifiableListView) return _protocols;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_protocols);
}

 final  List<String> _sources;
@override@JsonKey() List<String> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

@override@JsonKey() final  String action;
@override final  int? exitId;
@override final  DateTime? createdAt;

/// Create a copy of PanelRule
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelRuleCopyWith<_PanelRule> get copyWith => __$PanelRuleCopyWithImpl<_PanelRule>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelRuleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelRule&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.clientIds, _clientIds)&&const DeepCollectionEquality().equals(other.lineIds, _lineIds)&&const DeepCollectionEquality().equals(other.domains, _domains)&&const DeepCollectionEquality().equals(other.ips, _ips)&&(identical(other.network, network) || other.network == network)&&const DeepCollectionEquality().equals(other.protocols, _protocols)&&const DeepCollectionEquality().equals(other.sources, _sources)&&(identical(other.action, action) || other.action == action)&&(identical(other.exitId, exitId) || other.exitId == exitId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,enabled,const DeepCollectionEquality().hash(_clientIds),const DeepCollectionEquality().hash(_lineIds),const DeepCollectionEquality().hash(_domains),const DeepCollectionEquality().hash(_ips),network,const DeepCollectionEquality().hash(_protocols),const DeepCollectionEquality().hash(_sources),action,exitId,createdAt);
}

@override
String toString() {
    return 'PanelRule(id: $id, name: $name, enabled: $enabled, clientIds: $clientIds, lineIds: $lineIds, domains: $domains, ips: $ips, network: $network, protocols: $protocols, sources: $sources, action: $action, exitId: $exitId, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PanelRuleCopyWith<$Res> implements $PanelRuleCopyWith<$Res> {
  factory _$PanelRuleCopyWith(_PanelRule value, $Res Function(_PanelRule) _then) = __$PanelRuleCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, bool enabled, List<int>? clientIds, List<int>? lineIds, List<String> domains, List<String> ips, String network, List<String> protocols, List<String> sources, String action, int? exitId, DateTime? createdAt
});




}
/// @nodoc
class __$PanelRuleCopyWithImpl<$Res>
    implements _$PanelRuleCopyWith<$Res> {
  __$PanelRuleCopyWithImpl(this._self, this._then);

  final _PanelRule _self;
  final $Res Function(_PanelRule) _then;

/// Create a copy of PanelRule
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? enabled = null,Object? clientIds = freezed,Object? lineIds = freezed,Object? domains = null,Object? ips = null,Object? network = null,Object? protocols = null,Object? sources = null,Object? action = null,Object? exitId = freezed,Object? createdAt = freezed,}) {
  return _then(_PanelRule(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,clientIds: freezed == clientIds ? _self._clientIds : clientIds // ignore: cast_nullable_to_non_nullable
as List<int>?,lineIds: freezed == lineIds ? _self._lineIds : lineIds // ignore: cast_nullable_to_non_nullable
as List<int>?,domains: null == domains ? _self._domains : domains // ignore: cast_nullable_to_non_nullable
as List<String>,ips: null == ips ? _self._ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,protocols: null == protocols ? _self._protocols : protocols // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,exitId: freezed == exitId ? _self.exitId : exitId // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PanelRuleInput {

 String get name; bool get enabled; List<int>? get clientIds; List<int>? get lineIds; List<String> get domains; List<String> get ips; String get network; List<String> get protocols; List<String> get sources; String get action; int? get exitId;
/// Create a copy of PanelRuleInput
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelRuleInputCopyWith<PanelRuleInput> get copyWith => _$PanelRuleInputCopyWithImpl<PanelRuleInput>(this as PanelRuleInput, _$identity);

  /// Serializes this PanelRuleInput to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelRuleInput;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelRuleInput&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&const DeepCollectionEquality().equals(other.clientIds, _this.clientIds)&&const DeepCollectionEquality().equals(other.lineIds, _this.lineIds)&&const DeepCollectionEquality().equals(other.domains, _this.domains)&&const DeepCollectionEquality().equals(other.ips, _this.ips)&&(identical(other.network, _this.network) || other.network == _this.network)&&const DeepCollectionEquality().equals(other.protocols, _this.protocols)&&const DeepCollectionEquality().equals(other.sources, _this.sources)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.exitId, _this.exitId) || other.exitId == _this.exitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelRuleInput;
  return Object.hash(runtimeType,_this.name,_this.enabled,const DeepCollectionEquality().hash(_this.clientIds),const DeepCollectionEquality().hash(_this.lineIds),const DeepCollectionEquality().hash(_this.domains),const DeepCollectionEquality().hash(_this.ips),_this.network,const DeepCollectionEquality().hash(_this.protocols),const DeepCollectionEquality().hash(_this.sources),_this.action,_this.exitId);
}

@override
String toString() {
  final _this = this as PanelRuleInput;
  return 'PanelRuleInput(name: ${_this.name}, enabled: ${_this.enabled}, clientIds: ${_this.clientIds}, lineIds: ${_this.lineIds}, domains: ${_this.domains}, ips: ${_this.ips}, network: ${_this.network}, protocols: ${_this.protocols}, sources: ${_this.sources}, action: ${_this.action}, exitId: ${_this.exitId})';
}


}

/// @nodoc
abstract mixin class $PanelRuleInputCopyWith<$Res>  {
  factory $PanelRuleInputCopyWith(PanelRuleInput value, $Res Function(PanelRuleInput) _then) = _$PanelRuleInputCopyWithImpl;
@useResult
$Res call({
 String name, bool enabled, List<int>? clientIds, List<int>? lineIds, List<String> domains, List<String> ips, String network, List<String> protocols, List<String> sources, String action, int? exitId
});




}
/// @nodoc
class _$PanelRuleInputCopyWithImpl<$Res>
    implements $PanelRuleInputCopyWith<$Res> {
  _$PanelRuleInputCopyWithImpl(this._self, this._then);

  final PanelRuleInput _self;
  final $Res Function(PanelRuleInput) _then;

/// Create a copy of PanelRuleInput
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? enabled = null,Object? clientIds = freezed,Object? lineIds = freezed,Object? domains = null,Object? ips = null,Object? network = null,Object? protocols = null,Object? sources = null,Object? action = null,Object? exitId = freezed,}) {
  return _then(PanelRuleInput(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,clientIds: freezed == clientIds ? _self.clientIds : clientIds // ignore: cast_nullable_to_non_nullable
as List<int>?,lineIds: freezed == lineIds ? _self.lineIds : lineIds // ignore: cast_nullable_to_non_nullable
as List<int>?,domains: null == domains ? _self.domains : domains // ignore: cast_nullable_to_non_nullable
as List<String>,ips: null == ips ? _self.ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,protocols: null == protocols ? _self.protocols : protocols // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,exitId: freezed == exitId ? _self.exitId : exitId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelRuleInput].
extension PanelRuleInputPatterns on PanelRuleInput {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelRuleInput value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelRuleInput() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelRuleInput value)  $default,){
final _that = this;
switch (_that) {
case _PanelRuleInput():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelRuleInput value)?  $default,){
final _that = this;
switch (_that) {
case _PanelRuleInput() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  bool enabled,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains,  List<String> ips,  String network,  List<String> protocols,  List<String> sources,  String action,  int? exitId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelRuleInput() when $default != null:
return $default(_that.name,_that.enabled,_that.clientIds,_that.lineIds,_that.domains,_that.ips,_that.network,_that.protocols,_that.sources,_that.action,_that.exitId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  bool enabled,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains,  List<String> ips,  String network,  List<String> protocols,  List<String> sources,  String action,  int? exitId)  $default,) {final _that = this;
switch (_that) {
case _PanelRuleInput():
return $default(_that.name,_that.enabled,_that.clientIds,_that.lineIds,_that.domains,_that.ips,_that.network,_that.protocols,_that.sources,_that.action,_that.exitId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  bool enabled,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains,  List<String> ips,  String network,  List<String> protocols,  List<String> sources,  String action,  int? exitId)?  $default,) {final _that = this;
switch (_that) {
case _PanelRuleInput() when $default != null:
return $default(_that.name,_that.enabled,_that.clientIds,_that.lineIds,_that.domains,_that.ips,_that.network,_that.protocols,_that.sources,_that.action,_that.exitId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelRuleInput implements PanelRuleInput {
  const _PanelRuleInput({this.name = '', this.enabled = true,  List<int>? clientIds,  List<int>? lineIds,  List<String> domains = const [],  List<String> ips = const [], this.network = '',  List<String> protocols = const [],  List<String> sources = const [], this.action = 'direct', this.exitId}): _clientIds = clientIds,_lineIds = lineIds,_domains = domains,_ips = ips,_protocols = protocols,_sources = sources;
  factory _PanelRuleInput.fromJson(Map<String, dynamic> json) => _$PanelRuleInputFromJson(json);

@override@JsonKey() final  String name;
@override@JsonKey() final  bool enabled;
 final  List<int>? _clientIds;
@override List<int>? get clientIds {
  final value = _clientIds;
  if (value == null) return null;
  if (_clientIds is EqualUnmodifiableListView) return _clientIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<int>? _lineIds;
@override List<int>? get lineIds {
  final value = _lineIds;
  if (value == null) return null;
  if (_lineIds is EqualUnmodifiableListView) return _lineIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

 final  List<String> _domains;
@override@JsonKey() List<String> get domains {
  if (_domains is EqualUnmodifiableListView) return _domains;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_domains);
}

 final  List<String> _ips;
@override@JsonKey() List<String> get ips {
  if (_ips is EqualUnmodifiableListView) return _ips;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ips);
}

@override@JsonKey() final  String network;
 final  List<String> _protocols;
@override@JsonKey() List<String> get protocols {
  if (_protocols is EqualUnmodifiableListView) return _protocols;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_protocols);
}

 final  List<String> _sources;
@override@JsonKey() List<String> get sources {
  if (_sources is EqualUnmodifiableListView) return _sources;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sources);
}

@override@JsonKey() final  String action;
@override final  int? exitId;

/// Create a copy of PanelRuleInput
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelRuleInputCopyWith<_PanelRuleInput> get copyWith => __$PanelRuleInputCopyWithImpl<_PanelRuleInput>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelRuleInputToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelRuleInput&&(identical(other.name, name) || other.name == name)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&const DeepCollectionEquality().equals(other.clientIds, _clientIds)&&const DeepCollectionEquality().equals(other.lineIds, _lineIds)&&const DeepCollectionEquality().equals(other.domains, _domains)&&const DeepCollectionEquality().equals(other.ips, _ips)&&(identical(other.network, network) || other.network == network)&&const DeepCollectionEquality().equals(other.protocols, _protocols)&&const DeepCollectionEquality().equals(other.sources, _sources)&&(identical(other.action, action) || other.action == action)&&(identical(other.exitId, exitId) || other.exitId == exitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,name,enabled,const DeepCollectionEquality().hash(_clientIds),const DeepCollectionEquality().hash(_lineIds),const DeepCollectionEquality().hash(_domains),const DeepCollectionEquality().hash(_ips),network,const DeepCollectionEquality().hash(_protocols),const DeepCollectionEquality().hash(_sources),action,exitId);
}

@override
String toString() {
    return 'PanelRuleInput(name: $name, enabled: $enabled, clientIds: $clientIds, lineIds: $lineIds, domains: $domains, ips: $ips, network: $network, protocols: $protocols, sources: $sources, action: $action, exitId: $exitId)';
}


}

/// @nodoc
abstract mixin class _$PanelRuleInputCopyWith<$Res> implements $PanelRuleInputCopyWith<$Res> {
  factory _$PanelRuleInputCopyWith(_PanelRuleInput value, $Res Function(_PanelRuleInput) _then) = __$PanelRuleInputCopyWithImpl;
@override @useResult
$Res call({
 String name, bool enabled, List<int>? clientIds, List<int>? lineIds, List<String> domains, List<String> ips, String network, List<String> protocols, List<String> sources, String action, int? exitId
});




}
/// @nodoc
class __$PanelRuleInputCopyWithImpl<$Res>
    implements _$PanelRuleInputCopyWith<$Res> {
  __$PanelRuleInputCopyWithImpl(this._self, this._then);

  final _PanelRuleInput _self;
  final $Res Function(_PanelRuleInput) _then;

/// Create a copy of PanelRuleInput
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? enabled = null,Object? clientIds = freezed,Object? lineIds = freezed,Object? domains = null,Object? ips = null,Object? network = null,Object? protocols = null,Object? sources = null,Object? action = null,Object? exitId = freezed,}) {
  return _then(_PanelRuleInput(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,clientIds: freezed == clientIds ? _self._clientIds : clientIds // ignore: cast_nullable_to_non_nullable
as List<int>?,lineIds: freezed == lineIds ? _self._lineIds : lineIds // ignore: cast_nullable_to_non_nullable
as List<int>?,domains: null == domains ? _self._domains : domains // ignore: cast_nullable_to_non_nullable
as List<String>,ips: null == ips ? _self._ips : ips // ignore: cast_nullable_to_non_nullable
as List<String>,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,protocols: null == protocols ? _self._protocols : protocols // ignore: cast_nullable_to_non_nullable
as List<String>,sources: null == sources ? _self._sources : sources // ignore: cast_nullable_to_non_nullable
as List<String>,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,exitId: freezed == exitId ? _self.exitId : exitId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PanelRules {

 List<PanelRule> get rules; int? get fallbackExitId;
/// Create a copy of PanelRules
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelRulesCopyWith<PanelRules> get copyWith => _$PanelRulesCopyWithImpl<PanelRules>(this as PanelRules, _$identity);

  /// Serializes this PanelRules to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelRules;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelRules&&const DeepCollectionEquality().equals(other.rules, _this.rules)&&(identical(other.fallbackExitId, _this.fallbackExitId) || other.fallbackExitId == _this.fallbackExitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelRules;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.rules),_this.fallbackExitId);
}

@override
String toString() {
  final _this = this as PanelRules;
  return 'PanelRules(rules: ${_this.rules}, fallbackExitId: ${_this.fallbackExitId})';
}


}

/// @nodoc
abstract mixin class $PanelRulesCopyWith<$Res>  {
  factory $PanelRulesCopyWith(PanelRules value, $Res Function(PanelRules) _then) = _$PanelRulesCopyWithImpl;
@useResult
$Res call({
 List<PanelRule> rules, int? fallbackExitId
});




}
/// @nodoc
class _$PanelRulesCopyWithImpl<$Res>
    implements $PanelRulesCopyWith<$Res> {
  _$PanelRulesCopyWithImpl(this._self, this._then);

  final PanelRules _self;
  final $Res Function(PanelRules) _then;

/// Create a copy of PanelRules
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rules = null,Object? fallbackExitId = freezed,}) {
  return _then(PanelRules(
rules: null == rules ? _self.rules : rules // ignore: cast_nullable_to_non_nullable
as List<PanelRule>,fallbackExitId: freezed == fallbackExitId ? _self.fallbackExitId : fallbackExitId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelRules].
extension PanelRulesPatterns on PanelRules {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelRules value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelRules() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelRules value)  $default,){
final _that = this;
switch (_that) {
case _PanelRules():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelRules value)?  $default,){
final _that = this;
switch (_that) {
case _PanelRules() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PanelRule> rules,  int? fallbackExitId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelRules() when $default != null:
return $default(_that.rules,_that.fallbackExitId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PanelRule> rules,  int? fallbackExitId)  $default,) {final _that = this;
switch (_that) {
case _PanelRules():
return $default(_that.rules,_that.fallbackExitId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PanelRule> rules,  int? fallbackExitId)?  $default,) {final _that = this;
switch (_that) {
case _PanelRules() when $default != null:
return $default(_that.rules,_that.fallbackExitId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelRules implements PanelRules {
  const _PanelRules({ List<PanelRule> rules = const [], this.fallbackExitId}): _rules = rules;
  factory _PanelRules.fromJson(Map<String, dynamic> json) => _$PanelRulesFromJson(json);

 final  List<PanelRule> _rules;
@override@JsonKey() List<PanelRule> get rules {
  if (_rules is EqualUnmodifiableListView) return _rules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rules);
}

@override final  int? fallbackExitId;

/// Create a copy of PanelRules
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelRulesCopyWith<_PanelRules> get copyWith => __$PanelRulesCopyWithImpl<_PanelRules>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelRulesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelRules&&const DeepCollectionEquality().equals(other.rules, _rules)&&(identical(other.fallbackExitId, fallbackExitId) || other.fallbackExitId == fallbackExitId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_rules),fallbackExitId);
}

@override
String toString() {
    return 'PanelRules(rules: $rules, fallbackExitId: $fallbackExitId)';
}


}

/// @nodoc
abstract mixin class _$PanelRulesCopyWith<$Res> implements $PanelRulesCopyWith<$Res> {
  factory _$PanelRulesCopyWith(_PanelRules value, $Res Function(_PanelRules) _then) = __$PanelRulesCopyWithImpl;
@override @useResult
$Res call({
 List<PanelRule> rules, int? fallbackExitId
});




}
/// @nodoc
class __$PanelRulesCopyWithImpl<$Res>
    implements _$PanelRulesCopyWith<$Res> {
  __$PanelRulesCopyWithImpl(this._self, this._then);

  final _PanelRules _self;
  final $Res Function(_PanelRules) _then;

/// Create a copy of PanelRules
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rules = null,Object? fallbackExitId = freezed,}) {
  return _then(_PanelRules(
rules: null == rules ? _self._rules : rules // ignore: cast_nullable_to_non_nullable
as List<PanelRule>,fallbackExitId: freezed == fallbackExitId ? _self.fallbackExitId : fallbackExitId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}


/// @nodoc
mixin _$PanelRemoteLine {

 int get id; String get name; DateTime? get createdAt; PanelExitSummary get summary;
/// Create a copy of PanelRemoteLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelRemoteLineCopyWith<PanelRemoteLine> get copyWith => _$PanelRemoteLineCopyWithImpl<PanelRemoteLine>(this as PanelRemoteLine, _$identity);

  /// Serializes this PanelRemoteLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelRemoteLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelRemoteLine&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.summary, _this.summary) || other.summary == _this.summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelRemoteLine;
  return Object.hash(runtimeType,_this.id,_this.name,_this.createdAt,_this.summary);
}

@override
String toString() {
  final _this = this as PanelRemoteLine;
  return 'PanelRemoteLine(id: ${_this.id}, name: ${_this.name}, createdAt: ${_this.createdAt}, summary: ${_this.summary})';
}


}

/// @nodoc
abstract mixin class $PanelRemoteLineCopyWith<$Res>  {
  factory $PanelRemoteLineCopyWith(PanelRemoteLine value, $Res Function(PanelRemoteLine) _then) = _$PanelRemoteLineCopyWithImpl;
@useResult
$Res call({
 int id, String name, DateTime? createdAt, PanelExitSummary summary
});


$PanelExitSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class _$PanelRemoteLineCopyWithImpl<$Res>
    implements $PanelRemoteLineCopyWith<$Res> {
  _$PanelRemoteLineCopyWithImpl(this._self, this._then);

  final PanelRemoteLine _self;
  final $Res Function(PanelRemoteLine) _then;

/// Create a copy of PanelRemoteLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? createdAt = freezed,Object? summary = null,}) {
  return _then(PanelRemoteLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PanelExitSummary,
  ));
}
/// Create a copy of PanelRemoteLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<$Res> get summary {
  
  return $PanelExitSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelRemoteLine].
extension PanelRemoteLinePatterns on PanelRemoteLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelRemoteLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelRemoteLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelRemoteLine value)  $default,){
final _that = this;
switch (_that) {
case _PanelRemoteLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelRemoteLine value)?  $default,){
final _that = this;
switch (_that) {
case _PanelRemoteLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  String name,  DateTime? createdAt,  PanelExitSummary summary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelRemoteLine() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.summary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  String name,  DateTime? createdAt,  PanelExitSummary summary)  $default,) {final _that = this;
switch (_that) {
case _PanelRemoteLine():
return $default(_that.id,_that.name,_that.createdAt,_that.summary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  String name,  DateTime? createdAt,  PanelExitSummary summary)?  $default,) {final _that = this;
switch (_that) {
case _PanelRemoteLine() when $default != null:
return $default(_that.id,_that.name,_that.createdAt,_that.summary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelRemoteLine implements PanelRemoteLine {
  const _PanelRemoteLine({required this.id, this.name = '', this.createdAt, this.summary = const PanelExitSummary()});
  factory _PanelRemoteLine.fromJson(Map<String, dynamic> json) => _$PanelRemoteLineFromJson(json);

@override final  int id;
@override@JsonKey() final  String name;
@override final  DateTime? createdAt;
@override@JsonKey() final  PanelExitSummary summary;

/// Create a copy of PanelRemoteLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelRemoteLineCopyWith<_PanelRemoteLine> get copyWith => __$PanelRemoteLineCopyWithImpl<_PanelRemoteLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelRemoteLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelRemoteLine&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.summary, summary) || other.summary == summary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,createdAt,summary);
}

@override
String toString() {
    return 'PanelRemoteLine(id: $id, name: $name, createdAt: $createdAt, summary: $summary)';
}


}

/// @nodoc
abstract mixin class _$PanelRemoteLineCopyWith<$Res> implements $PanelRemoteLineCopyWith<$Res> {
  factory _$PanelRemoteLineCopyWith(_PanelRemoteLine value, $Res Function(_PanelRemoteLine) _then) = __$PanelRemoteLineCopyWithImpl;
@override @useResult
$Res call({
 int id, String name, DateTime? createdAt, PanelExitSummary summary
});


@override $PanelExitSummaryCopyWith<$Res> get summary;

}
/// @nodoc
class __$PanelRemoteLineCopyWithImpl<$Res>
    implements _$PanelRemoteLineCopyWith<$Res> {
  __$PanelRemoteLineCopyWithImpl(this._self, this._then);

  final _PanelRemoteLine _self;
  final $Res Function(_PanelRemoteLine) _then;

/// Create a copy of PanelRemoteLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? createdAt = freezed,Object? summary = null,}) {
  return _then(_PanelRemoteLine(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as PanelExitSummary,
  ));
}

/// Create a copy of PanelRemoteLine
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelExitSummaryCopyWith<$Res> get summary {
  
  return $PanelExitSummaryCopyWith<$Res>(_self.summary, (value) {
    return _then(_self.copyWith(summary: value));
  });
}
}


/// @nodoc
mixin _$PanelSmtp {

 String get host; int get port; String get security; String get username;@JsonKey(includeToJson: false) bool get passwordSet; String get password; String get from; String get to;
/// Create a copy of PanelSmtp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelSmtpCopyWith<PanelSmtp> get copyWith => _$PanelSmtpCopyWithImpl<PanelSmtp>(this as PanelSmtp, _$identity);

  /// Serializes this PanelSmtp to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelSmtp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelSmtp&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.security, _this.security) || other.security == _this.security)&&(identical(other.username, _this.username) || other.username == _this.username)&&(identical(other.passwordSet, _this.passwordSet) || other.passwordSet == _this.passwordSet)&&(identical(other.password, _this.password) || other.password == _this.password)&&(identical(other.from, _this.from) || other.from == _this.from)&&(identical(other.to, _this.to) || other.to == _this.to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelSmtp;
  return Object.hash(runtimeType,_this.host,_this.port,_this.security,_this.username,_this.passwordSet,_this.password,_this.from,_this.to);
}

@override
String toString() {
  final _this = this as PanelSmtp;
  return 'PanelSmtp(host: ${_this.host}, port: ${_this.port}, security: ${_this.security}, username: ${_this.username}, passwordSet: ${_this.passwordSet}, password: ${_this.password}, from: ${_this.from}, to: ${_this.to})';
}


}

/// @nodoc
abstract mixin class $PanelSmtpCopyWith<$Res>  {
  factory $PanelSmtpCopyWith(PanelSmtp value, $Res Function(PanelSmtp) _then) = _$PanelSmtpCopyWithImpl;
@useResult
$Res call({
 String host, int port, String security, String username,@JsonKey(includeToJson: false) bool passwordSet, String password, String from, String to
});




}
/// @nodoc
class _$PanelSmtpCopyWithImpl<$Res>
    implements $PanelSmtpCopyWith<$Res> {
  _$PanelSmtpCopyWithImpl(this._self, this._then);

  final PanelSmtp _self;
  final $Res Function(PanelSmtp) _then;

/// Create a copy of PanelSmtp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? host = null,Object? port = null,Object? security = null,Object? username = null,Object? passwordSet = null,Object? password = null,Object? from = null,Object? to = null,}) {
  return _then(PanelSmtp(
host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,security: null == security ? _self.security : security // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,passwordSet: null == passwordSet ? _self.passwordSet : passwordSet // ignore: cast_nullable_to_non_nullable
as bool,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelSmtp].
extension PanelSmtpPatterns on PanelSmtp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelSmtp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelSmtp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelSmtp value)  $default,){
final _that = this;
switch (_that) {
case _PanelSmtp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelSmtp value)?  $default,){
final _that = this;
switch (_that) {
case _PanelSmtp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String host,  int port,  String security,  String username, @JsonKey(includeToJson: false)  bool passwordSet,  String password,  String from,  String to)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelSmtp() when $default != null:
return $default(_that.host,_that.port,_that.security,_that.username,_that.passwordSet,_that.password,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String host,  int port,  String security,  String username, @JsonKey(includeToJson: false)  bool passwordSet,  String password,  String from,  String to)  $default,) {final _that = this;
switch (_that) {
case _PanelSmtp():
return $default(_that.host,_that.port,_that.security,_that.username,_that.passwordSet,_that.password,_that.from,_that.to);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String host,  int port,  String security,  String username, @JsonKey(includeToJson: false)  bool passwordSet,  String password,  String from,  String to)?  $default,) {final _that = this;
switch (_that) {
case _PanelSmtp() when $default != null:
return $default(_that.host,_that.port,_that.security,_that.username,_that.passwordSet,_that.password,_that.from,_that.to);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelSmtp implements PanelSmtp {
  const _PanelSmtp({this.host = '', this.port = 587, this.security = 'starttls', this.username = '', @JsonKey(includeToJson: false) this.passwordSet = false, this.password = '', this.from = '', this.to = ''});
  factory _PanelSmtp.fromJson(Map<String, dynamic> json) => _$PanelSmtpFromJson(json);

@override@JsonKey() final  String host;
@override@JsonKey() final  int port;
@override@JsonKey() final  String security;
@override@JsonKey() final  String username;
@override@JsonKey(includeToJson: false) final  bool passwordSet;
@override@JsonKey() final  String password;
@override@JsonKey() final  String from;
@override@JsonKey() final  String to;

/// Create a copy of PanelSmtp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelSmtpCopyWith<_PanelSmtp> get copyWith => __$PanelSmtpCopyWithImpl<_PanelSmtp>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelSmtpToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelSmtp&&(identical(other.host, host) || other.host == host)&&(identical(other.port, port) || other.port == port)&&(identical(other.security, security) || other.security == security)&&(identical(other.username, username) || other.username == username)&&(identical(other.passwordSet, passwordSet) || other.passwordSet == passwordSet)&&(identical(other.password, password) || other.password == password)&&(identical(other.from, from) || other.from == from)&&(identical(other.to, to) || other.to == to));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,host,port,security,username,passwordSet,password,from,to);
}

@override
String toString() {
    return 'PanelSmtp(host: $host, port: $port, security: $security, username: $username, passwordSet: $passwordSet, password: $password, from: $from, to: $to)';
}


}

/// @nodoc
abstract mixin class _$PanelSmtpCopyWith<$Res> implements $PanelSmtpCopyWith<$Res> {
  factory _$PanelSmtpCopyWith(_PanelSmtp value, $Res Function(_PanelSmtp) _then) = __$PanelSmtpCopyWithImpl;
@override @useResult
$Res call({
 String host, int port, String security, String username,@JsonKey(includeToJson: false) bool passwordSet, String password, String from, String to
});




}
/// @nodoc
class __$PanelSmtpCopyWithImpl<$Res>
    implements _$PanelSmtpCopyWith<$Res> {
  __$PanelSmtpCopyWithImpl(this._self, this._then);

  final _PanelSmtp _self;
  final $Res Function(_PanelSmtp) _then;

/// Create a copy of PanelSmtp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? host = null,Object? port = null,Object? security = null,Object? username = null,Object? passwordSet = null,Object? password = null,Object? from = null,Object? to = null,}) {
  return _then(_PanelSmtp(
host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,security: null == security ? _self.security : security // ignore: cast_nullable_to_non_nullable
as String,username: null == username ? _self.username : username // ignore: cast_nullable_to_non_nullable
as String,passwordSet: null == passwordSet ? _self.passwordSet : passwordSet // ignore: cast_nullable_to_non_nullable
as bool,password: null == password ? _self.password : password // ignore: cast_nullable_to_non_nullable
as String,from: null == from ? _self.from : from // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelReachConfig {

 bool get enabled; int get intervalMinutes; int get confirmRounds; PanelSmtp get smtp;/// Mails when disk or memory runs low, whether or not [enabled].
 bool get hostAlerts;
/// Create a copy of PanelReachConfig
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelReachConfigCopyWith<PanelReachConfig> get copyWith => _$PanelReachConfigCopyWithImpl<PanelReachConfig>(this as PanelReachConfig, _$identity);

  /// Serializes this PanelReachConfig to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelReachConfig;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelReachConfig&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.intervalMinutes, _this.intervalMinutes) || other.intervalMinutes == _this.intervalMinutes)&&(identical(other.confirmRounds, _this.confirmRounds) || other.confirmRounds == _this.confirmRounds)&&(identical(other.smtp, _this.smtp) || other.smtp == _this.smtp)&&(identical(other.hostAlerts, _this.hostAlerts) || other.hostAlerts == _this.hostAlerts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelReachConfig;
  return Object.hash(runtimeType,_this.enabled,_this.intervalMinutes,_this.confirmRounds,_this.smtp,_this.hostAlerts);
}

@override
String toString() {
  final _this = this as PanelReachConfig;
  return 'PanelReachConfig(enabled: ${_this.enabled}, intervalMinutes: ${_this.intervalMinutes}, confirmRounds: ${_this.confirmRounds}, smtp: ${_this.smtp}, hostAlerts: ${_this.hostAlerts})';
}


}

/// @nodoc
abstract mixin class $PanelReachConfigCopyWith<$Res>  {
  factory $PanelReachConfigCopyWith(PanelReachConfig value, $Res Function(PanelReachConfig) _then) = _$PanelReachConfigCopyWithImpl;
@useResult
$Res call({
 bool enabled, int intervalMinutes, int confirmRounds, PanelSmtp smtp, bool hostAlerts
});


$PanelSmtpCopyWith<$Res> get smtp;

}
/// @nodoc
class _$PanelReachConfigCopyWithImpl<$Res>
    implements $PanelReachConfigCopyWith<$Res> {
  _$PanelReachConfigCopyWithImpl(this._self, this._then);

  final PanelReachConfig _self;
  final $Res Function(PanelReachConfig) _then;

/// Create a copy of PanelReachConfig
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? intervalMinutes = null,Object? confirmRounds = null,Object? smtp = null,Object? hostAlerts = null,}) {
  return _then(PanelReachConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,intervalMinutes: null == intervalMinutes ? _self.intervalMinutes : intervalMinutes // ignore: cast_nullable_to_non_nullable
as int,confirmRounds: null == confirmRounds ? _self.confirmRounds : confirmRounds // ignore: cast_nullable_to_non_nullable
as int,smtp: null == smtp ? _self.smtp : smtp // ignore: cast_nullable_to_non_nullable
as PanelSmtp,hostAlerts: null == hostAlerts ? _self.hostAlerts : hostAlerts // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of PanelReachConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelSmtpCopyWith<$Res> get smtp {
  
  return $PanelSmtpCopyWith<$Res>(_self.smtp, (value) {
    return _then(_self.copyWith(smtp: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelReachConfig].
extension PanelReachConfigPatterns on PanelReachConfig {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelReachConfig value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelReachConfig() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelReachConfig value)  $default,){
final _that = this;
switch (_that) {
case _PanelReachConfig():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelReachConfig value)?  $default,){
final _that = this;
switch (_that) {
case _PanelReachConfig() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int intervalMinutes,  int confirmRounds,  PanelSmtp smtp,  bool hostAlerts)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelReachConfig() when $default != null:
return $default(_that.enabled,_that.intervalMinutes,_that.confirmRounds,_that.smtp,_that.hostAlerts);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int intervalMinutes,  int confirmRounds,  PanelSmtp smtp,  bool hostAlerts)  $default,) {final _that = this;
switch (_that) {
case _PanelReachConfig():
return $default(_that.enabled,_that.intervalMinutes,_that.confirmRounds,_that.smtp,_that.hostAlerts);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int intervalMinutes,  int confirmRounds,  PanelSmtp smtp,  bool hostAlerts)?  $default,) {final _that = this;
switch (_that) {
case _PanelReachConfig() when $default != null:
return $default(_that.enabled,_that.intervalMinutes,_that.confirmRounds,_that.smtp,_that.hostAlerts);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _PanelReachConfig implements PanelReachConfig {
  const _PanelReachConfig({this.enabled = false, this.intervalMinutes = 30, this.confirmRounds = 2, this.smtp = const PanelSmtp(), this.hostAlerts = false});
  factory _PanelReachConfig.fromJson(Map<String, dynamic> json) => _$PanelReachConfigFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  int intervalMinutes;
@override@JsonKey() final  int confirmRounds;
@override@JsonKey() final  PanelSmtp smtp;
/// Mails when disk or memory runs low, whether or not [enabled].
@override@JsonKey() final  bool hostAlerts;

/// Create a copy of PanelReachConfig
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelReachConfigCopyWith<_PanelReachConfig> get copyWith => __$PanelReachConfigCopyWithImpl<_PanelReachConfig>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelReachConfigToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelReachConfig&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.intervalMinutes, intervalMinutes) || other.intervalMinutes == intervalMinutes)&&(identical(other.confirmRounds, confirmRounds) || other.confirmRounds == confirmRounds)&&(identical(other.smtp, smtp) || other.smtp == smtp)&&(identical(other.hostAlerts, hostAlerts) || other.hostAlerts == hostAlerts));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,intervalMinutes,confirmRounds,smtp,hostAlerts);
}

@override
String toString() {
    return 'PanelReachConfig(enabled: $enabled, intervalMinutes: $intervalMinutes, confirmRounds: $confirmRounds, smtp: $smtp, hostAlerts: $hostAlerts)';
}


}

/// @nodoc
abstract mixin class _$PanelReachConfigCopyWith<$Res> implements $PanelReachConfigCopyWith<$Res> {
  factory _$PanelReachConfigCopyWith(_PanelReachConfig value, $Res Function(_PanelReachConfig) _then) = __$PanelReachConfigCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int intervalMinutes, int confirmRounds, PanelSmtp smtp, bool hostAlerts
});


@override $PanelSmtpCopyWith<$Res> get smtp;

}
/// @nodoc
class __$PanelReachConfigCopyWithImpl<$Res>
    implements _$PanelReachConfigCopyWith<$Res> {
  __$PanelReachConfigCopyWithImpl(this._self, this._then);

  final _PanelReachConfig _self;
  final $Res Function(_PanelReachConfig) _then;

/// Create a copy of PanelReachConfig
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? intervalMinutes = null,Object? confirmRounds = null,Object? smtp = null,Object? hostAlerts = null,}) {
  return _then(_PanelReachConfig(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,intervalMinutes: null == intervalMinutes ? _self.intervalMinutes : intervalMinutes // ignore: cast_nullable_to_non_nullable
as int,confirmRounds: null == confirmRounds ? _self.confirmRounds : confirmRounds // ignore: cast_nullable_to_non_nullable
as int,smtp: null == smtp ? _self.smtp : smtp // ignore: cast_nullable_to_non_nullable
as PanelSmtp,hostAlerts: null == hostAlerts ? _self.hostAlerts : hostAlerts // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of PanelReachConfig
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelSmtpCopyWith<$Res> get smtp {
  
  return $PanelSmtpCopyWith<$Res>(_self.smtp, (value) {
    return _then(_self.copyWith(smtp: value));
  });
}
}


/// @nodoc
mixin _$PanelReachTarget {

 int get lineId; String get lineName; String get protocol; String get host; int get port; bool get ipOnly; String get verdict; DateTime? get since; String get lastResult; int get chinaReached; int get chinaAnswered; int get controlReached; int get controlAnswered;
/// Create a copy of PanelReachTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelReachTargetCopyWith<PanelReachTarget> get copyWith => _$PanelReachTargetCopyWithImpl<PanelReachTarget>(this as PanelReachTarget, _$identity);

  /// Serializes this PanelReachTarget to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelReachTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelReachTarget&&(identical(other.lineId, _this.lineId) || other.lineId == _this.lineId)&&(identical(other.lineName, _this.lineName) || other.lineName == _this.lineName)&&(identical(other.protocol, _this.protocol) || other.protocol == _this.protocol)&&(identical(other.host, _this.host) || other.host == _this.host)&&(identical(other.port, _this.port) || other.port == _this.port)&&(identical(other.ipOnly, _this.ipOnly) || other.ipOnly == _this.ipOnly)&&(identical(other.verdict, _this.verdict) || other.verdict == _this.verdict)&&(identical(other.since, _this.since) || other.since == _this.since)&&(identical(other.lastResult, _this.lastResult) || other.lastResult == _this.lastResult)&&(identical(other.chinaReached, _this.chinaReached) || other.chinaReached == _this.chinaReached)&&(identical(other.chinaAnswered, _this.chinaAnswered) || other.chinaAnswered == _this.chinaAnswered)&&(identical(other.controlReached, _this.controlReached) || other.controlReached == _this.controlReached)&&(identical(other.controlAnswered, _this.controlAnswered) || other.controlAnswered == _this.controlAnswered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelReachTarget;
  return Object.hash(runtimeType,_this.lineId,_this.lineName,_this.protocol,_this.host,_this.port,_this.ipOnly,_this.verdict,_this.since,_this.lastResult,_this.chinaReached,_this.chinaAnswered,_this.controlReached,_this.controlAnswered);
}

@override
String toString() {
  final _this = this as PanelReachTarget;
  return 'PanelReachTarget(lineId: ${_this.lineId}, lineName: ${_this.lineName}, protocol: ${_this.protocol}, host: ${_this.host}, port: ${_this.port}, ipOnly: ${_this.ipOnly}, verdict: ${_this.verdict}, since: ${_this.since}, lastResult: ${_this.lastResult}, chinaReached: ${_this.chinaReached}, chinaAnswered: ${_this.chinaAnswered}, controlReached: ${_this.controlReached}, controlAnswered: ${_this.controlAnswered})';
}


}

/// @nodoc
abstract mixin class $PanelReachTargetCopyWith<$Res>  {
  factory $PanelReachTargetCopyWith(PanelReachTarget value, $Res Function(PanelReachTarget) _then) = _$PanelReachTargetCopyWithImpl;
@useResult
$Res call({
 int lineId, String lineName, String protocol, String host, int port, bool ipOnly, String verdict, DateTime? since, String lastResult, int chinaReached, int chinaAnswered, int controlReached, int controlAnswered
});




}
/// @nodoc
class _$PanelReachTargetCopyWithImpl<$Res>
    implements $PanelReachTargetCopyWith<$Res> {
  _$PanelReachTargetCopyWithImpl(this._self, this._then);

  final PanelReachTarget _self;
  final $Res Function(PanelReachTarget) _then;

/// Create a copy of PanelReachTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? lineId = null,Object? lineName = null,Object? protocol = null,Object? host = null,Object? port = null,Object? ipOnly = null,Object? verdict = null,Object? since = freezed,Object? lastResult = null,Object? chinaReached = null,Object? chinaAnswered = null,Object? controlReached = null,Object? controlAnswered = null,}) {
  return _then(PanelReachTarget(
lineId: null == lineId ? _self.lineId : lineId // ignore: cast_nullable_to_non_nullable
as int,lineName: null == lineName ? _self.lineName : lineName // ignore: cast_nullable_to_non_nullable
as String,protocol: null == protocol ? _self.protocol : protocol // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,ipOnly: null == ipOnly ? _self.ipOnly : ipOnly // ignore: cast_nullable_to_non_nullable
as bool,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as String,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,lastResult: null == lastResult ? _self.lastResult : lastResult // ignore: cast_nullable_to_non_nullable
as String,chinaReached: null == chinaReached ? _self.chinaReached : chinaReached // ignore: cast_nullable_to_non_nullable
as int,chinaAnswered: null == chinaAnswered ? _self.chinaAnswered : chinaAnswered // ignore: cast_nullable_to_non_nullable
as int,controlReached: null == controlReached ? _self.controlReached : controlReached // ignore: cast_nullable_to_non_nullable
as int,controlAnswered: null == controlAnswered ? _self.controlAnswered : controlAnswered // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelReachTarget].
extension PanelReachTargetPatterns on PanelReachTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelReachTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelReachTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelReachTarget value)  $default,){
final _that = this;
switch (_that) {
case _PanelReachTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelReachTarget value)?  $default,){
final _that = this;
switch (_that) {
case _PanelReachTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int lineId,  String lineName,  String protocol,  String host,  int port,  bool ipOnly,  String verdict,  DateTime? since,  String lastResult,  int chinaReached,  int chinaAnswered,  int controlReached,  int controlAnswered)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelReachTarget() when $default != null:
return $default(_that.lineId,_that.lineName,_that.protocol,_that.host,_that.port,_that.ipOnly,_that.verdict,_that.since,_that.lastResult,_that.chinaReached,_that.chinaAnswered,_that.controlReached,_that.controlAnswered);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int lineId,  String lineName,  String protocol,  String host,  int port,  bool ipOnly,  String verdict,  DateTime? since,  String lastResult,  int chinaReached,  int chinaAnswered,  int controlReached,  int controlAnswered)  $default,) {final _that = this;
switch (_that) {
case _PanelReachTarget():
return $default(_that.lineId,_that.lineName,_that.protocol,_that.host,_that.port,_that.ipOnly,_that.verdict,_that.since,_that.lastResult,_that.chinaReached,_that.chinaAnswered,_that.controlReached,_that.controlAnswered);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int lineId,  String lineName,  String protocol,  String host,  int port,  bool ipOnly,  String verdict,  DateTime? since,  String lastResult,  int chinaReached,  int chinaAnswered,  int controlReached,  int controlAnswered)?  $default,) {final _that = this;
switch (_that) {
case _PanelReachTarget() when $default != null:
return $default(_that.lineId,_that.lineName,_that.protocol,_that.host,_that.port,_that.ipOnly,_that.verdict,_that.since,_that.lastResult,_that.chinaReached,_that.chinaAnswered,_that.controlReached,_that.controlAnswered);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelReachTarget implements PanelReachTarget {
  const _PanelReachTarget({this.lineId = 0, this.lineName = '', this.protocol = '', this.host = '', this.port = 0, this.ipOnly = false, this.verdict = 'unknown', this.since, this.lastResult = '', this.chinaReached = 0, this.chinaAnswered = 0, this.controlReached = 0, this.controlAnswered = 0});
  factory _PanelReachTarget.fromJson(Map<String, dynamic> json) => _$PanelReachTargetFromJson(json);

@override@JsonKey() final  int lineId;
@override@JsonKey() final  String lineName;
@override@JsonKey() final  String protocol;
@override@JsonKey() final  String host;
@override@JsonKey() final  int port;
@override@JsonKey() final  bool ipOnly;
@override@JsonKey() final  String verdict;
@override final  DateTime? since;
@override@JsonKey() final  String lastResult;
@override@JsonKey() final  int chinaReached;
@override@JsonKey() final  int chinaAnswered;
@override@JsonKey() final  int controlReached;
@override@JsonKey() final  int controlAnswered;

/// Create a copy of PanelReachTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelReachTargetCopyWith<_PanelReachTarget> get copyWith => __$PanelReachTargetCopyWithImpl<_PanelReachTarget>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelReachTargetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelReachTarget&&(identical(other.lineId, lineId) || other.lineId == lineId)&&(identical(other.lineName, lineName) || other.lineName == lineName)&&(identical(other.protocol, protocol) || other.protocol == protocol)&&(identical(other.host, host) || other.host == host)&&(identical(other.port, port) || other.port == port)&&(identical(other.ipOnly, ipOnly) || other.ipOnly == ipOnly)&&(identical(other.verdict, verdict) || other.verdict == verdict)&&(identical(other.since, since) || other.since == since)&&(identical(other.lastResult, lastResult) || other.lastResult == lastResult)&&(identical(other.chinaReached, chinaReached) || other.chinaReached == chinaReached)&&(identical(other.chinaAnswered, chinaAnswered) || other.chinaAnswered == chinaAnswered)&&(identical(other.controlReached, controlReached) || other.controlReached == controlReached)&&(identical(other.controlAnswered, controlAnswered) || other.controlAnswered == controlAnswered));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,lineId,lineName,protocol,host,port,ipOnly,verdict,since,lastResult,chinaReached,chinaAnswered,controlReached,controlAnswered);
}

@override
String toString() {
    return 'PanelReachTarget(lineId: $lineId, lineName: $lineName, protocol: $protocol, host: $host, port: $port, ipOnly: $ipOnly, verdict: $verdict, since: $since, lastResult: $lastResult, chinaReached: $chinaReached, chinaAnswered: $chinaAnswered, controlReached: $controlReached, controlAnswered: $controlAnswered)';
}


}

/// @nodoc
abstract mixin class _$PanelReachTargetCopyWith<$Res> implements $PanelReachTargetCopyWith<$Res> {
  factory _$PanelReachTargetCopyWith(_PanelReachTarget value, $Res Function(_PanelReachTarget) _then) = __$PanelReachTargetCopyWithImpl;
@override @useResult
$Res call({
 int lineId, String lineName, String protocol, String host, int port, bool ipOnly, String verdict, DateTime? since, String lastResult, int chinaReached, int chinaAnswered, int controlReached, int controlAnswered
});




}
/// @nodoc
class __$PanelReachTargetCopyWithImpl<$Res>
    implements _$PanelReachTargetCopyWith<$Res> {
  __$PanelReachTargetCopyWithImpl(this._self, this._then);

  final _PanelReachTarget _self;
  final $Res Function(_PanelReachTarget) _then;

/// Create a copy of PanelReachTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? lineId = null,Object? lineName = null,Object? protocol = null,Object? host = null,Object? port = null,Object? ipOnly = null,Object? verdict = null,Object? since = freezed,Object? lastResult = null,Object? chinaReached = null,Object? chinaAnswered = null,Object? controlReached = null,Object? controlAnswered = null,}) {
  return _then(_PanelReachTarget(
lineId: null == lineId ? _self.lineId : lineId // ignore: cast_nullable_to_non_nullable
as int,lineName: null == lineName ? _self.lineName : lineName // ignore: cast_nullable_to_non_nullable
as String,protocol: null == protocol ? _self.protocol : protocol // ignore: cast_nullable_to_non_nullable
as String,host: null == host ? _self.host : host // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,ipOnly: null == ipOnly ? _self.ipOnly : ipOnly // ignore: cast_nullable_to_non_nullable
as bool,verdict: null == verdict ? _self.verdict : verdict // ignore: cast_nullable_to_non_nullable
as String,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,lastResult: null == lastResult ? _self.lastResult : lastResult // ignore: cast_nullable_to_non_nullable
as String,chinaReached: null == chinaReached ? _self.chinaReached : chinaReached // ignore: cast_nullable_to_non_nullable
as int,chinaAnswered: null == chinaAnswered ? _self.chinaAnswered : chinaAnswered // ignore: cast_nullable_to_non_nullable
as int,controlReached: null == controlReached ? _self.controlReached : controlReached // ignore: cast_nullable_to_non_nullable
as int,controlAnswered: null == controlAnswered ? _self.controlAnswered : controlAnswered // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelReachStatus {

 bool get enabled; bool get configured; bool get running; DateTime? get lastCheckAt; DateTime? get nextCheckAt; String get lastError; String get lastErrorDetail; String get alertError; List<PanelReachTarget> get targets;
/// Create a copy of PanelReachStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelReachStatusCopyWith<PanelReachStatus> get copyWith => _$PanelReachStatusCopyWithImpl<PanelReachStatus>(this as PanelReachStatus, _$identity);

  /// Serializes this PanelReachStatus to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelReachStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelReachStatus&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.configured, _this.configured) || other.configured == _this.configured)&&(identical(other.running, _this.running) || other.running == _this.running)&&(identical(other.lastCheckAt, _this.lastCheckAt) || other.lastCheckAt == _this.lastCheckAt)&&(identical(other.nextCheckAt, _this.nextCheckAt) || other.nextCheckAt == _this.nextCheckAt)&&(identical(other.lastError, _this.lastError) || other.lastError == _this.lastError)&&(identical(other.lastErrorDetail, _this.lastErrorDetail) || other.lastErrorDetail == _this.lastErrorDetail)&&(identical(other.alertError, _this.alertError) || other.alertError == _this.alertError)&&const DeepCollectionEquality().equals(other.targets, _this.targets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelReachStatus;
  return Object.hash(runtimeType,_this.enabled,_this.configured,_this.running,_this.lastCheckAt,_this.nextCheckAt,_this.lastError,_this.lastErrorDetail,_this.alertError,const DeepCollectionEquality().hash(_this.targets));
}

@override
String toString() {
  final _this = this as PanelReachStatus;
  return 'PanelReachStatus(enabled: ${_this.enabled}, configured: ${_this.configured}, running: ${_this.running}, lastCheckAt: ${_this.lastCheckAt}, nextCheckAt: ${_this.nextCheckAt}, lastError: ${_this.lastError}, lastErrorDetail: ${_this.lastErrorDetail}, alertError: ${_this.alertError}, targets: ${_this.targets})';
}


}

/// @nodoc
abstract mixin class $PanelReachStatusCopyWith<$Res>  {
  factory $PanelReachStatusCopyWith(PanelReachStatus value, $Res Function(PanelReachStatus) _then) = _$PanelReachStatusCopyWithImpl;
@useResult
$Res call({
 bool enabled, bool configured, bool running, DateTime? lastCheckAt, DateTime? nextCheckAt, String lastError, String lastErrorDetail, String alertError, List<PanelReachTarget> targets
});




}
/// @nodoc
class _$PanelReachStatusCopyWithImpl<$Res>
    implements $PanelReachStatusCopyWith<$Res> {
  _$PanelReachStatusCopyWithImpl(this._self, this._then);

  final PanelReachStatus _self;
  final $Res Function(PanelReachStatus) _then;

/// Create a copy of PanelReachStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? configured = null,Object? running = null,Object? lastCheckAt = freezed,Object? nextCheckAt = freezed,Object? lastError = null,Object? lastErrorDetail = null,Object? alertError = null,Object? targets = null,}) {
  return _then(PanelReachStatus(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,configured: null == configured ? _self.configured : configured // ignore: cast_nullable_to_non_nullable
as bool,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,lastCheckAt: freezed == lastCheckAt ? _self.lastCheckAt : lastCheckAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextCheckAt: freezed == nextCheckAt ? _self.nextCheckAt : nextCheckAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastError: null == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String,lastErrorDetail: null == lastErrorDetail ? _self.lastErrorDetail : lastErrorDetail // ignore: cast_nullable_to_non_nullable
as String,alertError: null == alertError ? _self.alertError : alertError // ignore: cast_nullable_to_non_nullable
as String,targets: null == targets ? _self.targets : targets // ignore: cast_nullable_to_non_nullable
as List<PanelReachTarget>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelReachStatus].
extension PanelReachStatusPatterns on PanelReachStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelReachStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelReachStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelReachStatus value)  $default,){
final _that = this;
switch (_that) {
case _PanelReachStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelReachStatus value)?  $default,){
final _that = this;
switch (_that) {
case _PanelReachStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  bool configured,  bool running,  DateTime? lastCheckAt,  DateTime? nextCheckAt,  String lastError,  String lastErrorDetail,  String alertError,  List<PanelReachTarget> targets)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelReachStatus() when $default != null:
return $default(_that.enabled,_that.configured,_that.running,_that.lastCheckAt,_that.nextCheckAt,_that.lastError,_that.lastErrorDetail,_that.alertError,_that.targets);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  bool configured,  bool running,  DateTime? lastCheckAt,  DateTime? nextCheckAt,  String lastError,  String lastErrorDetail,  String alertError,  List<PanelReachTarget> targets)  $default,) {final _that = this;
switch (_that) {
case _PanelReachStatus():
return $default(_that.enabled,_that.configured,_that.running,_that.lastCheckAt,_that.nextCheckAt,_that.lastError,_that.lastErrorDetail,_that.alertError,_that.targets);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  bool configured,  bool running,  DateTime? lastCheckAt,  DateTime? nextCheckAt,  String lastError,  String lastErrorDetail,  String alertError,  List<PanelReachTarget> targets)?  $default,) {final _that = this;
switch (_that) {
case _PanelReachStatus() when $default != null:
return $default(_that.enabled,_that.configured,_that.running,_that.lastCheckAt,_that.nextCheckAt,_that.lastError,_that.lastErrorDetail,_that.alertError,_that.targets);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelReachStatus implements PanelReachStatus {
  const _PanelReachStatus({this.enabled = false, this.configured = false, this.running = false, this.lastCheckAt, this.nextCheckAt, this.lastError = '', this.lastErrorDetail = '', this.alertError = '',  List<PanelReachTarget> targets = const []}): _targets = targets;
  factory _PanelReachStatus.fromJson(Map<String, dynamic> json) => _$PanelReachStatusFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  bool configured;
@override@JsonKey() final  bool running;
@override final  DateTime? lastCheckAt;
@override final  DateTime? nextCheckAt;
@override@JsonKey() final  String lastError;
@override@JsonKey() final  String lastErrorDetail;
@override@JsonKey() final  String alertError;
 final  List<PanelReachTarget> _targets;
@override@JsonKey() List<PanelReachTarget> get targets {
  if (_targets is EqualUnmodifiableListView) return _targets;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_targets);
}


/// Create a copy of PanelReachStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelReachStatusCopyWith<_PanelReachStatus> get copyWith => __$PanelReachStatusCopyWithImpl<_PanelReachStatus>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelReachStatusToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelReachStatus&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.configured, configured) || other.configured == configured)&&(identical(other.running, running) || other.running == running)&&(identical(other.lastCheckAt, lastCheckAt) || other.lastCheckAt == lastCheckAt)&&(identical(other.nextCheckAt, nextCheckAt) || other.nextCheckAt == nextCheckAt)&&(identical(other.lastError, lastError) || other.lastError == lastError)&&(identical(other.lastErrorDetail, lastErrorDetail) || other.lastErrorDetail == lastErrorDetail)&&(identical(other.alertError, alertError) || other.alertError == alertError)&&const DeepCollectionEquality().equals(other.targets, _targets));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,configured,running,lastCheckAt,nextCheckAt,lastError,lastErrorDetail,alertError,const DeepCollectionEquality().hash(_targets));
}

@override
String toString() {
    return 'PanelReachStatus(enabled: $enabled, configured: $configured, running: $running, lastCheckAt: $lastCheckAt, nextCheckAt: $nextCheckAt, lastError: $lastError, lastErrorDetail: $lastErrorDetail, alertError: $alertError, targets: $targets)';
}


}

/// @nodoc
abstract mixin class _$PanelReachStatusCopyWith<$Res> implements $PanelReachStatusCopyWith<$Res> {
  factory _$PanelReachStatusCopyWith(_PanelReachStatus value, $Res Function(_PanelReachStatus) _then) = __$PanelReachStatusCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, bool configured, bool running, DateTime? lastCheckAt, DateTime? nextCheckAt, String lastError, String lastErrorDetail, String alertError, List<PanelReachTarget> targets
});




}
/// @nodoc
class __$PanelReachStatusCopyWithImpl<$Res>
    implements _$PanelReachStatusCopyWith<$Res> {
  __$PanelReachStatusCopyWithImpl(this._self, this._then);

  final _PanelReachStatus _self;
  final $Res Function(_PanelReachStatus) _then;

/// Create a copy of PanelReachStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? configured = null,Object? running = null,Object? lastCheckAt = freezed,Object? nextCheckAt = freezed,Object? lastError = null,Object? lastErrorDetail = null,Object? alertError = null,Object? targets = null,}) {
  return _then(_PanelReachStatus(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,configured: null == configured ? _self.configured : configured // ignore: cast_nullable_to_non_nullable
as bool,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as bool,lastCheckAt: freezed == lastCheckAt ? _self.lastCheckAt : lastCheckAt // ignore: cast_nullable_to_non_nullable
as DateTime?,nextCheckAt: freezed == nextCheckAt ? _self.nextCheckAt : nextCheckAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastError: null == lastError ? _self.lastError : lastError // ignore: cast_nullable_to_non_nullable
as String,lastErrorDetail: null == lastErrorDetail ? _self.lastErrorDetail : lastErrorDetail // ignore: cast_nullable_to_non_nullable
as String,alertError: null == alertError ? _self.alertError : alertError // ignore: cast_nullable_to_non_nullable
as String,targets: null == targets ? _self._targets : targets // ignore: cast_nullable_to_non_nullable
as List<PanelReachTarget>,
  ));
}


}


/// @nodoc
mixin _$PanelTestEmail {

 bool get sent; String get error;
/// Create a copy of PanelTestEmail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelTestEmailCopyWith<PanelTestEmail> get copyWith => _$PanelTestEmailCopyWithImpl<PanelTestEmail>(this as PanelTestEmail, _$identity);

  /// Serializes this PanelTestEmail to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelTestEmail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelTestEmail&&(identical(other.sent, _this.sent) || other.sent == _this.sent)&&(identical(other.error, _this.error) || other.error == _this.error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelTestEmail;
  return Object.hash(runtimeType,_this.sent,_this.error);
}

@override
String toString() {
  final _this = this as PanelTestEmail;
  return 'PanelTestEmail(sent: ${_this.sent}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $PanelTestEmailCopyWith<$Res>  {
  factory $PanelTestEmailCopyWith(PanelTestEmail value, $Res Function(PanelTestEmail) _then) = _$PanelTestEmailCopyWithImpl;
@useResult
$Res call({
 bool sent, String error
});




}
/// @nodoc
class _$PanelTestEmailCopyWithImpl<$Res>
    implements $PanelTestEmailCopyWith<$Res> {
  _$PanelTestEmailCopyWithImpl(this._self, this._then);

  final PanelTestEmail _self;
  final $Res Function(PanelTestEmail) _then;

/// Create a copy of PanelTestEmail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sent = null,Object? error = null,}) {
  return _then(PanelTestEmail(
sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelTestEmail].
extension PanelTestEmailPatterns on PanelTestEmail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelTestEmail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelTestEmail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelTestEmail value)  $default,){
final _that = this;
switch (_that) {
case _PanelTestEmail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelTestEmail value)?  $default,){
final _that = this;
switch (_that) {
case _PanelTestEmail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool sent,  String error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelTestEmail() when $default != null:
return $default(_that.sent,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool sent,  String error)  $default,) {final _that = this;
switch (_that) {
case _PanelTestEmail():
return $default(_that.sent,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool sent,  String error)?  $default,) {final _that = this;
switch (_that) {
case _PanelTestEmail() when $default != null:
return $default(_that.sent,_that.error);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelTestEmail implements PanelTestEmail {
  const _PanelTestEmail({this.sent = false, this.error = ''});
  factory _PanelTestEmail.fromJson(Map<String, dynamic> json) => _$PanelTestEmailFromJson(json);

@override@JsonKey() final  bool sent;
@override@JsonKey() final  String error;

/// Create a copy of PanelTestEmail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelTestEmailCopyWith<_PanelTestEmail> get copyWith => __$PanelTestEmailCopyWithImpl<_PanelTestEmail>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelTestEmailToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelTestEmail&&(identical(other.sent, sent) || other.sent == sent)&&(identical(other.error, error) || other.error == error));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sent,error);
}

@override
String toString() {
    return 'PanelTestEmail(sent: $sent, error: $error)';
}


}

/// @nodoc
abstract mixin class _$PanelTestEmailCopyWith<$Res> implements $PanelTestEmailCopyWith<$Res> {
  factory _$PanelTestEmailCopyWith(_PanelTestEmail value, $Res Function(_PanelTestEmail) _then) = __$PanelTestEmailCopyWithImpl;
@override @useResult
$Res call({
 bool sent, String error
});




}
/// @nodoc
class __$PanelTestEmailCopyWithImpl<$Res>
    implements _$PanelTestEmailCopyWith<$Res> {
  __$PanelTestEmailCopyWithImpl(this._self, this._then);

  final _PanelTestEmail _self;
  final $Res Function(_PanelTestEmail) _then;

/// Create a copy of PanelTestEmail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sent = null,Object? error = null,}) {
  return _then(_PanelTestEmail(
sent: null == sent ? _self.sent : sent // ignore: cast_nullable_to_non_nullable
as bool,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelAttackKindCount {

 String get kind; int get hits; int get sources; DateTime? get firstAt; DateTime? get lastAt;
/// Create a copy of PanelAttackKindCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackKindCountCopyWith<PanelAttackKindCount> get copyWith => _$PanelAttackKindCountCopyWithImpl<PanelAttackKindCount>(this as PanelAttackKindCount, _$identity);

  /// Serializes this PanelAttackKindCount to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackKindCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackKindCount&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.hits, _this.hits) || other.hits == _this.hits)&&(identical(other.sources, _this.sources) || other.sources == _this.sources)&&(identical(other.firstAt, _this.firstAt) || other.firstAt == _this.firstAt)&&(identical(other.lastAt, _this.lastAt) || other.lastAt == _this.lastAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackKindCount;
  return Object.hash(runtimeType,_this.kind,_this.hits,_this.sources,_this.firstAt,_this.lastAt);
}

@override
String toString() {
  final _this = this as PanelAttackKindCount;
  return 'PanelAttackKindCount(kind: ${_this.kind}, hits: ${_this.hits}, sources: ${_this.sources}, firstAt: ${_this.firstAt}, lastAt: ${_this.lastAt})';
}


}

/// @nodoc
abstract mixin class $PanelAttackKindCountCopyWith<$Res>  {
  factory $PanelAttackKindCountCopyWith(PanelAttackKindCount value, $Res Function(PanelAttackKindCount) _then) = _$PanelAttackKindCountCopyWithImpl;
@useResult
$Res call({
 String kind, int hits, int sources, DateTime? firstAt, DateTime? lastAt
});




}
/// @nodoc
class _$PanelAttackKindCountCopyWithImpl<$Res>
    implements $PanelAttackKindCountCopyWith<$Res> {
  _$PanelAttackKindCountCopyWithImpl(this._self, this._then);

  final PanelAttackKindCount _self;
  final $Res Function(PanelAttackKindCount) _then;

/// Create a copy of PanelAttackKindCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? hits = null,Object? sources = null,Object? firstAt = freezed,Object? lastAt = freezed,}) {
  return _then(PanelAttackKindCount(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,firstAt: freezed == firstAt ? _self.firstAt : firstAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAt: freezed == lastAt ? _self.lastAt : lastAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackKindCount].
extension PanelAttackKindCountPatterns on PanelAttackKindCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackKindCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackKindCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackKindCount value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackKindCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackKindCount value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackKindCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  int hits,  int sources,  DateTime? firstAt,  DateTime? lastAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackKindCount() when $default != null:
return $default(_that.kind,_that.hits,_that.sources,_that.firstAt,_that.lastAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  int hits,  int sources,  DateTime? firstAt,  DateTime? lastAt)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackKindCount():
return $default(_that.kind,_that.hits,_that.sources,_that.firstAt,_that.lastAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  int hits,  int sources,  DateTime? firstAt,  DateTime? lastAt)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackKindCount() when $default != null:
return $default(_that.kind,_that.hits,_that.sources,_that.firstAt,_that.lastAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackKindCount implements PanelAttackKindCount {
  const _PanelAttackKindCount({this.kind = '', this.hits = 0, this.sources = 0, this.firstAt, this.lastAt});
  factory _PanelAttackKindCount.fromJson(Map<String, dynamic> json) => _$PanelAttackKindCountFromJson(json);

@override@JsonKey() final  String kind;
@override@JsonKey() final  int hits;
@override@JsonKey() final  int sources;
@override final  DateTime? firstAt;
@override final  DateTime? lastAt;

/// Create a copy of PanelAttackKindCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackKindCountCopyWith<_PanelAttackKindCount> get copyWith => __$PanelAttackKindCountCopyWithImpl<_PanelAttackKindCount>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackKindCountToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackKindCount&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.hits, hits) || other.hits == hits)&&(identical(other.sources, sources) || other.sources == sources)&&(identical(other.firstAt, firstAt) || other.firstAt == firstAt)&&(identical(other.lastAt, lastAt) || other.lastAt == lastAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,hits,sources,firstAt,lastAt);
}

@override
String toString() {
    return 'PanelAttackKindCount(kind: $kind, hits: $hits, sources: $sources, firstAt: $firstAt, lastAt: $lastAt)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackKindCountCopyWith<$Res> implements $PanelAttackKindCountCopyWith<$Res> {
  factory _$PanelAttackKindCountCopyWith(_PanelAttackKindCount value, $Res Function(_PanelAttackKindCount) _then) = __$PanelAttackKindCountCopyWithImpl;
@override @useResult
$Res call({
 String kind, int hits, int sources, DateTime? firstAt, DateTime? lastAt
});




}
/// @nodoc
class __$PanelAttackKindCountCopyWithImpl<$Res>
    implements _$PanelAttackKindCountCopyWith<$Res> {
  __$PanelAttackKindCountCopyWithImpl(this._self, this._then);

  final _PanelAttackKindCount _self;
  final $Res Function(_PanelAttackKindCount) _then;

/// Create a copy of PanelAttackKindCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? hits = null,Object? sources = null,Object? firstAt = freezed,Object? lastAt = freezed,}) {
  return _then(_PanelAttackKindCount(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,firstAt: freezed == firstAt ? _self.firstAt : firstAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAt: freezed == lastAt ? _self.lastAt : lastAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PanelAttackCountry {

 String get country; int get sources; int get hits;
/// Create a copy of PanelAttackCountry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackCountryCopyWith<PanelAttackCountry> get copyWith => _$PanelAttackCountryCopyWithImpl<PanelAttackCountry>(this as PanelAttackCountry, _$identity);

  /// Serializes this PanelAttackCountry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackCountry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackCountry&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.sources, _this.sources) || other.sources == _this.sources)&&(identical(other.hits, _this.hits) || other.hits == _this.hits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackCountry;
  return Object.hash(runtimeType,_this.country,_this.sources,_this.hits);
}

@override
String toString() {
  final _this = this as PanelAttackCountry;
  return 'PanelAttackCountry(country: ${_this.country}, sources: ${_this.sources}, hits: ${_this.hits})';
}


}

/// @nodoc
abstract mixin class $PanelAttackCountryCopyWith<$Res>  {
  factory $PanelAttackCountryCopyWith(PanelAttackCountry value, $Res Function(PanelAttackCountry) _then) = _$PanelAttackCountryCopyWithImpl;
@useResult
$Res call({
 String country, int sources, int hits
});




}
/// @nodoc
class _$PanelAttackCountryCopyWithImpl<$Res>
    implements $PanelAttackCountryCopyWith<$Res> {
  _$PanelAttackCountryCopyWithImpl(this._self, this._then);

  final PanelAttackCountry _self;
  final $Res Function(PanelAttackCountry) _then;

/// Create a copy of PanelAttackCountry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? country = null,Object? sources = null,Object? hits = null,}) {
  return _then(PanelAttackCountry(
country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackCountry].
extension PanelAttackCountryPatterns on PanelAttackCountry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackCountry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackCountry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackCountry value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackCountry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackCountry value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackCountry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String country,  int sources,  int hits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackCountry() when $default != null:
return $default(_that.country,_that.sources,_that.hits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String country,  int sources,  int hits)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackCountry():
return $default(_that.country,_that.sources,_that.hits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String country,  int sources,  int hits)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackCountry() when $default != null:
return $default(_that.country,_that.sources,_that.hits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackCountry implements PanelAttackCountry {
  const _PanelAttackCountry({this.country = '', this.sources = 0, this.hits = 0});
  factory _PanelAttackCountry.fromJson(Map<String, dynamic> json) => _$PanelAttackCountryFromJson(json);

@override@JsonKey() final  String country;
@override@JsonKey() final  int sources;
@override@JsonKey() final  int hits;

/// Create a copy of PanelAttackCountry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackCountryCopyWith<_PanelAttackCountry> get copyWith => __$PanelAttackCountryCopyWithImpl<_PanelAttackCountry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackCountryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackCountry&&(identical(other.country, country) || other.country == country)&&(identical(other.sources, sources) || other.sources == sources)&&(identical(other.hits, hits) || other.hits == hits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,country,sources,hits);
}

@override
String toString() {
    return 'PanelAttackCountry(country: $country, sources: $sources, hits: $hits)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackCountryCopyWith<$Res> implements $PanelAttackCountryCopyWith<$Res> {
  factory _$PanelAttackCountryCopyWith(_PanelAttackCountry value, $Res Function(_PanelAttackCountry) _then) = __$PanelAttackCountryCopyWithImpl;
@override @useResult
$Res call({
 String country, int sources, int hits
});




}
/// @nodoc
class __$PanelAttackCountryCopyWithImpl<$Res>
    implements _$PanelAttackCountryCopyWith<$Res> {
  __$PanelAttackCountryCopyWithImpl(this._self, this._then);

  final _PanelAttackCountry _self;
  final $Res Function(_PanelAttackCountry) _then;

/// Create a copy of PanelAttackCountry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? country = null,Object? sources = null,Object? hits = null,}) {
  return _then(_PanelAttackCountry(
country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelAttackNetwork {

 String get network; String get country; String get abuseEmail; int get sources; int get hits;
/// Create a copy of PanelAttackNetwork
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackNetworkCopyWith<PanelAttackNetwork> get copyWith => _$PanelAttackNetworkCopyWithImpl<PanelAttackNetwork>(this as PanelAttackNetwork, _$identity);

  /// Serializes this PanelAttackNetwork to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackNetwork;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackNetwork&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.abuseEmail, _this.abuseEmail) || other.abuseEmail == _this.abuseEmail)&&(identical(other.sources, _this.sources) || other.sources == _this.sources)&&(identical(other.hits, _this.hits) || other.hits == _this.hits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackNetwork;
  return Object.hash(runtimeType,_this.network,_this.country,_this.abuseEmail,_this.sources,_this.hits);
}

@override
String toString() {
  final _this = this as PanelAttackNetwork;
  return 'PanelAttackNetwork(network: ${_this.network}, country: ${_this.country}, abuseEmail: ${_this.abuseEmail}, sources: ${_this.sources}, hits: ${_this.hits})';
}


}

/// @nodoc
abstract mixin class $PanelAttackNetworkCopyWith<$Res>  {
  factory $PanelAttackNetworkCopyWith(PanelAttackNetwork value, $Res Function(PanelAttackNetwork) _then) = _$PanelAttackNetworkCopyWithImpl;
@useResult
$Res call({
 String network, String country, String abuseEmail, int sources, int hits
});




}
/// @nodoc
class _$PanelAttackNetworkCopyWithImpl<$Res>
    implements $PanelAttackNetworkCopyWith<$Res> {
  _$PanelAttackNetworkCopyWithImpl(this._self, this._then);

  final PanelAttackNetwork _self;
  final $Res Function(PanelAttackNetwork) _then;

/// Create a copy of PanelAttackNetwork
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? network = null,Object? country = null,Object? abuseEmail = null,Object? sources = null,Object? hits = null,}) {
  return _then(PanelAttackNetwork(
network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,abuseEmail: null == abuseEmail ? _self.abuseEmail : abuseEmail // ignore: cast_nullable_to_non_nullable
as String,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackNetwork].
extension PanelAttackNetworkPatterns on PanelAttackNetwork {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackNetwork value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackNetwork() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackNetwork value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackNetwork():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackNetwork value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackNetwork() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String network,  String country,  String abuseEmail,  int sources,  int hits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackNetwork() when $default != null:
return $default(_that.network,_that.country,_that.abuseEmail,_that.sources,_that.hits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String network,  String country,  String abuseEmail,  int sources,  int hits)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackNetwork():
return $default(_that.network,_that.country,_that.abuseEmail,_that.sources,_that.hits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String network,  String country,  String abuseEmail,  int sources,  int hits)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackNetwork() when $default != null:
return $default(_that.network,_that.country,_that.abuseEmail,_that.sources,_that.hits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackNetwork implements PanelAttackNetwork {
  const _PanelAttackNetwork({this.network = '', this.country = '', this.abuseEmail = '', this.sources = 0, this.hits = 0});
  factory _PanelAttackNetwork.fromJson(Map<String, dynamic> json) => _$PanelAttackNetworkFromJson(json);

@override@JsonKey() final  String network;
@override@JsonKey() final  String country;
@override@JsonKey() final  String abuseEmail;
@override@JsonKey() final  int sources;
@override@JsonKey() final  int hits;

/// Create a copy of PanelAttackNetwork
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackNetworkCopyWith<_PanelAttackNetwork> get copyWith => __$PanelAttackNetworkCopyWithImpl<_PanelAttackNetwork>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackNetworkToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackNetwork&&(identical(other.network, network) || other.network == network)&&(identical(other.country, country) || other.country == country)&&(identical(other.abuseEmail, abuseEmail) || other.abuseEmail == abuseEmail)&&(identical(other.sources, sources) || other.sources == sources)&&(identical(other.hits, hits) || other.hits == hits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,network,country,abuseEmail,sources,hits);
}

@override
String toString() {
    return 'PanelAttackNetwork(network: $network, country: $country, abuseEmail: $abuseEmail, sources: $sources, hits: $hits)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackNetworkCopyWith<$Res> implements $PanelAttackNetworkCopyWith<$Res> {
  factory _$PanelAttackNetworkCopyWith(_PanelAttackNetwork value, $Res Function(_PanelAttackNetwork) _then) = __$PanelAttackNetworkCopyWithImpl;
@override @useResult
$Res call({
 String network, String country, String abuseEmail, int sources, int hits
});




}
/// @nodoc
class __$PanelAttackNetworkCopyWithImpl<$Res>
    implements _$PanelAttackNetworkCopyWith<$Res> {
  __$PanelAttackNetworkCopyWithImpl(this._self, this._then);

  final _PanelAttackNetwork _self;
  final $Res Function(_PanelAttackNetwork) _then;

/// Create a copy of PanelAttackNetwork
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? network = null,Object? country = null,Object? abuseEmail = null,Object? sources = null,Object? hits = null,}) {
  return _then(_PanelAttackNetwork(
network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,abuseEmail: null == abuseEmail ? _self.abuseEmail : abuseEmail // ignore: cast_nullable_to_non_nullable
as String,sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelAttackDay {

 String get day; Map<String, int> get hits;
/// Create a copy of PanelAttackDay
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackDayCopyWith<PanelAttackDay> get copyWith => _$PanelAttackDayCopyWithImpl<PanelAttackDay>(this as PanelAttackDay, _$identity);

  /// Serializes this PanelAttackDay to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackDay;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackDay&&(identical(other.day, _this.day) || other.day == _this.day)&&const DeepCollectionEquality().equals(other.hits, _this.hits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackDay;
  return Object.hash(runtimeType,_this.day,const DeepCollectionEquality().hash(_this.hits));
}

@override
String toString() {
  final _this = this as PanelAttackDay;
  return 'PanelAttackDay(day: ${_this.day}, hits: ${_this.hits})';
}


}

/// @nodoc
abstract mixin class $PanelAttackDayCopyWith<$Res>  {
  factory $PanelAttackDayCopyWith(PanelAttackDay value, $Res Function(PanelAttackDay) _then) = _$PanelAttackDayCopyWithImpl;
@useResult
$Res call({
 String day, Map<String, int> hits
});




}
/// @nodoc
class _$PanelAttackDayCopyWithImpl<$Res>
    implements $PanelAttackDayCopyWith<$Res> {
  _$PanelAttackDayCopyWithImpl(this._self, this._then);

  final PanelAttackDay _self;
  final $Res Function(PanelAttackDay) _then;

/// Create a copy of PanelAttackDay
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? day = null,Object? hits = null,}) {
  return _then(PanelAttackDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackDay].
extension PanelAttackDayPatterns on PanelAttackDay {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackDay value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackDay() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackDay value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackDay():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackDay value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackDay() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String day,  Map<String, int> hits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackDay() when $default != null:
return $default(_that.day,_that.hits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String day,  Map<String, int> hits)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackDay():
return $default(_that.day,_that.hits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String day,  Map<String, int> hits)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackDay() when $default != null:
return $default(_that.day,_that.hits);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackDay implements PanelAttackDay {
  const _PanelAttackDay({this.day = '',  Map<String, int> hits = const {}}): _hits = hits;
  factory _PanelAttackDay.fromJson(Map<String, dynamic> json) => _$PanelAttackDayFromJson(json);

@override@JsonKey() final  String day;
 final  Map<String, int> _hits;
@override@JsonKey() Map<String, int> get hits {
  if (_hits is EqualUnmodifiableMapView) return _hits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_hits);
}


/// Create a copy of PanelAttackDay
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackDayCopyWith<_PanelAttackDay> get copyWith => __$PanelAttackDayCopyWithImpl<_PanelAttackDay>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackDayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackDay&&(identical(other.day, day) || other.day == day)&&const DeepCollectionEquality().equals(other.hits, _hits));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,day,const DeepCollectionEquality().hash(_hits));
}

@override
String toString() {
    return 'PanelAttackDay(day: $day, hits: $hits)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackDayCopyWith<$Res> implements $PanelAttackDayCopyWith<$Res> {
  factory _$PanelAttackDayCopyWith(_PanelAttackDay value, $Res Function(_PanelAttackDay) _then) = __$PanelAttackDayCopyWithImpl;
@override @useResult
$Res call({
 String day, Map<String, int> hits
});




}
/// @nodoc
class __$PanelAttackDayCopyWithImpl<$Res>
    implements _$PanelAttackDayCopyWith<$Res> {
  __$PanelAttackDayCopyWithImpl(this._self, this._then);

  final _PanelAttackDay _self;
  final $Res Function(_PanelAttackDay) _then;

/// Create a copy of PanelAttackDay
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? day = null,Object? hits = null,}) {
  return _then(_PanelAttackDay(
day: null == day ? _self.day : day // ignore: cast_nullable_to_non_nullable
as String,hits: null == hits ? _self._hits : hits // ignore: cast_nullable_to_non_nullable
as Map<String, int>,
  ));
}


}


/// @nodoc
mixin _$PanelAttackLookup {

 bool get enabled; int get lookedUp; int get pending; String get error; DateTime? get pausedUntil;
/// Create a copy of PanelAttackLookup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackLookupCopyWith<PanelAttackLookup> get copyWith => _$PanelAttackLookupCopyWithImpl<PanelAttackLookup>(this as PanelAttackLookup, _$identity);

  /// Serializes this PanelAttackLookup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackLookup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackLookup&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.lookedUp, _this.lookedUp) || other.lookedUp == _this.lookedUp)&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.error, _this.error) || other.error == _this.error)&&(identical(other.pausedUntil, _this.pausedUntil) || other.pausedUntil == _this.pausedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackLookup;
  return Object.hash(runtimeType,_this.enabled,_this.lookedUp,_this.pending,_this.error,_this.pausedUntil);
}

@override
String toString() {
  final _this = this as PanelAttackLookup;
  return 'PanelAttackLookup(enabled: ${_this.enabled}, lookedUp: ${_this.lookedUp}, pending: ${_this.pending}, error: ${_this.error}, pausedUntil: ${_this.pausedUntil})';
}


}

/// @nodoc
abstract mixin class $PanelAttackLookupCopyWith<$Res>  {
  factory $PanelAttackLookupCopyWith(PanelAttackLookup value, $Res Function(PanelAttackLookup) _then) = _$PanelAttackLookupCopyWithImpl;
@useResult
$Res call({
 bool enabled, int lookedUp, int pending, String error, DateTime? pausedUntil
});




}
/// @nodoc
class _$PanelAttackLookupCopyWithImpl<$Res>
    implements $PanelAttackLookupCopyWith<$Res> {
  _$PanelAttackLookupCopyWithImpl(this._self, this._then);

  final PanelAttackLookup _self;
  final $Res Function(PanelAttackLookup) _then;

/// Create a copy of PanelAttackLookup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? enabled = null,Object? lookedUp = null,Object? pending = null,Object? error = null,Object? pausedUntil = freezed,}) {
  return _then(PanelAttackLookup(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,lookedUp: null == lookedUp ? _self.lookedUp : lookedUp // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,pausedUntil: freezed == pausedUntil ? _self.pausedUntil : pausedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackLookup].
extension PanelAttackLookupPatterns on PanelAttackLookup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackLookup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackLookup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackLookup value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackLookup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackLookup value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackLookup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool enabled,  int lookedUp,  int pending,  String error,  DateTime? pausedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackLookup() when $default != null:
return $default(_that.enabled,_that.lookedUp,_that.pending,_that.error,_that.pausedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool enabled,  int lookedUp,  int pending,  String error,  DateTime? pausedUntil)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackLookup():
return $default(_that.enabled,_that.lookedUp,_that.pending,_that.error,_that.pausedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool enabled,  int lookedUp,  int pending,  String error,  DateTime? pausedUntil)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackLookup() when $default != null:
return $default(_that.enabled,_that.lookedUp,_that.pending,_that.error,_that.pausedUntil);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackLookup implements PanelAttackLookup {
  const _PanelAttackLookup({this.enabled = false, this.lookedUp = 0, this.pending = 0, this.error = '', this.pausedUntil});
  factory _PanelAttackLookup.fromJson(Map<String, dynamic> json) => _$PanelAttackLookupFromJson(json);

@override@JsonKey() final  bool enabled;
@override@JsonKey() final  int lookedUp;
@override@JsonKey() final  int pending;
@override@JsonKey() final  String error;
@override final  DateTime? pausedUntil;

/// Create a copy of PanelAttackLookup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackLookupCopyWith<_PanelAttackLookup> get copyWith => __$PanelAttackLookupCopyWithImpl<_PanelAttackLookup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackLookupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackLookup&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.lookedUp, lookedUp) || other.lookedUp == lookedUp)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.error, error) || other.error == error)&&(identical(other.pausedUntil, pausedUntil) || other.pausedUntil == pausedUntil));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,enabled,lookedUp,pending,error,pausedUntil);
}

@override
String toString() {
    return 'PanelAttackLookup(enabled: $enabled, lookedUp: $lookedUp, pending: $pending, error: $error, pausedUntil: $pausedUntil)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackLookupCopyWith<$Res> implements $PanelAttackLookupCopyWith<$Res> {
  factory _$PanelAttackLookupCopyWith(_PanelAttackLookup value, $Res Function(_PanelAttackLookup) _then) = __$PanelAttackLookupCopyWithImpl;
@override @useResult
$Res call({
 bool enabled, int lookedUp, int pending, String error, DateTime? pausedUntil
});




}
/// @nodoc
class __$PanelAttackLookupCopyWithImpl<$Res>
    implements _$PanelAttackLookupCopyWith<$Res> {
  __$PanelAttackLookupCopyWithImpl(this._self, this._then);

  final _PanelAttackLookup _self;
  final $Res Function(_PanelAttackLookup) _then;

/// Create a copy of PanelAttackLookup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? enabled = null,Object? lookedUp = null,Object? pending = null,Object? error = null,Object? pausedUntil = freezed,}) {
  return _then(_PanelAttackLookup(
enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,lookedUp: null == lookedUp ? _self.lookedUp : lookedUp // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,pausedUntil: freezed == pausedUntil ? _self.pausedUntil : pausedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PanelAttackSummary {

 int get sources; int get hits; int get retentionDays; List<PanelAttackKindCount> get kinds; List<PanelAttackCountry> get countries; List<PanelAttackNetwork> get networks; List<PanelAttackDay> get daily; PanelAttackLookup get lookup; String get sshLog;
/// Create a copy of PanelAttackSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackSummaryCopyWith<PanelAttackSummary> get copyWith => _$PanelAttackSummaryCopyWithImpl<PanelAttackSummary>(this as PanelAttackSummary, _$identity);

  /// Serializes this PanelAttackSummary to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackSummary&&(identical(other.sources, _this.sources) || other.sources == _this.sources)&&(identical(other.hits, _this.hits) || other.hits == _this.hits)&&(identical(other.retentionDays, _this.retentionDays) || other.retentionDays == _this.retentionDays)&&const DeepCollectionEquality().equals(other.kinds, _this.kinds)&&const DeepCollectionEquality().equals(other.countries, _this.countries)&&const DeepCollectionEquality().equals(other.networks, _this.networks)&&const DeepCollectionEquality().equals(other.daily, _this.daily)&&(identical(other.lookup, _this.lookup) || other.lookup == _this.lookup)&&(identical(other.sshLog, _this.sshLog) || other.sshLog == _this.sshLog));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackSummary;
  return Object.hash(runtimeType,_this.sources,_this.hits,_this.retentionDays,const DeepCollectionEquality().hash(_this.kinds),const DeepCollectionEquality().hash(_this.countries),const DeepCollectionEquality().hash(_this.networks),const DeepCollectionEquality().hash(_this.daily),_this.lookup,_this.sshLog);
}

@override
String toString() {
  final _this = this as PanelAttackSummary;
  return 'PanelAttackSummary(sources: ${_this.sources}, hits: ${_this.hits}, retentionDays: ${_this.retentionDays}, kinds: ${_this.kinds}, countries: ${_this.countries}, networks: ${_this.networks}, daily: ${_this.daily}, lookup: ${_this.lookup}, sshLog: ${_this.sshLog})';
}


}

/// @nodoc
abstract mixin class $PanelAttackSummaryCopyWith<$Res>  {
  factory $PanelAttackSummaryCopyWith(PanelAttackSummary value, $Res Function(PanelAttackSummary) _then) = _$PanelAttackSummaryCopyWithImpl;
@useResult
$Res call({
 int sources, int hits, int retentionDays, List<PanelAttackKindCount> kinds, List<PanelAttackCountry> countries, List<PanelAttackNetwork> networks, List<PanelAttackDay> daily, PanelAttackLookup lookup, String sshLog
});


$PanelAttackLookupCopyWith<$Res> get lookup;

}
/// @nodoc
class _$PanelAttackSummaryCopyWithImpl<$Res>
    implements $PanelAttackSummaryCopyWith<$Res> {
  _$PanelAttackSummaryCopyWithImpl(this._self, this._then);

  final PanelAttackSummary _self;
  final $Res Function(PanelAttackSummary) _then;

/// Create a copy of PanelAttackSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sources = null,Object? hits = null,Object? retentionDays = null,Object? kinds = null,Object? countries = null,Object? networks = null,Object? daily = null,Object? lookup = null,Object? sshLog = null,}) {
  return _then(PanelAttackSummary(
sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,retentionDays: null == retentionDays ? _self.retentionDays : retentionDays // ignore: cast_nullable_to_non_nullable
as int,kinds: null == kinds ? _self.kinds : kinds // ignore: cast_nullable_to_non_nullable
as List<PanelAttackKindCount>,countries: null == countries ? _self.countries : countries // ignore: cast_nullable_to_non_nullable
as List<PanelAttackCountry>,networks: null == networks ? _self.networks : networks // ignore: cast_nullable_to_non_nullable
as List<PanelAttackNetwork>,daily: null == daily ? _self.daily : daily // ignore: cast_nullable_to_non_nullable
as List<PanelAttackDay>,lookup: null == lookup ? _self.lookup : lookup // ignore: cast_nullable_to_non_nullable
as PanelAttackLookup,sshLog: null == sshLog ? _self.sshLog : sshLog // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of PanelAttackSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAttackLookupCopyWith<$Res> get lookup {
  
  return $PanelAttackLookupCopyWith<$Res>(_self.lookup, (value) {
    return _then(_self.copyWith(lookup: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelAttackSummary].
extension PanelAttackSummaryPatterns on PanelAttackSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackSummary value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackSummary value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int sources,  int hits,  int retentionDays,  List<PanelAttackKindCount> kinds,  List<PanelAttackCountry> countries,  List<PanelAttackNetwork> networks,  List<PanelAttackDay> daily,  PanelAttackLookup lookup,  String sshLog)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackSummary() when $default != null:
return $default(_that.sources,_that.hits,_that.retentionDays,_that.kinds,_that.countries,_that.networks,_that.daily,_that.lookup,_that.sshLog);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int sources,  int hits,  int retentionDays,  List<PanelAttackKindCount> kinds,  List<PanelAttackCountry> countries,  List<PanelAttackNetwork> networks,  List<PanelAttackDay> daily,  PanelAttackLookup lookup,  String sshLog)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackSummary():
return $default(_that.sources,_that.hits,_that.retentionDays,_that.kinds,_that.countries,_that.networks,_that.daily,_that.lookup,_that.sshLog);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int sources,  int hits,  int retentionDays,  List<PanelAttackKindCount> kinds,  List<PanelAttackCountry> countries,  List<PanelAttackNetwork> networks,  List<PanelAttackDay> daily,  PanelAttackLookup lookup,  String sshLog)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackSummary() when $default != null:
return $default(_that.sources,_that.hits,_that.retentionDays,_that.kinds,_that.countries,_that.networks,_that.daily,_that.lookup,_that.sshLog);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackSummary implements PanelAttackSummary {
  const _PanelAttackSummary({this.sources = 0, this.hits = 0, this.retentionDays = 30,  List<PanelAttackKindCount> kinds = const [],  List<PanelAttackCountry> countries = const [],  List<PanelAttackNetwork> networks = const [],  List<PanelAttackDay> daily = const [], this.lookup = const PanelAttackLookup(), this.sshLog = ''}): _kinds = kinds,_countries = countries,_networks = networks,_daily = daily;
  factory _PanelAttackSummary.fromJson(Map<String, dynamic> json) => _$PanelAttackSummaryFromJson(json);

@override@JsonKey() final  int sources;
@override@JsonKey() final  int hits;
@override@JsonKey() final  int retentionDays;
 final  List<PanelAttackKindCount> _kinds;
@override@JsonKey() List<PanelAttackKindCount> get kinds {
  if (_kinds is EqualUnmodifiableListView) return _kinds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_kinds);
}

 final  List<PanelAttackCountry> _countries;
@override@JsonKey() List<PanelAttackCountry> get countries {
  if (_countries is EqualUnmodifiableListView) return _countries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_countries);
}

 final  List<PanelAttackNetwork> _networks;
@override@JsonKey() List<PanelAttackNetwork> get networks {
  if (_networks is EqualUnmodifiableListView) return _networks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_networks);
}

 final  List<PanelAttackDay> _daily;
@override@JsonKey() List<PanelAttackDay> get daily {
  if (_daily is EqualUnmodifiableListView) return _daily;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_daily);
}

@override@JsonKey() final  PanelAttackLookup lookup;
@override@JsonKey() final  String sshLog;

/// Create a copy of PanelAttackSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackSummaryCopyWith<_PanelAttackSummary> get copyWith => __$PanelAttackSummaryCopyWithImpl<_PanelAttackSummary>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackSummaryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackSummary&&(identical(other.sources, sources) || other.sources == sources)&&(identical(other.hits, hits) || other.hits == hits)&&(identical(other.retentionDays, retentionDays) || other.retentionDays == retentionDays)&&const DeepCollectionEquality().equals(other.kinds, _kinds)&&const DeepCollectionEquality().equals(other.countries, _countries)&&const DeepCollectionEquality().equals(other.networks, _networks)&&const DeepCollectionEquality().equals(other.daily, _daily)&&(identical(other.lookup, lookup) || other.lookup == lookup)&&(identical(other.sshLog, sshLog) || other.sshLog == sshLog));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,sources,hits,retentionDays,const DeepCollectionEquality().hash(_kinds),const DeepCollectionEquality().hash(_countries),const DeepCollectionEquality().hash(_networks),const DeepCollectionEquality().hash(_daily),lookup,sshLog);
}

@override
String toString() {
    return 'PanelAttackSummary(sources: $sources, hits: $hits, retentionDays: $retentionDays, kinds: $kinds, countries: $countries, networks: $networks, daily: $daily, lookup: $lookup, sshLog: $sshLog)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackSummaryCopyWith<$Res> implements $PanelAttackSummaryCopyWith<$Res> {
  factory _$PanelAttackSummaryCopyWith(_PanelAttackSummary value, $Res Function(_PanelAttackSummary) _then) = __$PanelAttackSummaryCopyWithImpl;
@override @useResult
$Res call({
 int sources, int hits, int retentionDays, List<PanelAttackKindCount> kinds, List<PanelAttackCountry> countries, List<PanelAttackNetwork> networks, List<PanelAttackDay> daily, PanelAttackLookup lookup, String sshLog
});


@override $PanelAttackLookupCopyWith<$Res> get lookup;

}
/// @nodoc
class __$PanelAttackSummaryCopyWithImpl<$Res>
    implements _$PanelAttackSummaryCopyWith<$Res> {
  __$PanelAttackSummaryCopyWithImpl(this._self, this._then);

  final _PanelAttackSummary _self;
  final $Res Function(_PanelAttackSummary) _then;

/// Create a copy of PanelAttackSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sources = null,Object? hits = null,Object? retentionDays = null,Object? kinds = null,Object? countries = null,Object? networks = null,Object? daily = null,Object? lookup = null,Object? sshLog = null,}) {
  return _then(_PanelAttackSummary(
sources: null == sources ? _self.sources : sources // ignore: cast_nullable_to_non_nullable
as int,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,retentionDays: null == retentionDays ? _self.retentionDays : retentionDays // ignore: cast_nullable_to_non_nullable
as int,kinds: null == kinds ? _self._kinds : kinds // ignore: cast_nullable_to_non_nullable
as List<PanelAttackKindCount>,countries: null == countries ? _self._countries : countries // ignore: cast_nullable_to_non_nullable
as List<PanelAttackCountry>,networks: null == networks ? _self._networks : networks // ignore: cast_nullable_to_non_nullable
as List<PanelAttackNetwork>,daily: null == daily ? _self._daily : daily // ignore: cast_nullable_to_non_nullable
as List<PanelAttackDay>,lookup: null == lookup ? _self.lookup : lookup // ignore: cast_nullable_to_non_nullable
as PanelAttackLookup,sshLog: null == sshLog ? _self.sshLog : sshLog // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of PanelAttackSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAttackLookupCopyWith<$Res> get lookup {
  
  return $PanelAttackLookupCopyWith<$Res>(_self.lookup, (value) {
    return _then(_self.copyWith(lookup: value));
  });
}
}


/// @nodoc
mixin _$PanelAttacker {

 String get ip; DateTime? get firstAt; DateTime? get lastAt; int get hits; List<PanelAttackKindCount> get kinds; bool get lookedUp; String get lookupError; String get country; String get network; String get netRange; String get abuseEmail; String get registry;
/// Create a copy of PanelAttacker
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackerCopyWith<PanelAttacker> get copyWith => _$PanelAttackerCopyWithImpl<PanelAttacker>(this as PanelAttacker, _$identity);

  /// Serializes this PanelAttacker to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttacker;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttacker&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.firstAt, _this.firstAt) || other.firstAt == _this.firstAt)&&(identical(other.lastAt, _this.lastAt) || other.lastAt == _this.lastAt)&&(identical(other.hits, _this.hits) || other.hits == _this.hits)&&const DeepCollectionEquality().equals(other.kinds, _this.kinds)&&(identical(other.lookedUp, _this.lookedUp) || other.lookedUp == _this.lookedUp)&&(identical(other.lookupError, _this.lookupError) || other.lookupError == _this.lookupError)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.netRange, _this.netRange) || other.netRange == _this.netRange)&&(identical(other.abuseEmail, _this.abuseEmail) || other.abuseEmail == _this.abuseEmail)&&(identical(other.registry, _this.registry) || other.registry == _this.registry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttacker;
  return Object.hash(runtimeType,_this.ip,_this.firstAt,_this.lastAt,_this.hits,const DeepCollectionEquality().hash(_this.kinds),_this.lookedUp,_this.lookupError,_this.country,_this.network,_this.netRange,_this.abuseEmail,_this.registry);
}

@override
String toString() {
  final _this = this as PanelAttacker;
  return 'PanelAttacker(ip: ${_this.ip}, firstAt: ${_this.firstAt}, lastAt: ${_this.lastAt}, hits: ${_this.hits}, kinds: ${_this.kinds}, lookedUp: ${_this.lookedUp}, lookupError: ${_this.lookupError}, country: ${_this.country}, network: ${_this.network}, netRange: ${_this.netRange}, abuseEmail: ${_this.abuseEmail}, registry: ${_this.registry})';
}


}

/// @nodoc
abstract mixin class $PanelAttackerCopyWith<$Res>  {
  factory $PanelAttackerCopyWith(PanelAttacker value, $Res Function(PanelAttacker) _then) = _$PanelAttackerCopyWithImpl;
@useResult
$Res call({
 String ip, DateTime? firstAt, DateTime? lastAt, int hits, List<PanelAttackKindCount> kinds, bool lookedUp, String lookupError, String country, String network, String netRange, String abuseEmail, String registry
});




}
/// @nodoc
class _$PanelAttackerCopyWithImpl<$Res>
    implements $PanelAttackerCopyWith<$Res> {
  _$PanelAttackerCopyWithImpl(this._self, this._then);

  final PanelAttacker _self;
  final $Res Function(PanelAttacker) _then;

/// Create a copy of PanelAttacker
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ip = null,Object? firstAt = freezed,Object? lastAt = freezed,Object? hits = null,Object? kinds = null,Object? lookedUp = null,Object? lookupError = null,Object? country = null,Object? network = null,Object? netRange = null,Object? abuseEmail = null,Object? registry = null,}) {
  return _then(PanelAttacker(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,firstAt: freezed == firstAt ? _self.firstAt : firstAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAt: freezed == lastAt ? _self.lastAt : lastAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,kinds: null == kinds ? _self.kinds : kinds // ignore: cast_nullable_to_non_nullable
as List<PanelAttackKindCount>,lookedUp: null == lookedUp ? _self.lookedUp : lookedUp // ignore: cast_nullable_to_non_nullable
as bool,lookupError: null == lookupError ? _self.lookupError : lookupError // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,netRange: null == netRange ? _self.netRange : netRange // ignore: cast_nullable_to_non_nullable
as String,abuseEmail: null == abuseEmail ? _self.abuseEmail : abuseEmail // ignore: cast_nullable_to_non_nullable
as String,registry: null == registry ? _self.registry : registry // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttacker].
extension PanelAttackerPatterns on PanelAttacker {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttacker value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttacker() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttacker value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttacker():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttacker value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttacker() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ip,  DateTime? firstAt,  DateTime? lastAt,  int hits,  List<PanelAttackKindCount> kinds,  bool lookedUp,  String lookupError,  String country,  String network,  String netRange,  String abuseEmail,  String registry)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttacker() when $default != null:
return $default(_that.ip,_that.firstAt,_that.lastAt,_that.hits,_that.kinds,_that.lookedUp,_that.lookupError,_that.country,_that.network,_that.netRange,_that.abuseEmail,_that.registry);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ip,  DateTime? firstAt,  DateTime? lastAt,  int hits,  List<PanelAttackKindCount> kinds,  bool lookedUp,  String lookupError,  String country,  String network,  String netRange,  String abuseEmail,  String registry)  $default,) {final _that = this;
switch (_that) {
case _PanelAttacker():
return $default(_that.ip,_that.firstAt,_that.lastAt,_that.hits,_that.kinds,_that.lookedUp,_that.lookupError,_that.country,_that.network,_that.netRange,_that.abuseEmail,_that.registry);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ip,  DateTime? firstAt,  DateTime? lastAt,  int hits,  List<PanelAttackKindCount> kinds,  bool lookedUp,  String lookupError,  String country,  String network,  String netRange,  String abuseEmail,  String registry)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttacker() when $default != null:
return $default(_that.ip,_that.firstAt,_that.lastAt,_that.hits,_that.kinds,_that.lookedUp,_that.lookupError,_that.country,_that.network,_that.netRange,_that.abuseEmail,_that.registry);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttacker implements PanelAttacker {
  const _PanelAttacker({required this.ip, this.firstAt, this.lastAt, this.hits = 0,  List<PanelAttackKindCount> kinds = const [], this.lookedUp = false, this.lookupError = '', this.country = '', this.network = '', this.netRange = '', this.abuseEmail = '', this.registry = ''}): _kinds = kinds;
  factory _PanelAttacker.fromJson(Map<String, dynamic> json) => _$PanelAttackerFromJson(json);

@override final  String ip;
@override final  DateTime? firstAt;
@override final  DateTime? lastAt;
@override@JsonKey() final  int hits;
 final  List<PanelAttackKindCount> _kinds;
@override@JsonKey() List<PanelAttackKindCount> get kinds {
  if (_kinds is EqualUnmodifiableListView) return _kinds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_kinds);
}

@override@JsonKey() final  bool lookedUp;
@override@JsonKey() final  String lookupError;
@override@JsonKey() final  String country;
@override@JsonKey() final  String network;
@override@JsonKey() final  String netRange;
@override@JsonKey() final  String abuseEmail;
@override@JsonKey() final  String registry;

/// Create a copy of PanelAttacker
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackerCopyWith<_PanelAttacker> get copyWith => __$PanelAttackerCopyWithImpl<_PanelAttacker>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackerToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttacker&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.firstAt, firstAt) || other.firstAt == firstAt)&&(identical(other.lastAt, lastAt) || other.lastAt == lastAt)&&(identical(other.hits, hits) || other.hits == hits)&&const DeepCollectionEquality().equals(other.kinds, _kinds)&&(identical(other.lookedUp, lookedUp) || other.lookedUp == lookedUp)&&(identical(other.lookupError, lookupError) || other.lookupError == lookupError)&&(identical(other.country, country) || other.country == country)&&(identical(other.network, network) || other.network == network)&&(identical(other.netRange, netRange) || other.netRange == netRange)&&(identical(other.abuseEmail, abuseEmail) || other.abuseEmail == abuseEmail)&&(identical(other.registry, registry) || other.registry == registry));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ip,firstAt,lastAt,hits,const DeepCollectionEquality().hash(_kinds),lookedUp,lookupError,country,network,netRange,abuseEmail,registry);
}

@override
String toString() {
    return 'PanelAttacker(ip: $ip, firstAt: $firstAt, lastAt: $lastAt, hits: $hits, kinds: $kinds, lookedUp: $lookedUp, lookupError: $lookupError, country: $country, network: $network, netRange: $netRange, abuseEmail: $abuseEmail, registry: $registry)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackerCopyWith<$Res> implements $PanelAttackerCopyWith<$Res> {
  factory _$PanelAttackerCopyWith(_PanelAttacker value, $Res Function(_PanelAttacker) _then) = __$PanelAttackerCopyWithImpl;
@override @useResult
$Res call({
 String ip, DateTime? firstAt, DateTime? lastAt, int hits, List<PanelAttackKindCount> kinds, bool lookedUp, String lookupError, String country, String network, String netRange, String abuseEmail, String registry
});




}
/// @nodoc
class __$PanelAttackerCopyWithImpl<$Res>
    implements _$PanelAttackerCopyWith<$Res> {
  __$PanelAttackerCopyWithImpl(this._self, this._then);

  final _PanelAttacker _self;
  final $Res Function(_PanelAttacker) _then;

/// Create a copy of PanelAttacker
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ip = null,Object? firstAt = freezed,Object? lastAt = freezed,Object? hits = null,Object? kinds = null,Object? lookedUp = null,Object? lookupError = null,Object? country = null,Object? network = null,Object? netRange = null,Object? abuseEmail = null,Object? registry = null,}) {
  return _then(_PanelAttacker(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,firstAt: freezed == firstAt ? _self.firstAt : firstAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastAt: freezed == lastAt ? _self.lastAt : lastAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hits: null == hits ? _self.hits : hits // ignore: cast_nullable_to_non_nullable
as int,kinds: null == kinds ? _self._kinds : kinds // ignore: cast_nullable_to_non_nullable
as List<PanelAttackKindCount>,lookedUp: null == lookedUp ? _self.lookedUp : lookedUp // ignore: cast_nullable_to_non_nullable
as bool,lookupError: null == lookupError ? _self.lookupError : lookupError // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,netRange: null == netRange ? _self.netRange : netRange // ignore: cast_nullable_to_non_nullable
as String,abuseEmail: null == abuseEmail ? _self.abuseEmail : abuseEmail // ignore: cast_nullable_to_non_nullable
as String,registry: null == registry ? _self.registry : registry // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelAttackers {

 List<PanelAttacker> get attackers; int get total;
/// Create a copy of PanelAttackers
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackersCopyWith<PanelAttackers> get copyWith => _$PanelAttackersCopyWithImpl<PanelAttackers>(this as PanelAttackers, _$identity);

  /// Serializes this PanelAttackers to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackers;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackers&&const DeepCollectionEquality().equals(other.attackers, _this.attackers)&&(identical(other.total, _this.total) || other.total == _this.total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackers;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.attackers),_this.total);
}

@override
String toString() {
  final _this = this as PanelAttackers;
  return 'PanelAttackers(attackers: ${_this.attackers}, total: ${_this.total})';
}


}

/// @nodoc
abstract mixin class $PanelAttackersCopyWith<$Res>  {
  factory $PanelAttackersCopyWith(PanelAttackers value, $Res Function(PanelAttackers) _then) = _$PanelAttackersCopyWithImpl;
@useResult
$Res call({
 List<PanelAttacker> attackers, int total
});




}
/// @nodoc
class _$PanelAttackersCopyWithImpl<$Res>
    implements $PanelAttackersCopyWith<$Res> {
  _$PanelAttackersCopyWithImpl(this._self, this._then);

  final PanelAttackers _self;
  final $Res Function(PanelAttackers) _then;

/// Create a copy of PanelAttackers
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? attackers = null,Object? total = null,}) {
  return _then(PanelAttackers(
attackers: null == attackers ? _self.attackers : attackers // ignore: cast_nullable_to_non_nullable
as List<PanelAttacker>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackers].
extension PanelAttackersPatterns on PanelAttackers {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackers value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackers() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackers value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackers():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackers value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackers() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PanelAttacker> attackers,  int total)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackers() when $default != null:
return $default(_that.attackers,_that.total);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PanelAttacker> attackers,  int total)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackers():
return $default(_that.attackers,_that.total);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PanelAttacker> attackers,  int total)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackers() when $default != null:
return $default(_that.attackers,_that.total);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackers implements PanelAttackers {
  const _PanelAttackers({ List<PanelAttacker> attackers = const [], this.total = 0}): _attackers = attackers;
  factory _PanelAttackers.fromJson(Map<String, dynamic> json) => _$PanelAttackersFromJson(json);

 final  List<PanelAttacker> _attackers;
@override@JsonKey() List<PanelAttacker> get attackers {
  if (_attackers is EqualUnmodifiableListView) return _attackers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attackers);
}

@override@JsonKey() final  int total;

/// Create a copy of PanelAttackers
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackersCopyWith<_PanelAttackers> get copyWith => __$PanelAttackersCopyWithImpl<_PanelAttackers>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackersToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackers&&const DeepCollectionEquality().equals(other.attackers, _attackers)&&(identical(other.total, total) || other.total == total));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_attackers),total);
}

@override
String toString() {
    return 'PanelAttackers(attackers: $attackers, total: $total)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackersCopyWith<$Res> implements $PanelAttackersCopyWith<$Res> {
  factory _$PanelAttackersCopyWith(_PanelAttackers value, $Res Function(_PanelAttackers) _then) = __$PanelAttackersCopyWithImpl;
@override @useResult
$Res call({
 List<PanelAttacker> attackers, int total
});




}
/// @nodoc
class __$PanelAttackersCopyWithImpl<$Res>
    implements _$PanelAttackersCopyWith<$Res> {
  __$PanelAttackersCopyWithImpl(this._self, this._then);

  final _PanelAttackers _self;
  final $Res Function(_PanelAttackers) _then;

/// Create a copy of PanelAttackers
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? attackers = null,Object? total = null,}) {
  return _then(_PanelAttackers(
attackers: null == attackers ? _self._attackers : attackers // ignore: cast_nullable_to_non_nullable
as List<PanelAttacker>,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelAttackReport {

 String get ip; String get to; String get network; String get subject; String get body;
/// Create a copy of PanelAttackReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAttackReportCopyWith<PanelAttackReport> get copyWith => _$PanelAttackReportCopyWithImpl<PanelAttackReport>(this as PanelAttackReport, _$identity);

  /// Serializes this PanelAttackReport to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAttackReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAttackReport&&(identical(other.ip, _this.ip) || other.ip == _this.ip)&&(identical(other.to, _this.to) || other.to == _this.to)&&(identical(other.network, _this.network) || other.network == _this.network)&&(identical(other.subject, _this.subject) || other.subject == _this.subject)&&(identical(other.body, _this.body) || other.body == _this.body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAttackReport;
  return Object.hash(runtimeType,_this.ip,_this.to,_this.network,_this.subject,_this.body);
}

@override
String toString() {
  final _this = this as PanelAttackReport;
  return 'PanelAttackReport(ip: ${_this.ip}, to: ${_this.to}, network: ${_this.network}, subject: ${_this.subject}, body: ${_this.body})';
}


}

/// @nodoc
abstract mixin class $PanelAttackReportCopyWith<$Res>  {
  factory $PanelAttackReportCopyWith(PanelAttackReport value, $Res Function(PanelAttackReport) _then) = _$PanelAttackReportCopyWithImpl;
@useResult
$Res call({
 String ip, String to, String network, String subject, String body
});




}
/// @nodoc
class _$PanelAttackReportCopyWithImpl<$Res>
    implements $PanelAttackReportCopyWith<$Res> {
  _$PanelAttackReportCopyWithImpl(this._self, this._then);

  final PanelAttackReport _self;
  final $Res Function(PanelAttackReport) _then;

/// Create a copy of PanelAttackReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? ip = null,Object? to = null,Object? network = null,Object? subject = null,Object? body = null,}) {
  return _then(PanelAttackReport(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAttackReport].
extension PanelAttackReportPatterns on PanelAttackReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAttackReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAttackReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAttackReport value)  $default,){
final _that = this;
switch (_that) {
case _PanelAttackReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAttackReport value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAttackReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String ip,  String to,  String network,  String subject,  String body)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAttackReport() when $default != null:
return $default(_that.ip,_that.to,_that.network,_that.subject,_that.body);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String ip,  String to,  String network,  String subject,  String body)  $default,) {final _that = this;
switch (_that) {
case _PanelAttackReport():
return $default(_that.ip,_that.to,_that.network,_that.subject,_that.body);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String ip,  String to,  String network,  String subject,  String body)?  $default,) {final _that = this;
switch (_that) {
case _PanelAttackReport() when $default != null:
return $default(_that.ip,_that.to,_that.network,_that.subject,_that.body);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAttackReport implements PanelAttackReport {
  const _PanelAttackReport({this.ip = '', this.to = '', this.network = '', this.subject = '', this.body = ''});
  factory _PanelAttackReport.fromJson(Map<String, dynamic> json) => _$PanelAttackReportFromJson(json);

@override@JsonKey() final  String ip;
@override@JsonKey() final  String to;
@override@JsonKey() final  String network;
@override@JsonKey() final  String subject;
@override@JsonKey() final  String body;

/// Create a copy of PanelAttackReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAttackReportCopyWith<_PanelAttackReport> get copyWith => __$PanelAttackReportCopyWithImpl<_PanelAttackReport>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAttackReportToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAttackReport&&(identical(other.ip, ip) || other.ip == ip)&&(identical(other.to, to) || other.to == to)&&(identical(other.network, network) || other.network == network)&&(identical(other.subject, subject) || other.subject == subject)&&(identical(other.body, body) || other.body == body));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,ip,to,network,subject,body);
}

@override
String toString() {
    return 'PanelAttackReport(ip: $ip, to: $to, network: $network, subject: $subject, body: $body)';
}


}

/// @nodoc
abstract mixin class _$PanelAttackReportCopyWith<$Res> implements $PanelAttackReportCopyWith<$Res> {
  factory _$PanelAttackReportCopyWith(_PanelAttackReport value, $Res Function(_PanelAttackReport) _then) = __$PanelAttackReportCopyWithImpl;
@override @useResult
$Res call({
 String ip, String to, String network, String subject, String body
});




}
/// @nodoc
class __$PanelAttackReportCopyWithImpl<$Res>
    implements _$PanelAttackReportCopyWith<$Res> {
  __$PanelAttackReportCopyWithImpl(this._self, this._then);

  final _PanelAttackReport _self;
  final $Res Function(_PanelAttackReport) _then;

/// Create a copy of PanelAttackReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? ip = null,Object? to = null,Object? network = null,Object? subject = null,Object? body = null,}) {
  return _then(_PanelAttackReport(
ip: null == ip ? _self.ip : ip // ignore: cast_nullable_to_non_nullable
as String,to: null == to ? _self.to : to // ignore: cast_nullable_to_non_nullable
as String,network: null == network ? _self.network : network // ignore: cast_nullable_to_non_nullable
as String,subject: null == subject ? _self.subject : subject // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelAuditEntry {

 int get id; DateTime? get at; String get action; String get target; String get detail; String get remoteIp; String get actor; int get count; DateTime? get lastAt;
/// Create a copy of PanelAuditEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAuditEntryCopyWith<PanelAuditEntry> get copyWith => _$PanelAuditEntryCopyWithImpl<PanelAuditEntry>(this as PanelAuditEntry, _$identity);

  /// Serializes this PanelAuditEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAuditEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAuditEntry&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.detail, _this.detail) || other.detail == _this.detail)&&(identical(other.remoteIp, _this.remoteIp) || other.remoteIp == _this.remoteIp)&&(identical(other.actor, _this.actor) || other.actor == _this.actor)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.lastAt, _this.lastAt) || other.lastAt == _this.lastAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAuditEntry;
  return Object.hash(runtimeType,_this.id,_this.at,_this.action,_this.target,_this.detail,_this.remoteIp,_this.actor,_this.count,_this.lastAt);
}

@override
String toString() {
  final _this = this as PanelAuditEntry;
  return 'PanelAuditEntry(id: ${_this.id}, at: ${_this.at}, action: ${_this.action}, target: ${_this.target}, detail: ${_this.detail}, remoteIp: ${_this.remoteIp}, actor: ${_this.actor}, count: ${_this.count}, lastAt: ${_this.lastAt})';
}


}

/// @nodoc
abstract mixin class $PanelAuditEntryCopyWith<$Res>  {
  factory $PanelAuditEntryCopyWith(PanelAuditEntry value, $Res Function(PanelAuditEntry) _then) = _$PanelAuditEntryCopyWithImpl;
@useResult
$Res call({
 int id, DateTime? at, String action, String target, String detail, String remoteIp, String actor, int count, DateTime? lastAt
});




}
/// @nodoc
class _$PanelAuditEntryCopyWithImpl<$Res>
    implements $PanelAuditEntryCopyWith<$Res> {
  _$PanelAuditEntryCopyWithImpl(this._self, this._then);

  final PanelAuditEntry _self;
  final $Res Function(PanelAuditEntry) _then;

/// Create a copy of PanelAuditEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? at = freezed,Object? action = null,Object? target = null,Object? detail = null,Object? remoteIp = null,Object? actor = null,Object? count = null,Object? lastAt = freezed,}) {
  return _then(PanelAuditEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,remoteIp: null == remoteIp ? _self.remoteIp : remoteIp // ignore: cast_nullable_to_non_nullable
as String,actor: null == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,lastAt: freezed == lastAt ? _self.lastAt : lastAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAuditEntry].
extension PanelAuditEntryPatterns on PanelAuditEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAuditEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAuditEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAuditEntry value)  $default,){
final _that = this;
switch (_that) {
case _PanelAuditEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAuditEntry value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAuditEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  DateTime? at,  String action,  String target,  String detail,  String remoteIp,  String actor,  int count,  DateTime? lastAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAuditEntry() when $default != null:
return $default(_that.id,_that.at,_that.action,_that.target,_that.detail,_that.remoteIp,_that.actor,_that.count,_that.lastAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  DateTime? at,  String action,  String target,  String detail,  String remoteIp,  String actor,  int count,  DateTime? lastAt)  $default,) {final _that = this;
switch (_that) {
case _PanelAuditEntry():
return $default(_that.id,_that.at,_that.action,_that.target,_that.detail,_that.remoteIp,_that.actor,_that.count,_that.lastAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  DateTime? at,  String action,  String target,  String detail,  String remoteIp,  String actor,  int count,  DateTime? lastAt)?  $default,) {final _that = this;
switch (_that) {
case _PanelAuditEntry() when $default != null:
return $default(_that.id,_that.at,_that.action,_that.target,_that.detail,_that.remoteIp,_that.actor,_that.count,_that.lastAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAuditEntry implements PanelAuditEntry {
  const _PanelAuditEntry({required this.id, this.at, this.action = '', this.target = '', this.detail = '', this.remoteIp = '', this.actor = '', this.count = 1, this.lastAt});
  factory _PanelAuditEntry.fromJson(Map<String, dynamic> json) => _$PanelAuditEntryFromJson(json);

@override final  int id;
@override final  DateTime? at;
@override@JsonKey() final  String action;
@override@JsonKey() final  String target;
@override@JsonKey() final  String detail;
@override@JsonKey() final  String remoteIp;
@override@JsonKey() final  String actor;
@override@JsonKey() final  int count;
@override final  DateTime? lastAt;

/// Create a copy of PanelAuditEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAuditEntryCopyWith<_PanelAuditEntry> get copyWith => __$PanelAuditEntryCopyWithImpl<_PanelAuditEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAuditEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAuditEntry&&(identical(other.id, id) || other.id == id)&&(identical(other.at, at) || other.at == at)&&(identical(other.action, action) || other.action == action)&&(identical(other.target, target) || other.target == target)&&(identical(other.detail, detail) || other.detail == detail)&&(identical(other.remoteIp, remoteIp) || other.remoteIp == remoteIp)&&(identical(other.actor, actor) || other.actor == actor)&&(identical(other.count, count) || other.count == count)&&(identical(other.lastAt, lastAt) || other.lastAt == lastAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,at,action,target,detail,remoteIp,actor,count,lastAt);
}

@override
String toString() {
    return 'PanelAuditEntry(id: $id, at: $at, action: $action, target: $target, detail: $detail, remoteIp: $remoteIp, actor: $actor, count: $count, lastAt: $lastAt)';
}


}

/// @nodoc
abstract mixin class _$PanelAuditEntryCopyWith<$Res> implements $PanelAuditEntryCopyWith<$Res> {
  factory _$PanelAuditEntryCopyWith(_PanelAuditEntry value, $Res Function(_PanelAuditEntry) _then) = __$PanelAuditEntryCopyWithImpl;
@override @useResult
$Res call({
 int id, DateTime? at, String action, String target, String detail, String remoteIp, String actor, int count, DateTime? lastAt
});




}
/// @nodoc
class __$PanelAuditEntryCopyWithImpl<$Res>
    implements _$PanelAuditEntryCopyWith<$Res> {
  __$PanelAuditEntryCopyWithImpl(this._self, this._then);

  final _PanelAuditEntry _self;
  final $Res Function(_PanelAuditEntry) _then;

/// Create a copy of PanelAuditEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? at = freezed,Object? action = null,Object? target = null,Object? detail = null,Object? remoteIp = null,Object? actor = null,Object? count = null,Object? lastAt = freezed,}) {
  return _then(_PanelAuditEntry(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,detail: null == detail ? _self.detail : detail // ignore: cast_nullable_to_non_nullable
as String,remoteIp: null == remoteIp ? _self.remoteIp : remoteIp // ignore: cast_nullable_to_non_nullable
as String,actor: null == actor ? _self.actor : actor // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,lastAt: freezed == lastAt ? _self.lastAt : lastAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PanelTrafficPolicy {

 bool get blockChina; bool get blockBitTorrent; bool get blockIPv6; bool get ipv4Only; List<String> get dnsServers;@JsonKey(includeToJson: false) List<String> get defaultDnsServers;
/// Create a copy of PanelTrafficPolicy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelTrafficPolicyCopyWith<PanelTrafficPolicy> get copyWith => _$PanelTrafficPolicyCopyWithImpl<PanelTrafficPolicy>(this as PanelTrafficPolicy, _$identity);

  /// Serializes this PanelTrafficPolicy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelTrafficPolicy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelTrafficPolicy&&(identical(other.blockChina, _this.blockChina) || other.blockChina == _this.blockChina)&&(identical(other.blockBitTorrent, _this.blockBitTorrent) || other.blockBitTorrent == _this.blockBitTorrent)&&(identical(other.blockIPv6, _this.blockIPv6) || other.blockIPv6 == _this.blockIPv6)&&(identical(other.ipv4Only, _this.ipv4Only) || other.ipv4Only == _this.ipv4Only)&&const DeepCollectionEquality().equals(other.dnsServers, _this.dnsServers)&&const DeepCollectionEquality().equals(other.defaultDnsServers, _this.defaultDnsServers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelTrafficPolicy;
  return Object.hash(runtimeType,_this.blockChina,_this.blockBitTorrent,_this.blockIPv6,_this.ipv4Only,const DeepCollectionEquality().hash(_this.dnsServers),const DeepCollectionEquality().hash(_this.defaultDnsServers));
}

@override
String toString() {
  final _this = this as PanelTrafficPolicy;
  return 'PanelTrafficPolicy(blockChina: ${_this.blockChina}, blockBitTorrent: ${_this.blockBitTorrent}, blockIPv6: ${_this.blockIPv6}, ipv4Only: ${_this.ipv4Only}, dnsServers: ${_this.dnsServers}, defaultDnsServers: ${_this.defaultDnsServers})';
}


}

/// @nodoc
abstract mixin class $PanelTrafficPolicyCopyWith<$Res>  {
  factory $PanelTrafficPolicyCopyWith(PanelTrafficPolicy value, $Res Function(PanelTrafficPolicy) _then) = _$PanelTrafficPolicyCopyWithImpl;
@useResult
$Res call({
 bool blockChina, bool blockBitTorrent, bool blockIPv6, bool ipv4Only, List<String> dnsServers,@JsonKey(includeToJson: false) List<String> defaultDnsServers
});




}
/// @nodoc
class _$PanelTrafficPolicyCopyWithImpl<$Res>
    implements $PanelTrafficPolicyCopyWith<$Res> {
  _$PanelTrafficPolicyCopyWithImpl(this._self, this._then);

  final PanelTrafficPolicy _self;
  final $Res Function(PanelTrafficPolicy) _then;

/// Create a copy of PanelTrafficPolicy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? blockChina = null,Object? blockBitTorrent = null,Object? blockIPv6 = null,Object? ipv4Only = null,Object? dnsServers = null,Object? defaultDnsServers = null,}) {
  return _then(PanelTrafficPolicy(
blockChina: null == blockChina ? _self.blockChina : blockChina // ignore: cast_nullable_to_non_nullable
as bool,blockBitTorrent: null == blockBitTorrent ? _self.blockBitTorrent : blockBitTorrent // ignore: cast_nullable_to_non_nullable
as bool,blockIPv6: null == blockIPv6 ? _self.blockIPv6 : blockIPv6 // ignore: cast_nullable_to_non_nullable
as bool,ipv4Only: null == ipv4Only ? _self.ipv4Only : ipv4Only // ignore: cast_nullable_to_non_nullable
as bool,dnsServers: null == dnsServers ? _self.dnsServers : dnsServers // ignore: cast_nullable_to_non_nullable
as List<String>,defaultDnsServers: null == defaultDnsServers ? _self.defaultDnsServers : defaultDnsServers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelTrafficPolicy].
extension PanelTrafficPolicyPatterns on PanelTrafficPolicy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelTrafficPolicy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelTrafficPolicy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelTrafficPolicy value)  $default,){
final _that = this;
switch (_that) {
case _PanelTrafficPolicy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelTrafficPolicy value)?  $default,){
final _that = this;
switch (_that) {
case _PanelTrafficPolicy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool blockChina,  bool blockBitTorrent,  bool blockIPv6,  bool ipv4Only,  List<String> dnsServers, @JsonKey(includeToJson: false)  List<String> defaultDnsServers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelTrafficPolicy() when $default != null:
return $default(_that.blockChina,_that.blockBitTorrent,_that.blockIPv6,_that.ipv4Only,_that.dnsServers,_that.defaultDnsServers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool blockChina,  bool blockBitTorrent,  bool blockIPv6,  bool ipv4Only,  List<String> dnsServers, @JsonKey(includeToJson: false)  List<String> defaultDnsServers)  $default,) {final _that = this;
switch (_that) {
case _PanelTrafficPolicy():
return $default(_that.blockChina,_that.blockBitTorrent,_that.blockIPv6,_that.ipv4Only,_that.dnsServers,_that.defaultDnsServers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool blockChina,  bool blockBitTorrent,  bool blockIPv6,  bool ipv4Only,  List<String> dnsServers, @JsonKey(includeToJson: false)  List<String> defaultDnsServers)?  $default,) {final _that = this;
switch (_that) {
case _PanelTrafficPolicy() when $default != null:
return $default(_that.blockChina,_that.blockBitTorrent,_that.blockIPv6,_that.ipv4Only,_that.dnsServers,_that.defaultDnsServers);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelTrafficPolicy implements PanelTrafficPolicy {
  const _PanelTrafficPolicy({this.blockChina = true, this.blockBitTorrent = true, this.blockIPv6 = true, this.ipv4Only = true,  List<String> dnsServers = const [], @JsonKey(includeToJson: false)  List<String> defaultDnsServers = const []}): _dnsServers = dnsServers,_defaultDnsServers = defaultDnsServers;
  factory _PanelTrafficPolicy.fromJson(Map<String, dynamic> json) => _$PanelTrafficPolicyFromJson(json);

@override@JsonKey() final  bool blockChina;
@override@JsonKey() final  bool blockBitTorrent;
@override@JsonKey() final  bool blockIPv6;
@override@JsonKey() final  bool ipv4Only;
 final  List<String> _dnsServers;
@override@JsonKey() List<String> get dnsServers {
  if (_dnsServers is EqualUnmodifiableListView) return _dnsServers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dnsServers);
}

 final  List<String> _defaultDnsServers;
@override@JsonKey(includeToJson: false) List<String> get defaultDnsServers {
  if (_defaultDnsServers is EqualUnmodifiableListView) return _defaultDnsServers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_defaultDnsServers);
}


/// Create a copy of PanelTrafficPolicy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelTrafficPolicyCopyWith<_PanelTrafficPolicy> get copyWith => __$PanelTrafficPolicyCopyWithImpl<_PanelTrafficPolicy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelTrafficPolicyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelTrafficPolicy&&(identical(other.blockChina, blockChina) || other.blockChina == blockChina)&&(identical(other.blockBitTorrent, blockBitTorrent) || other.blockBitTorrent == blockBitTorrent)&&(identical(other.blockIPv6, blockIPv6) || other.blockIPv6 == blockIPv6)&&(identical(other.ipv4Only, ipv4Only) || other.ipv4Only == ipv4Only)&&const DeepCollectionEquality().equals(other.dnsServers, _dnsServers)&&const DeepCollectionEquality().equals(other.defaultDnsServers, _defaultDnsServers));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,blockChina,blockBitTorrent,blockIPv6,ipv4Only,const DeepCollectionEquality().hash(_dnsServers),const DeepCollectionEquality().hash(_defaultDnsServers));
}

@override
String toString() {
    return 'PanelTrafficPolicy(blockChina: $blockChina, blockBitTorrent: $blockBitTorrent, blockIPv6: $blockIPv6, ipv4Only: $ipv4Only, dnsServers: $dnsServers, defaultDnsServers: $defaultDnsServers)';
}


}

/// @nodoc
abstract mixin class _$PanelTrafficPolicyCopyWith<$Res> implements $PanelTrafficPolicyCopyWith<$Res> {
  factory _$PanelTrafficPolicyCopyWith(_PanelTrafficPolicy value, $Res Function(_PanelTrafficPolicy) _then) = __$PanelTrafficPolicyCopyWithImpl;
@override @useResult
$Res call({
 bool blockChina, bool blockBitTorrent, bool blockIPv6, bool ipv4Only, List<String> dnsServers,@JsonKey(includeToJson: false) List<String> defaultDnsServers
});




}
/// @nodoc
class __$PanelTrafficPolicyCopyWithImpl<$Res>
    implements _$PanelTrafficPolicyCopyWith<$Res> {
  __$PanelTrafficPolicyCopyWithImpl(this._self, this._then);

  final _PanelTrafficPolicy _self;
  final $Res Function(_PanelTrafficPolicy) _then;

/// Create a copy of PanelTrafficPolicy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? blockChina = null,Object? blockBitTorrent = null,Object? blockIPv6 = null,Object? ipv4Only = null,Object? dnsServers = null,Object? defaultDnsServers = null,}) {
  return _then(_PanelTrafficPolicy(
blockChina: null == blockChina ? _self.blockChina : blockChina // ignore: cast_nullable_to_non_nullable
as bool,blockBitTorrent: null == blockBitTorrent ? _self.blockBitTorrent : blockBitTorrent // ignore: cast_nullable_to_non_nullable
as bool,blockIPv6: null == blockIPv6 ? _self.blockIPv6 : blockIPv6 // ignore: cast_nullable_to_non_nullable
as bool,ipv4Only: null == ipv4Only ? _self.ipv4Only : ipv4Only // ignore: cast_nullable_to_non_nullable
as bool,dnsServers: null == dnsServers ? _self._dnsServers : dnsServers // ignore: cast_nullable_to_non_nullable
as List<String>,defaultDnsServers: null == defaultDnsServers ? _self._defaultDnsServers : defaultDnsServers // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$PanelConnectionPolicy {

 int get connIdle; int get handshake;@JsonKey(includeToJson: false) int get defaultConnIdle;@JsonKey(includeToJson: false) int get defaultHandshake;
/// Create a copy of PanelConnectionPolicy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelConnectionPolicyCopyWith<PanelConnectionPolicy> get copyWith => _$PanelConnectionPolicyCopyWithImpl<PanelConnectionPolicy>(this as PanelConnectionPolicy, _$identity);

  /// Serializes this PanelConnectionPolicy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelConnectionPolicy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelConnectionPolicy&&(identical(other.connIdle, _this.connIdle) || other.connIdle == _this.connIdle)&&(identical(other.handshake, _this.handshake) || other.handshake == _this.handshake)&&(identical(other.defaultConnIdle, _this.defaultConnIdle) || other.defaultConnIdle == _this.defaultConnIdle)&&(identical(other.defaultHandshake, _this.defaultHandshake) || other.defaultHandshake == _this.defaultHandshake));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelConnectionPolicy;
  return Object.hash(runtimeType,_this.connIdle,_this.handshake,_this.defaultConnIdle,_this.defaultHandshake);
}

@override
String toString() {
  final _this = this as PanelConnectionPolicy;
  return 'PanelConnectionPolicy(connIdle: ${_this.connIdle}, handshake: ${_this.handshake}, defaultConnIdle: ${_this.defaultConnIdle}, defaultHandshake: ${_this.defaultHandshake})';
}


}

/// @nodoc
abstract mixin class $PanelConnectionPolicyCopyWith<$Res>  {
  factory $PanelConnectionPolicyCopyWith(PanelConnectionPolicy value, $Res Function(PanelConnectionPolicy) _then) = _$PanelConnectionPolicyCopyWithImpl;
@useResult
$Res call({
 int connIdle, int handshake,@JsonKey(includeToJson: false) int defaultConnIdle,@JsonKey(includeToJson: false) int defaultHandshake
});




}
/// @nodoc
class _$PanelConnectionPolicyCopyWithImpl<$Res>
    implements $PanelConnectionPolicyCopyWith<$Res> {
  _$PanelConnectionPolicyCopyWithImpl(this._self, this._then);

  final PanelConnectionPolicy _self;
  final $Res Function(PanelConnectionPolicy) _then;

/// Create a copy of PanelConnectionPolicy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? connIdle = null,Object? handshake = null,Object? defaultConnIdle = null,Object? defaultHandshake = null,}) {
  return _then(PanelConnectionPolicy(
connIdle: null == connIdle ? _self.connIdle : connIdle // ignore: cast_nullable_to_non_nullable
as int,handshake: null == handshake ? _self.handshake : handshake // ignore: cast_nullable_to_non_nullable
as int,defaultConnIdle: null == defaultConnIdle ? _self.defaultConnIdle : defaultConnIdle // ignore: cast_nullable_to_non_nullable
as int,defaultHandshake: null == defaultHandshake ? _self.defaultHandshake : defaultHandshake // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelConnectionPolicy].
extension PanelConnectionPolicyPatterns on PanelConnectionPolicy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelConnectionPolicy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelConnectionPolicy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelConnectionPolicy value)  $default,){
final _that = this;
switch (_that) {
case _PanelConnectionPolicy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelConnectionPolicy value)?  $default,){
final _that = this;
switch (_that) {
case _PanelConnectionPolicy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int connIdle,  int handshake, @JsonKey(includeToJson: false)  int defaultConnIdle, @JsonKey(includeToJson: false)  int defaultHandshake)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelConnectionPolicy() when $default != null:
return $default(_that.connIdle,_that.handshake,_that.defaultConnIdle,_that.defaultHandshake);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int connIdle,  int handshake, @JsonKey(includeToJson: false)  int defaultConnIdle, @JsonKey(includeToJson: false)  int defaultHandshake)  $default,) {final _that = this;
switch (_that) {
case _PanelConnectionPolicy():
return $default(_that.connIdle,_that.handshake,_that.defaultConnIdle,_that.defaultHandshake);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int connIdle,  int handshake, @JsonKey(includeToJson: false)  int defaultConnIdle, @JsonKey(includeToJson: false)  int defaultHandshake)?  $default,) {final _that = this;
switch (_that) {
case _PanelConnectionPolicy() when $default != null:
return $default(_that.connIdle,_that.handshake,_that.defaultConnIdle,_that.defaultHandshake);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelConnectionPolicy implements PanelConnectionPolicy {
  const _PanelConnectionPolicy({this.connIdle = 0, this.handshake = 0, @JsonKey(includeToJson: false) this.defaultConnIdle = 180, @JsonKey(includeToJson: false) this.defaultHandshake = 4});
  factory _PanelConnectionPolicy.fromJson(Map<String, dynamic> json) => _$PanelConnectionPolicyFromJson(json);

@override@JsonKey() final  int connIdle;
@override@JsonKey() final  int handshake;
@override@JsonKey(includeToJson: false) final  int defaultConnIdle;
@override@JsonKey(includeToJson: false) final  int defaultHandshake;

/// Create a copy of PanelConnectionPolicy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelConnectionPolicyCopyWith<_PanelConnectionPolicy> get copyWith => __$PanelConnectionPolicyCopyWithImpl<_PanelConnectionPolicy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelConnectionPolicyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelConnectionPolicy&&(identical(other.connIdle, connIdle) || other.connIdle == connIdle)&&(identical(other.handshake, handshake) || other.handshake == handshake)&&(identical(other.defaultConnIdle, defaultConnIdle) || other.defaultConnIdle == defaultConnIdle)&&(identical(other.defaultHandshake, defaultHandshake) || other.defaultHandshake == defaultHandshake));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,connIdle,handshake,defaultConnIdle,defaultHandshake);
}

@override
String toString() {
    return 'PanelConnectionPolicy(connIdle: $connIdle, handshake: $handshake, defaultConnIdle: $defaultConnIdle, defaultHandshake: $defaultHandshake)';
}


}

/// @nodoc
abstract mixin class _$PanelConnectionPolicyCopyWith<$Res> implements $PanelConnectionPolicyCopyWith<$Res> {
  factory _$PanelConnectionPolicyCopyWith(_PanelConnectionPolicy value, $Res Function(_PanelConnectionPolicy) _then) = __$PanelConnectionPolicyCopyWithImpl;
@override @useResult
$Res call({
 int connIdle, int handshake,@JsonKey(includeToJson: false) int defaultConnIdle,@JsonKey(includeToJson: false) int defaultHandshake
});




}
/// @nodoc
class __$PanelConnectionPolicyCopyWithImpl<$Res>
    implements _$PanelConnectionPolicyCopyWith<$Res> {
  __$PanelConnectionPolicyCopyWithImpl(this._self, this._then);

  final _PanelConnectionPolicy _self;
  final $Res Function(_PanelConnectionPolicy) _then;

/// Create a copy of PanelConnectionPolicy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? connIdle = null,Object? handshake = null,Object? defaultConnIdle = null,Object? defaultHandshake = null,}) {
  return _then(_PanelConnectionPolicy(
connIdle: null == connIdle ? _self.connIdle : connIdle // ignore: cast_nullable_to_non_nullable
as int,handshake: null == handshake ? _self.handshake : handshake // ignore: cast_nullable_to_non_nullable
as int,defaultConnIdle: null == defaultConnIdle ? _self.defaultConnIdle : defaultConnIdle // ignore: cast_nullable_to_non_nullable
as int,defaultHandshake: null == defaultHandshake ? _self.defaultHandshake : defaultHandshake // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelAppOpen {

 String get kind; String get command; int get port;
/// Create a copy of PanelAppOpen
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAppOpenCopyWith<PanelAppOpen> get copyWith => _$PanelAppOpenCopyWithImpl<PanelAppOpen>(this as PanelAppOpen, _$identity);

  /// Serializes this PanelAppOpen to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAppOpen;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAppOpen&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.command, _this.command) || other.command == _this.command)&&(identical(other.port, _this.port) || other.port == _this.port));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAppOpen;
  return Object.hash(runtimeType,_this.kind,_this.command,_this.port);
}

@override
String toString() {
  final _this = this as PanelAppOpen;
  return 'PanelAppOpen(kind: ${_this.kind}, command: ${_this.command}, port: ${_this.port})';
}


}

/// @nodoc
abstract mixin class $PanelAppOpenCopyWith<$Res>  {
  factory $PanelAppOpenCopyWith(PanelAppOpen value, $Res Function(PanelAppOpen) _then) = _$PanelAppOpenCopyWithImpl;
@useResult
$Res call({
 String kind, String command, int port
});




}
/// @nodoc
class _$PanelAppOpenCopyWithImpl<$Res>
    implements $PanelAppOpenCopyWith<$Res> {
  _$PanelAppOpenCopyWithImpl(this._self, this._then);

  final PanelAppOpen _self;
  final $Res Function(PanelAppOpen) _then;

/// Create a copy of PanelAppOpen
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? command = null,Object? port = null,}) {
  return _then(PanelAppOpen(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAppOpen].
extension PanelAppOpenPatterns on PanelAppOpen {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAppOpen value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAppOpen() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAppOpen value)  $default,){
final _that = this;
switch (_that) {
case _PanelAppOpen():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAppOpen value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAppOpen() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String kind,  String command,  int port)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAppOpen() when $default != null:
return $default(_that.kind,_that.command,_that.port);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String kind,  String command,  int port)  $default,) {final _that = this;
switch (_that) {
case _PanelAppOpen():
return $default(_that.kind,_that.command,_that.port);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String kind,  String command,  int port)?  $default,) {final _that = this;
switch (_that) {
case _PanelAppOpen() when $default != null:
return $default(_that.kind,_that.command,_that.port);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAppOpen implements PanelAppOpen {
  const _PanelAppOpen({this.kind = '', this.command = '', this.port = 0});
  factory _PanelAppOpen.fromJson(Map<String, dynamic> json) => _$PanelAppOpenFromJson(json);

@override@JsonKey() final  String kind;
@override@JsonKey() final  String command;
@override@JsonKey() final  int port;

/// Create a copy of PanelAppOpen
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAppOpenCopyWith<_PanelAppOpen> get copyWith => __$PanelAppOpenCopyWithImpl<_PanelAppOpen>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAppOpenToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAppOpen&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.command, command) || other.command == command)&&(identical(other.port, port) || other.port == port));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,kind,command,port);
}

@override
String toString() {
    return 'PanelAppOpen(kind: $kind, command: $command, port: $port)';
}


}

/// @nodoc
abstract mixin class _$PanelAppOpenCopyWith<$Res> implements $PanelAppOpenCopyWith<$Res> {
  factory _$PanelAppOpenCopyWith(_PanelAppOpen value, $Res Function(_PanelAppOpen) _then) = __$PanelAppOpenCopyWithImpl;
@override @useResult
$Res call({
 String kind, String command, int port
});




}
/// @nodoc
class __$PanelAppOpenCopyWithImpl<$Res>
    implements _$PanelAppOpenCopyWith<$Res> {
  __$PanelAppOpenCopyWithImpl(this._self, this._then);

  final _PanelAppOpen _self;
  final $Res Function(_PanelAppOpen) _then;

/// Create a copy of PanelAppOpen
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? command = null,Object? port = null,}) {
  return _then(_PanelAppOpen(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,command: null == command ? _self.command : command // ignore: cast_nullable_to_non_nullable
as String,port: null == port ? _self.port : port // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PanelAppCopy {

 String get account; String get version;
/// Create a copy of PanelAppCopy
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAppCopyCopyWith<PanelAppCopy> get copyWith => _$PanelAppCopyCopyWithImpl<PanelAppCopy>(this as PanelAppCopy, _$identity);

  /// Serializes this PanelAppCopy to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAppCopy;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAppCopy&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.version, _this.version) || other.version == _this.version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAppCopy;
  return Object.hash(runtimeType,_this.account,_this.version);
}

@override
String toString() {
  final _this = this as PanelAppCopy;
  return 'PanelAppCopy(account: ${_this.account}, version: ${_this.version})';
}


}

/// @nodoc
abstract mixin class $PanelAppCopyCopyWith<$Res>  {
  factory $PanelAppCopyCopyWith(PanelAppCopy value, $Res Function(PanelAppCopy) _then) = _$PanelAppCopyCopyWithImpl;
@useResult
$Res call({
 String account, String version
});




}
/// @nodoc
class _$PanelAppCopyCopyWithImpl<$Res>
    implements $PanelAppCopyCopyWith<$Res> {
  _$PanelAppCopyCopyWithImpl(this._self, this._then);

  final PanelAppCopy _self;
  final $Res Function(PanelAppCopy) _then;

/// Create a copy of PanelAppCopy
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? account = null,Object? version = null,}) {
  return _then(PanelAppCopy(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAppCopy].
extension PanelAppCopyPatterns on PanelAppCopy {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAppCopy value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAppCopy() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAppCopy value)  $default,){
final _that = this;
switch (_that) {
case _PanelAppCopy():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAppCopy value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAppCopy() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String account,  String version)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAppCopy() when $default != null:
return $default(_that.account,_that.version);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String account,  String version)  $default,) {final _that = this;
switch (_that) {
case _PanelAppCopy():
return $default(_that.account,_that.version);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String account,  String version)?  $default,) {final _that = this;
switch (_that) {
case _PanelAppCopy() when $default != null:
return $default(_that.account,_that.version);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAppCopy implements PanelAppCopy {
  const _PanelAppCopy({this.account = '', this.version = ''});
  factory _PanelAppCopy.fromJson(Map<String, dynamic> json) => _$PanelAppCopyFromJson(json);

@override@JsonKey() final  String account;
@override@JsonKey() final  String version;

/// Create a copy of PanelAppCopy
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAppCopyCopyWith<_PanelAppCopy> get copyWith => __$PanelAppCopyCopyWithImpl<_PanelAppCopy>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAppCopyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAppCopy&&(identical(other.account, account) || other.account == account)&&(identical(other.version, version) || other.version == version));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,account,version);
}

@override
String toString() {
    return 'PanelAppCopy(account: $account, version: $version)';
}


}

/// @nodoc
abstract mixin class _$PanelAppCopyCopyWith<$Res> implements $PanelAppCopyCopyWith<$Res> {
  factory _$PanelAppCopyCopyWith(_PanelAppCopy value, $Res Function(_PanelAppCopy) _then) = __$PanelAppCopyCopyWithImpl;
@override @useResult
$Res call({
 String account, String version
});




}
/// @nodoc
class __$PanelAppCopyCopyWithImpl<$Res>
    implements _$PanelAppCopyCopyWith<$Res> {
  __$PanelAppCopyCopyWithImpl(this._self, this._then);

  final _PanelAppCopy _self;
  final $Res Function(_PanelAppCopy) _then;

/// Create a copy of PanelAppCopy
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? account = null,Object? version = null,}) {
  return _then(_PanelAppCopy(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PanelApp {

 String get id; String get category; PanelAppOpen? get open; List<int> get ports; bool get service; bool get installed; String get version; String get status; List<PanelAppCopy> get others;
/// Create a copy of PanelApp
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAppCopyWith<PanelApp> get copyWith => _$PanelAppCopyWithImpl<PanelApp>(this as PanelApp, _$identity);

  /// Serializes this PanelApp to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelApp;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelApp&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.open, _this.open) || other.open == _this.open)&&const DeepCollectionEquality().equals(other.ports, _this.ports)&&(identical(other.service, _this.service) || other.service == _this.service)&&(identical(other.installed, _this.installed) || other.installed == _this.installed)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.others, _this.others));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelApp;
  return Object.hash(runtimeType,_this.id,_this.category,_this.open,const DeepCollectionEquality().hash(_this.ports),_this.service,_this.installed,_this.version,_this.status,const DeepCollectionEquality().hash(_this.others));
}

@override
String toString() {
  final _this = this as PanelApp;
  return 'PanelApp(id: ${_this.id}, category: ${_this.category}, open: ${_this.open}, ports: ${_this.ports}, service: ${_this.service}, installed: ${_this.installed}, version: ${_this.version}, status: ${_this.status}, others: ${_this.others})';
}


}

/// @nodoc
abstract mixin class $PanelAppCopyWith<$Res>  {
  factory $PanelAppCopyWith(PanelApp value, $Res Function(PanelApp) _then) = _$PanelAppCopyWithImpl;
@useResult
$Res call({
 String id, String category, PanelAppOpen? open, List<int> ports, bool service, bool installed, String version, String status, List<PanelAppCopy> others
});


$PanelAppOpenCopyWith<$Res>? get open;

}
/// @nodoc
class _$PanelAppCopyWithImpl<$Res>
    implements $PanelAppCopyWith<$Res> {
  _$PanelAppCopyWithImpl(this._self, this._then);

  final PanelApp _self;
  final $Res Function(PanelApp) _then;

/// Create a copy of PanelApp
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? open = freezed,Object? ports = null,Object? service = null,Object? installed = null,Object? version = null,Object? status = null,Object? others = null,}) {
  return _then(PanelApp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,open: freezed == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as PanelAppOpen?,ports: null == ports ? _self.ports : ports // ignore: cast_nullable_to_non_nullable
as List<int>,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as bool,installed: null == installed ? _self.installed : installed // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,others: null == others ? _self.others : others // ignore: cast_nullable_to_non_nullable
as List<PanelAppCopy>,
  ));
}
/// Create a copy of PanelApp
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAppOpenCopyWith<$Res>? get open {
    if (_self.open == null) {
    return null;
  }

  return $PanelAppOpenCopyWith<$Res>(_self.open!, (value) {
    return _then(_self.copyWith(open: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelApp].
extension PanelAppPatterns on PanelApp {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelApp value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelApp() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelApp value)  $default,){
final _that = this;
switch (_that) {
case _PanelApp():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelApp value)?  $default,){
final _that = this;
switch (_that) {
case _PanelApp() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String category,  PanelAppOpen? open,  List<int> ports,  bool service,  bool installed,  String version,  String status,  List<PanelAppCopy> others)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelApp() when $default != null:
return $default(_that.id,_that.category,_that.open,_that.ports,_that.service,_that.installed,_that.version,_that.status,_that.others);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String category,  PanelAppOpen? open,  List<int> ports,  bool service,  bool installed,  String version,  String status,  List<PanelAppCopy> others)  $default,) {final _that = this;
switch (_that) {
case _PanelApp():
return $default(_that.id,_that.category,_that.open,_that.ports,_that.service,_that.installed,_that.version,_that.status,_that.others);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String category,  PanelAppOpen? open,  List<int> ports,  bool service,  bool installed,  String version,  String status,  List<PanelAppCopy> others)?  $default,) {final _that = this;
switch (_that) {
case _PanelApp() when $default != null:
return $default(_that.id,_that.category,_that.open,_that.ports,_that.service,_that.installed,_that.version,_that.status,_that.others);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelApp implements PanelApp {
  const _PanelApp({required this.id, this.category = '', this.open,  List<int> ports = const [], this.service = false, this.installed = false, this.version = '', this.status = '',  List<PanelAppCopy> others = const []}): _ports = ports,_others = others;
  factory _PanelApp.fromJson(Map<String, dynamic> json) => _$PanelAppFromJson(json);

@override final  String id;
@override@JsonKey() final  String category;
@override final  PanelAppOpen? open;
 final  List<int> _ports;
@override@JsonKey() List<int> get ports {
  if (_ports is EqualUnmodifiableListView) return _ports;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_ports);
}

@override@JsonKey() final  bool service;
@override@JsonKey() final  bool installed;
@override@JsonKey() final  String version;
@override@JsonKey() final  String status;
 final  List<PanelAppCopy> _others;
@override@JsonKey() List<PanelAppCopy> get others {
  if (_others is EqualUnmodifiableListView) return _others;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_others);
}


/// Create a copy of PanelApp
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAppCopyWith<_PanelApp> get copyWith => __$PanelAppCopyWithImpl<_PanelApp>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAppToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelApp&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.open, open) || other.open == open)&&const DeepCollectionEquality().equals(other.ports, _ports)&&(identical(other.service, service) || other.service == service)&&(identical(other.installed, installed) || other.installed == installed)&&(identical(other.version, version) || other.version == version)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.others, _others));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,open,const DeepCollectionEquality().hash(_ports),service,installed,version,status,const DeepCollectionEquality().hash(_others));
}

@override
String toString() {
    return 'PanelApp(id: $id, category: $category, open: $open, ports: $ports, service: $service, installed: $installed, version: $version, status: $status, others: $others)';
}


}

/// @nodoc
abstract mixin class _$PanelAppCopyWith<$Res> implements $PanelAppCopyWith<$Res> {
  factory _$PanelAppCopyWith(_PanelApp value, $Res Function(_PanelApp) _then) = __$PanelAppCopyWithImpl;
@override @useResult
$Res call({
 String id, String category, PanelAppOpen? open, List<int> ports, bool service, bool installed, String version, String status, List<PanelAppCopy> others
});


@override $PanelAppOpenCopyWith<$Res>? get open;

}
/// @nodoc
class __$PanelAppCopyWithImpl<$Res>
    implements _$PanelAppCopyWith<$Res> {
  __$PanelAppCopyWithImpl(this._self, this._then);

  final _PanelApp _self;
  final $Res Function(_PanelApp) _then;

/// Create a copy of PanelApp
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? open = freezed,Object? ports = null,Object? service = null,Object? installed = null,Object? version = null,Object? status = null,Object? others = null,}) {
  return _then(_PanelApp(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,open: freezed == open ? _self.open : open // ignore: cast_nullable_to_non_nullable
as PanelAppOpen?,ports: null == ports ? _self._ports : ports // ignore: cast_nullable_to_non_nullable
as List<int>,service: null == service ? _self.service : service // ignore: cast_nullable_to_non_nullable
as bool,installed: null == installed ? _self.installed : installed // ignore: cast_nullable_to_non_nullable
as bool,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,others: null == others ? _self._others : others // ignore: cast_nullable_to_non_nullable
as List<PanelAppCopy>,
  ));
}

/// Create a copy of PanelApp
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAppOpenCopyWith<$Res>? get open {
    if (_self.open == null) {
    return null;
  }

  return $PanelAppOpenCopyWith<$Res>(_self.open!, (value) {
    return _then(_self.copyWith(open: value));
  });
}
}


/// @nodoc
mixin _$PanelAppJob {

 String get app; String get action; String get target; String get state; DateTime? get startedAt; DateTime? get endedAt; String get error; List<String> get log;
/// Create a copy of PanelAppJob
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAppJobCopyWith<PanelAppJob> get copyWith => _$PanelAppJobCopyWithImpl<PanelAppJob>(this as PanelAppJob, _$identity);

  /// Serializes this PanelAppJob to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelAppJob;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelAppJob&&(identical(other.app, _this.app) || other.app == _this.app)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.target, _this.target) || other.target == _this.target)&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt)&&(identical(other.error, _this.error) || other.error == _this.error)&&const DeepCollectionEquality().equals(other.log, _this.log));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelAppJob;
  return Object.hash(runtimeType,_this.app,_this.action,_this.target,_this.state,_this.startedAt,_this.endedAt,_this.error,const DeepCollectionEquality().hash(_this.log));
}

@override
String toString() {
  final _this = this as PanelAppJob;
  return 'PanelAppJob(app: ${_this.app}, action: ${_this.action}, target: ${_this.target}, state: ${_this.state}, startedAt: ${_this.startedAt}, endedAt: ${_this.endedAt}, error: ${_this.error}, log: ${_this.log})';
}


}

/// @nodoc
abstract mixin class $PanelAppJobCopyWith<$Res>  {
  factory $PanelAppJobCopyWith(PanelAppJob value, $Res Function(PanelAppJob) _then) = _$PanelAppJobCopyWithImpl;
@useResult
$Res call({
 String app, String action, String target, String state, DateTime? startedAt, DateTime? endedAt, String error, List<String> log
});




}
/// @nodoc
class _$PanelAppJobCopyWithImpl<$Res>
    implements $PanelAppJobCopyWith<$Res> {
  _$PanelAppJobCopyWithImpl(this._self, this._then);

  final PanelAppJob _self;
  final $Res Function(PanelAppJob) _then;

/// Create a copy of PanelAppJob
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? app = null,Object? action = null,Object? target = null,Object? state = null,Object? startedAt = freezed,Object? endedAt = freezed,Object? error = null,Object? log = null,}) {
  return _then(PanelAppJob(
app: null == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,log: null == log ? _self.log : log // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelAppJob].
extension PanelAppJobPatterns on PanelAppJob {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelAppJob value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelAppJob() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelAppJob value)  $default,){
final _that = this;
switch (_that) {
case _PanelAppJob():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelAppJob value)?  $default,){
final _that = this;
switch (_that) {
case _PanelAppJob() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String app,  String action,  String target,  String state,  DateTime? startedAt,  DateTime? endedAt,  String error,  List<String> log)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelAppJob() when $default != null:
return $default(_that.app,_that.action,_that.target,_that.state,_that.startedAt,_that.endedAt,_that.error,_that.log);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String app,  String action,  String target,  String state,  DateTime? startedAt,  DateTime? endedAt,  String error,  List<String> log)  $default,) {final _that = this;
switch (_that) {
case _PanelAppJob():
return $default(_that.app,_that.action,_that.target,_that.state,_that.startedAt,_that.endedAt,_that.error,_that.log);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String app,  String action,  String target,  String state,  DateTime? startedAt,  DateTime? endedAt,  String error,  List<String> log)?  $default,) {final _that = this;
switch (_that) {
case _PanelAppJob() when $default != null:
return $default(_that.app,_that.action,_that.target,_that.state,_that.startedAt,_that.endedAt,_that.error,_that.log);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelAppJob implements PanelAppJob {
  const _PanelAppJob({this.app = '', this.action = '', this.target = '', this.state = 'running', this.startedAt, this.endedAt, this.error = '',  List<String> log = const []}): _log = log;
  factory _PanelAppJob.fromJson(Map<String, dynamic> json) => _$PanelAppJobFromJson(json);

@override@JsonKey() final  String app;
@override@JsonKey() final  String action;
@override@JsonKey() final  String target;
@override@JsonKey() final  String state;
@override final  DateTime? startedAt;
@override final  DateTime? endedAt;
@override@JsonKey() final  String error;
 final  List<String> _log;
@override@JsonKey() List<String> get log {
  if (_log is EqualUnmodifiableListView) return _log;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_log);
}


/// Create a copy of PanelAppJob
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAppJobCopyWith<_PanelAppJob> get copyWith => __$PanelAppJobCopyWithImpl<_PanelAppJob>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAppJobToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelAppJob&&(identical(other.app, app) || other.app == app)&&(identical(other.action, action) || other.action == action)&&(identical(other.target, target) || other.target == target)&&(identical(other.state, state) || other.state == state)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.error, error) || other.error == error)&&const DeepCollectionEquality().equals(other.log, _log));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,app,action,target,state,startedAt,endedAt,error,const DeepCollectionEquality().hash(_log));
}

@override
String toString() {
    return 'PanelAppJob(app: $app, action: $action, target: $target, state: $state, startedAt: $startedAt, endedAt: $endedAt, error: $error, log: $log)';
}


}

/// @nodoc
abstract mixin class _$PanelAppJobCopyWith<$Res> implements $PanelAppJobCopyWith<$Res> {
  factory _$PanelAppJobCopyWith(_PanelAppJob value, $Res Function(_PanelAppJob) _then) = __$PanelAppJobCopyWithImpl;
@override @useResult
$Res call({
 String app, String action, String target, String state, DateTime? startedAt, DateTime? endedAt, String error, List<String> log
});




}
/// @nodoc
class __$PanelAppJobCopyWithImpl<$Res>
    implements _$PanelAppJobCopyWith<$Res> {
  __$PanelAppJobCopyWithImpl(this._self, this._then);

  final _PanelAppJob _self;
  final $Res Function(_PanelAppJob) _then;

/// Create a copy of PanelAppJob
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? app = null,Object? action = null,Object? target = null,Object? state = null,Object? startedAt = freezed,Object? endedAt = freezed,Object? error = null,Object? log = null,}) {
  return _then(_PanelAppJob(
app: null == app ? _self.app : app // ignore: cast_nullable_to_non_nullable
as String,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as String,target: null == target ? _self.target : target // ignore: cast_nullable_to_non_nullable
as String,state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,error: null == error ? _self.error : error // ignore: cast_nullable_to_non_nullable
as String,log: null == log ? _self._log : log // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}


/// @nodoc
mixin _$PanelApps {

 bool get supported; String get reason; List<PanelApp> get apps; PanelAppJob? get job;
/// Create a copy of PanelApps
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelAppsCopyWith<PanelApps> get copyWith => _$PanelAppsCopyWithImpl<PanelApps>(this as PanelApps, _$identity);

  /// Serializes this PanelApps to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelApps;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelApps&&(identical(other.supported, _this.supported) || other.supported == _this.supported)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&const DeepCollectionEquality().equals(other.apps, _this.apps)&&(identical(other.job, _this.job) || other.job == _this.job));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelApps;
  return Object.hash(runtimeType,_this.supported,_this.reason,const DeepCollectionEquality().hash(_this.apps),_this.job);
}

@override
String toString() {
  final _this = this as PanelApps;
  return 'PanelApps(supported: ${_this.supported}, reason: ${_this.reason}, apps: ${_this.apps}, job: ${_this.job})';
}


}

/// @nodoc
abstract mixin class $PanelAppsCopyWith<$Res>  {
  factory $PanelAppsCopyWith(PanelApps value, $Res Function(PanelApps) _then) = _$PanelAppsCopyWithImpl;
@useResult
$Res call({
 bool supported, String reason, List<PanelApp> apps, PanelAppJob? job
});


$PanelAppJobCopyWith<$Res>? get job;

}
/// @nodoc
class _$PanelAppsCopyWithImpl<$Res>
    implements $PanelAppsCopyWith<$Res> {
  _$PanelAppsCopyWithImpl(this._self, this._then);

  final PanelApps _self;
  final $Res Function(PanelApps) _then;

/// Create a copy of PanelApps
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supported = null,Object? reason = null,Object? apps = null,Object? job = freezed,}) {
  return _then(PanelApps(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,apps: null == apps ? _self.apps : apps // ignore: cast_nullable_to_non_nullable
as List<PanelApp>,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as PanelAppJob?,
  ));
}
/// Create a copy of PanelApps
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAppJobCopyWith<$Res>? get job {
    if (_self.job == null) {
    return null;
  }

  return $PanelAppJobCopyWith<$Res>(_self.job!, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelApps].
extension PanelAppsPatterns on PanelApps {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelApps value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelApps() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelApps value)  $default,){
final _that = this;
switch (_that) {
case _PanelApps():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelApps value)?  $default,){
final _that = this;
switch (_that) {
case _PanelApps() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool supported,  String reason,  List<PanelApp> apps,  PanelAppJob? job)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelApps() when $default != null:
return $default(_that.supported,_that.reason,_that.apps,_that.job);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool supported,  String reason,  List<PanelApp> apps,  PanelAppJob? job)  $default,) {final _that = this;
switch (_that) {
case _PanelApps():
return $default(_that.supported,_that.reason,_that.apps,_that.job);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool supported,  String reason,  List<PanelApp> apps,  PanelAppJob? job)?  $default,) {final _that = this;
switch (_that) {
case _PanelApps() when $default != null:
return $default(_that.supported,_that.reason,_that.apps,_that.job);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelApps implements PanelApps {
  const _PanelApps({this.supported = false, this.reason = '',  List<PanelApp> apps = const [], this.job}): _apps = apps;
  factory _PanelApps.fromJson(Map<String, dynamic> json) => _$PanelAppsFromJson(json);

@override@JsonKey() final  bool supported;
@override@JsonKey() final  String reason;
 final  List<PanelApp> _apps;
@override@JsonKey() List<PanelApp> get apps {
  if (_apps is EqualUnmodifiableListView) return _apps;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_apps);
}

@override final  PanelAppJob? job;

/// Create a copy of PanelApps
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelAppsCopyWith<_PanelApps> get copyWith => __$PanelAppsCopyWithImpl<_PanelApps>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelAppsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelApps&&(identical(other.supported, supported) || other.supported == supported)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other.apps, _apps)&&(identical(other.job, job) || other.job == job));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,supported,reason,const DeepCollectionEquality().hash(_apps),job);
}

@override
String toString() {
    return 'PanelApps(supported: $supported, reason: $reason, apps: $apps, job: $job)';
}


}

/// @nodoc
abstract mixin class _$PanelAppsCopyWith<$Res> implements $PanelAppsCopyWith<$Res> {
  factory _$PanelAppsCopyWith(_PanelApps value, $Res Function(_PanelApps) _then) = __$PanelAppsCopyWithImpl;
@override @useResult
$Res call({
 bool supported, String reason, List<PanelApp> apps, PanelAppJob? job
});


@override $PanelAppJobCopyWith<$Res>? get job;

}
/// @nodoc
class __$PanelAppsCopyWithImpl<$Res>
    implements _$PanelAppsCopyWith<$Res> {
  __$PanelAppsCopyWithImpl(this._self, this._then);

  final _PanelApps _self;
  final $Res Function(_PanelApps) _then;

/// Create a copy of PanelApps
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supported = null,Object? reason = null,Object? apps = null,Object? job = freezed,}) {
  return _then(_PanelApps(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,apps: null == apps ? _self._apps : apps // ignore: cast_nullable_to_non_nullable
as List<PanelApp>,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as PanelAppJob?,
  ));
}

/// Create a copy of PanelApps
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAppJobCopyWith<$Res>? get job {
    if (_self.job == null) {
    return null;
  }

  return $PanelAppJobCopyWith<$Res>(_self.job!, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// @nodoc
mixin _$PanelHermesGateway {

 String get unit; String get description; String get status; bool get enabled; DateTime? get since;
/// Create a copy of PanelHermesGateway
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelHermesGatewayCopyWith<PanelHermesGateway> get copyWith => _$PanelHermesGatewayCopyWithImpl<PanelHermesGateway>(this as PanelHermesGateway, _$identity);

  /// Serializes this PanelHermesGateway to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelHermesGateway;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelHermesGateway&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.enabled, _this.enabled) || other.enabled == _this.enabled)&&(identical(other.since, _this.since) || other.since == _this.since));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelHermesGateway;
  return Object.hash(runtimeType,_this.unit,_this.description,_this.status,_this.enabled,_this.since);
}

@override
String toString() {
  final _this = this as PanelHermesGateway;
  return 'PanelHermesGateway(unit: ${_this.unit}, description: ${_this.description}, status: ${_this.status}, enabled: ${_this.enabled}, since: ${_this.since})';
}


}

/// @nodoc
abstract mixin class $PanelHermesGatewayCopyWith<$Res>  {
  factory $PanelHermesGatewayCopyWith(PanelHermesGateway value, $Res Function(PanelHermesGateway) _then) = _$PanelHermesGatewayCopyWithImpl;
@useResult
$Res call({
 String unit, String description, String status, bool enabled, DateTime? since
});




}
/// @nodoc
class _$PanelHermesGatewayCopyWithImpl<$Res>
    implements $PanelHermesGatewayCopyWith<$Res> {
  _$PanelHermesGatewayCopyWithImpl(this._self, this._then);

  final PanelHermesGateway _self;
  final $Res Function(PanelHermesGateway) _then;

/// Create a copy of PanelHermesGateway
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? unit = null,Object? description = null,Object? status = null,Object? enabled = null,Object? since = freezed,}) {
  return _then(PanelHermesGateway(
unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelHermesGateway].
extension PanelHermesGatewayPatterns on PanelHermesGateway {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelHermesGateway value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelHermesGateway() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelHermesGateway value)  $default,){
final _that = this;
switch (_that) {
case _PanelHermesGateway():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelHermesGateway value)?  $default,){
final _that = this;
switch (_that) {
case _PanelHermesGateway() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String unit,  String description,  String status,  bool enabled,  DateTime? since)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelHermesGateway() when $default != null:
return $default(_that.unit,_that.description,_that.status,_that.enabled,_that.since);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String unit,  String description,  String status,  bool enabled,  DateTime? since)  $default,) {final _that = this;
switch (_that) {
case _PanelHermesGateway():
return $default(_that.unit,_that.description,_that.status,_that.enabled,_that.since);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String unit,  String description,  String status,  bool enabled,  DateTime? since)?  $default,) {final _that = this;
switch (_that) {
case _PanelHermesGateway() when $default != null:
return $default(_that.unit,_that.description,_that.status,_that.enabled,_that.since);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelHermesGateway implements PanelHermesGateway {
  const _PanelHermesGateway({this.unit = '', this.description = '', this.status = '', this.enabled = false, this.since});
  factory _PanelHermesGateway.fromJson(Map<String, dynamic> json) => _$PanelHermesGatewayFromJson(json);

@override@JsonKey() final  String unit;
@override@JsonKey() final  String description;
@override@JsonKey() final  String status;
@override@JsonKey() final  bool enabled;
@override final  DateTime? since;

/// Create a copy of PanelHermesGateway
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelHermesGatewayCopyWith<_PanelHermesGateway> get copyWith => __$PanelHermesGatewayCopyWithImpl<_PanelHermesGateway>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelHermesGatewayToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelHermesGateway&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.description, description) || other.description == description)&&(identical(other.status, status) || other.status == status)&&(identical(other.enabled, enabled) || other.enabled == enabled)&&(identical(other.since, since) || other.since == since));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,unit,description,status,enabled,since);
}

@override
String toString() {
    return 'PanelHermesGateway(unit: $unit, description: $description, status: $status, enabled: $enabled, since: $since)';
}


}

/// @nodoc
abstract mixin class _$PanelHermesGatewayCopyWith<$Res> implements $PanelHermesGatewayCopyWith<$Res> {
  factory _$PanelHermesGatewayCopyWith(_PanelHermesGateway value, $Res Function(_PanelHermesGateway) _then) = __$PanelHermesGatewayCopyWithImpl;
@override @useResult
$Res call({
 String unit, String description, String status, bool enabled, DateTime? since
});




}
/// @nodoc
class __$PanelHermesGatewayCopyWithImpl<$Res>
    implements _$PanelHermesGatewayCopyWith<$Res> {
  __$PanelHermesGatewayCopyWithImpl(this._self, this._then);

  final _PanelHermesGateway _self;
  final $Res Function(_PanelHermesGateway) _then;

/// Create a copy of PanelHermesGateway
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? unit = null,Object? description = null,Object? status = null,Object? enabled = null,Object? since = freezed,}) {
  return _then(_PanelHermesGateway(
unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,enabled: null == enabled ? _self.enabled : enabled // ignore: cast_nullable_to_non_nullable
as bool,since: freezed == since ? _self.since : since // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}


/// @nodoc
mixin _$PanelHermesAgent {

 String get account; String get home; String get version; String get model; String get provider; bool get paused; String get pauseReason; DateTime? get pausedAt; bool get soul; List<PanelHermesGateway> get gateways;
/// Create a copy of PanelHermesAgent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelHermesAgentCopyWith<PanelHermesAgent> get copyWith => _$PanelHermesAgentCopyWithImpl<PanelHermesAgent>(this as PanelHermesAgent, _$identity);

  /// Serializes this PanelHermesAgent to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelHermesAgent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelHermesAgent&&(identical(other.account, _this.account) || other.account == _this.account)&&(identical(other.home, _this.home) || other.home == _this.home)&&(identical(other.version, _this.version) || other.version == _this.version)&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.provider, _this.provider) || other.provider == _this.provider)&&(identical(other.paused, _this.paused) || other.paused == _this.paused)&&(identical(other.pauseReason, _this.pauseReason) || other.pauseReason == _this.pauseReason)&&(identical(other.pausedAt, _this.pausedAt) || other.pausedAt == _this.pausedAt)&&(identical(other.soul, _this.soul) || other.soul == _this.soul)&&const DeepCollectionEquality().equals(other.gateways, _this.gateways));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelHermesAgent;
  return Object.hash(runtimeType,_this.account,_this.home,_this.version,_this.model,_this.provider,_this.paused,_this.pauseReason,_this.pausedAt,_this.soul,const DeepCollectionEquality().hash(_this.gateways));
}

@override
String toString() {
  final _this = this as PanelHermesAgent;
  return 'PanelHermesAgent(account: ${_this.account}, home: ${_this.home}, version: ${_this.version}, model: ${_this.model}, provider: ${_this.provider}, paused: ${_this.paused}, pauseReason: ${_this.pauseReason}, pausedAt: ${_this.pausedAt}, soul: ${_this.soul}, gateways: ${_this.gateways})';
}


}

/// @nodoc
abstract mixin class $PanelHermesAgentCopyWith<$Res>  {
  factory $PanelHermesAgentCopyWith(PanelHermesAgent value, $Res Function(PanelHermesAgent) _then) = _$PanelHermesAgentCopyWithImpl;
@useResult
$Res call({
 String account, String home, String version, String model, String provider, bool paused, String pauseReason, DateTime? pausedAt, bool soul, List<PanelHermesGateway> gateways
});




}
/// @nodoc
class _$PanelHermesAgentCopyWithImpl<$Res>
    implements $PanelHermesAgentCopyWith<$Res> {
  _$PanelHermesAgentCopyWithImpl(this._self, this._then);

  final PanelHermesAgent _self;
  final $Res Function(PanelHermesAgent) _then;

/// Create a copy of PanelHermesAgent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? account = null,Object? home = null,Object? version = null,Object? model = null,Object? provider = null,Object? paused = null,Object? pauseReason = null,Object? pausedAt = freezed,Object? soul = null,Object? gateways = null,}) {
  return _then(PanelHermesAgent(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,pauseReason: null == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,soul: null == soul ? _self.soul : soul // ignore: cast_nullable_to_non_nullable
as bool,gateways: null == gateways ? _self.gateways : gateways // ignore: cast_nullable_to_non_nullable
as List<PanelHermesGateway>,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelHermesAgent].
extension PanelHermesAgentPatterns on PanelHermesAgent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelHermesAgent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelHermesAgent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelHermesAgent value)  $default,){
final _that = this;
switch (_that) {
case _PanelHermesAgent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelHermesAgent value)?  $default,){
final _that = this;
switch (_that) {
case _PanelHermesAgent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String account,  String home,  String version,  String model,  String provider,  bool paused,  String pauseReason,  DateTime? pausedAt,  bool soul,  List<PanelHermesGateway> gateways)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelHermesAgent() when $default != null:
return $default(_that.account,_that.home,_that.version,_that.model,_that.provider,_that.paused,_that.pauseReason,_that.pausedAt,_that.soul,_that.gateways);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String account,  String home,  String version,  String model,  String provider,  bool paused,  String pauseReason,  DateTime? pausedAt,  bool soul,  List<PanelHermesGateway> gateways)  $default,) {final _that = this;
switch (_that) {
case _PanelHermesAgent():
return $default(_that.account,_that.home,_that.version,_that.model,_that.provider,_that.paused,_that.pauseReason,_that.pausedAt,_that.soul,_that.gateways);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String account,  String home,  String version,  String model,  String provider,  bool paused,  String pauseReason,  DateTime? pausedAt,  bool soul,  List<PanelHermesGateway> gateways)?  $default,) {final _that = this;
switch (_that) {
case _PanelHermesAgent() when $default != null:
return $default(_that.account,_that.home,_that.version,_that.model,_that.provider,_that.paused,_that.pauseReason,_that.pausedAt,_that.soul,_that.gateways);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelHermesAgent implements PanelHermesAgent {
  const _PanelHermesAgent({this.account = '', this.home = '', this.version = '', this.model = '', this.provider = '', this.paused = false, this.pauseReason = '', this.pausedAt, this.soul = false,  List<PanelHermesGateway> gateways = const []}): _gateways = gateways;
  factory _PanelHermesAgent.fromJson(Map<String, dynamic> json) => _$PanelHermesAgentFromJson(json);

@override@JsonKey() final  String account;
@override@JsonKey() final  String home;
@override@JsonKey() final  String version;
@override@JsonKey() final  String model;
@override@JsonKey() final  String provider;
@override@JsonKey() final  bool paused;
@override@JsonKey() final  String pauseReason;
@override final  DateTime? pausedAt;
@override@JsonKey() final  bool soul;
 final  List<PanelHermesGateway> _gateways;
@override@JsonKey() List<PanelHermesGateway> get gateways {
  if (_gateways is EqualUnmodifiableListView) return _gateways;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_gateways);
}


/// Create a copy of PanelHermesAgent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelHermesAgentCopyWith<_PanelHermesAgent> get copyWith => __$PanelHermesAgentCopyWithImpl<_PanelHermesAgent>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelHermesAgentToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelHermesAgent&&(identical(other.account, account) || other.account == account)&&(identical(other.home, home) || other.home == home)&&(identical(other.version, version) || other.version == version)&&(identical(other.model, model) || other.model == model)&&(identical(other.provider, provider) || other.provider == provider)&&(identical(other.paused, paused) || other.paused == paused)&&(identical(other.pauseReason, pauseReason) || other.pauseReason == pauseReason)&&(identical(other.pausedAt, pausedAt) || other.pausedAt == pausedAt)&&(identical(other.soul, soul) || other.soul == soul)&&const DeepCollectionEquality().equals(other.gateways, _gateways));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,account,home,version,model,provider,paused,pauseReason,pausedAt,soul,const DeepCollectionEquality().hash(_gateways));
}

@override
String toString() {
    return 'PanelHermesAgent(account: $account, home: $home, version: $version, model: $model, provider: $provider, paused: $paused, pauseReason: $pauseReason, pausedAt: $pausedAt, soul: $soul, gateways: $gateways)';
}


}

/// @nodoc
abstract mixin class _$PanelHermesAgentCopyWith<$Res> implements $PanelHermesAgentCopyWith<$Res> {
  factory _$PanelHermesAgentCopyWith(_PanelHermesAgent value, $Res Function(_PanelHermesAgent) _then) = __$PanelHermesAgentCopyWithImpl;
@override @useResult
$Res call({
 String account, String home, String version, String model, String provider, bool paused, String pauseReason, DateTime? pausedAt, bool soul, List<PanelHermesGateway> gateways
});




}
/// @nodoc
class __$PanelHermesAgentCopyWithImpl<$Res>
    implements _$PanelHermesAgentCopyWith<$Res> {
  __$PanelHermesAgentCopyWithImpl(this._self, this._then);

  final _PanelHermesAgent _self;
  final $Res Function(_PanelHermesAgent) _then;

/// Create a copy of PanelHermesAgent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? account = null,Object? home = null,Object? version = null,Object? model = null,Object? provider = null,Object? paused = null,Object? pauseReason = null,Object? pausedAt = freezed,Object? soul = null,Object? gateways = null,}) {
  return _then(_PanelHermesAgent(
account: null == account ? _self.account : account // ignore: cast_nullable_to_non_nullable
as String,home: null == home ? _self.home : home // ignore: cast_nullable_to_non_nullable
as String,version: null == version ? _self.version : version // ignore: cast_nullable_to_non_nullable
as String,model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,provider: null == provider ? _self.provider : provider // ignore: cast_nullable_to_non_nullable
as String,paused: null == paused ? _self.paused : paused // ignore: cast_nullable_to_non_nullable
as bool,pauseReason: null == pauseReason ? _self.pauseReason : pauseReason // ignore: cast_nullable_to_non_nullable
as String,pausedAt: freezed == pausedAt ? _self.pausedAt : pausedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,soul: null == soul ? _self.soul : soul // ignore: cast_nullable_to_non_nullable
as bool,gateways: null == gateways ? _self._gateways : gateways // ignore: cast_nullable_to_non_nullable
as List<PanelHermesGateway>,
  ));
}


}


/// @nodoc
mixin _$PanelHermes {

 bool get supported; String get reason; List<PanelHermesAgent> get agents; PanelAppJob? get job;
/// Create a copy of PanelHermes
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelHermesCopyWith<PanelHermes> get copyWith => _$PanelHermesCopyWithImpl<PanelHermes>(this as PanelHermes, _$identity);

  /// Serializes this PanelHermes to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelHermes;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelHermes&&(identical(other.supported, _this.supported) || other.supported == _this.supported)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&const DeepCollectionEquality().equals(other.agents, _this.agents)&&(identical(other.job, _this.job) || other.job == _this.job));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelHermes;
  return Object.hash(runtimeType,_this.supported,_this.reason,const DeepCollectionEquality().hash(_this.agents),_this.job);
}

@override
String toString() {
  final _this = this as PanelHermes;
  return 'PanelHermes(supported: ${_this.supported}, reason: ${_this.reason}, agents: ${_this.agents}, job: ${_this.job})';
}


}

/// @nodoc
abstract mixin class $PanelHermesCopyWith<$Res>  {
  factory $PanelHermesCopyWith(PanelHermes value, $Res Function(PanelHermes) _then) = _$PanelHermesCopyWithImpl;
@useResult
$Res call({
 bool supported, String reason, List<PanelHermesAgent> agents, PanelAppJob? job
});


$PanelAppJobCopyWith<$Res>? get job;

}
/// @nodoc
class _$PanelHermesCopyWithImpl<$Res>
    implements $PanelHermesCopyWith<$Res> {
  _$PanelHermesCopyWithImpl(this._self, this._then);

  final PanelHermes _self;
  final $Res Function(PanelHermes) _then;

/// Create a copy of PanelHermes
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? supported = null,Object? reason = null,Object? agents = null,Object? job = freezed,}) {
  return _then(PanelHermes(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,agents: null == agents ? _self.agents : agents // ignore: cast_nullable_to_non_nullable
as List<PanelHermesAgent>,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as PanelAppJob?,
  ));
}
/// Create a copy of PanelHermes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAppJobCopyWith<$Res>? get job {
    if (_self.job == null) {
    return null;
  }

  return $PanelAppJobCopyWith<$Res>(_self.job!, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// Adds pattern-matching-related methods to [PanelHermes].
extension PanelHermesPatterns on PanelHermes {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelHermes value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelHermes() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelHermes value)  $default,){
final _that = this;
switch (_that) {
case _PanelHermes():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelHermes value)?  $default,){
final _that = this;
switch (_that) {
case _PanelHermes() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool supported,  String reason,  List<PanelHermesAgent> agents,  PanelAppJob? job)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelHermes() when $default != null:
return $default(_that.supported,_that.reason,_that.agents,_that.job);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool supported,  String reason,  List<PanelHermesAgent> agents,  PanelAppJob? job)  $default,) {final _that = this;
switch (_that) {
case _PanelHermes():
return $default(_that.supported,_that.reason,_that.agents,_that.job);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool supported,  String reason,  List<PanelHermesAgent> agents,  PanelAppJob? job)?  $default,) {final _that = this;
switch (_that) {
case _PanelHermes() when $default != null:
return $default(_that.supported,_that.reason,_that.agents,_that.job);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelHermes implements PanelHermes {
  const _PanelHermes({this.supported = false, this.reason = '',  List<PanelHermesAgent> agents = const [], this.job}): _agents = agents;
  factory _PanelHermes.fromJson(Map<String, dynamic> json) => _$PanelHermesFromJson(json);

@override@JsonKey() final  bool supported;
@override@JsonKey() final  String reason;
 final  List<PanelHermesAgent> _agents;
@override@JsonKey() List<PanelHermesAgent> get agents {
  if (_agents is EqualUnmodifiableListView) return _agents;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_agents);
}

@override final  PanelAppJob? job;

/// Create a copy of PanelHermes
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelHermesCopyWith<_PanelHermes> get copyWith => __$PanelHermesCopyWithImpl<_PanelHermes>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelHermesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelHermes&&(identical(other.supported, supported) || other.supported == supported)&&(identical(other.reason, reason) || other.reason == reason)&&const DeepCollectionEquality().equals(other.agents, _agents)&&(identical(other.job, job) || other.job == job));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,supported,reason,const DeepCollectionEquality().hash(_agents),job);
}

@override
String toString() {
    return 'PanelHermes(supported: $supported, reason: $reason, agents: $agents, job: $job)';
}


}

/// @nodoc
abstract mixin class _$PanelHermesCopyWith<$Res> implements $PanelHermesCopyWith<$Res> {
  factory _$PanelHermesCopyWith(_PanelHermes value, $Res Function(_PanelHermes) _then) = __$PanelHermesCopyWithImpl;
@override @useResult
$Res call({
 bool supported, String reason, List<PanelHermesAgent> agents, PanelAppJob? job
});


@override $PanelAppJobCopyWith<$Res>? get job;

}
/// @nodoc
class __$PanelHermesCopyWithImpl<$Res>
    implements _$PanelHermesCopyWith<$Res> {
  __$PanelHermesCopyWithImpl(this._self, this._then);

  final _PanelHermes _self;
  final $Res Function(_PanelHermes) _then;

/// Create a copy of PanelHermes
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? supported = null,Object? reason = null,Object? agents = null,Object? job = freezed,}) {
  return _then(_PanelHermes(
supported: null == supported ? _self.supported : supported // ignore: cast_nullable_to_non_nullable
as bool,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String,agents: null == agents ? _self._agents : agents // ignore: cast_nullable_to_non_nullable
as List<PanelHermesAgent>,job: freezed == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as PanelAppJob?,
  ));
}

/// Create a copy of PanelHermes
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PanelAppJobCopyWith<$Res>? get job {
    if (_self.job == null) {
    return null;
  }

  return $PanelAppJobCopyWith<$Res>(_self.job!, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// @nodoc
mixin _$PanelHermesSoul {

 String get text; bool get exists;
/// Create a copy of PanelHermesSoul
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PanelHermesSoulCopyWith<PanelHermesSoul> get copyWith => _$PanelHermesSoulCopyWithImpl<PanelHermesSoul>(this as PanelHermesSoul, _$identity);

  /// Serializes this PanelHermesSoul to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PanelHermesSoul;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PanelHermesSoul&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.exists, _this.exists) || other.exists == _this.exists));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PanelHermesSoul;
  return Object.hash(runtimeType,_this.text,_this.exists);
}

@override
String toString() {
  final _this = this as PanelHermesSoul;
  return 'PanelHermesSoul(text: ${_this.text}, exists: ${_this.exists})';
}


}

/// @nodoc
abstract mixin class $PanelHermesSoulCopyWith<$Res>  {
  factory $PanelHermesSoulCopyWith(PanelHermesSoul value, $Res Function(PanelHermesSoul) _then) = _$PanelHermesSoulCopyWithImpl;
@useResult
$Res call({
 String text, bool exists
});




}
/// @nodoc
class _$PanelHermesSoulCopyWithImpl<$Res>
    implements $PanelHermesSoulCopyWith<$Res> {
  _$PanelHermesSoulCopyWithImpl(this._self, this._then);

  final PanelHermesSoul _self;
  final $Res Function(PanelHermesSoul) _then;

/// Create a copy of PanelHermesSoul
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? exists = null,}) {
  return _then(PanelHermesSoul(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,exists: null == exists ? _self.exists : exists // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PanelHermesSoul].
extension PanelHermesSoulPatterns on PanelHermesSoul {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PanelHermesSoul value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PanelHermesSoul() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PanelHermesSoul value)  $default,){
final _that = this;
switch (_that) {
case _PanelHermesSoul():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PanelHermesSoul value)?  $default,){
final _that = this;
switch (_that) {
case _PanelHermesSoul() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  bool exists)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PanelHermesSoul() when $default != null:
return $default(_that.text,_that.exists);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  bool exists)  $default,) {final _that = this;
switch (_that) {
case _PanelHermesSoul():
return $default(_that.text,_that.exists);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  bool exists)?  $default,) {final _that = this;
switch (_that) {
case _PanelHermesSoul() when $default != null:
return $default(_that.text,_that.exists);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PanelHermesSoul implements PanelHermesSoul {
  const _PanelHermesSoul({this.text = '', this.exists = false});
  factory _PanelHermesSoul.fromJson(Map<String, dynamic> json) => _$PanelHermesSoulFromJson(json);

@override@JsonKey() final  String text;
@override@JsonKey() final  bool exists;

/// Create a copy of PanelHermesSoul
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PanelHermesSoulCopyWith<_PanelHermesSoul> get copyWith => __$PanelHermesSoulCopyWithImpl<_PanelHermesSoul>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PanelHermesSoulToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PanelHermesSoul&&(identical(other.text, text) || other.text == text)&&(identical(other.exists, exists) || other.exists == exists));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,text,exists);
}

@override
String toString() {
    return 'PanelHermesSoul(text: $text, exists: $exists)';
}


}

/// @nodoc
abstract mixin class _$PanelHermesSoulCopyWith<$Res> implements $PanelHermesSoulCopyWith<$Res> {
  factory _$PanelHermesSoulCopyWith(_PanelHermesSoul value, $Res Function(_PanelHermesSoul) _then) = __$PanelHermesSoulCopyWithImpl;
@override @useResult
$Res call({
 String text, bool exists
});




}
/// @nodoc
class __$PanelHermesSoulCopyWithImpl<$Res>
    implements _$PanelHermesSoulCopyWith<$Res> {
  __$PanelHermesSoulCopyWithImpl(this._self, this._then);

  final _PanelHermesSoul _self;
  final $Res Function(_PanelHermesSoul) _then;

/// Create a copy of PanelHermesSoul
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? exists = null,}) {
  return _then(_PanelHermesSoul(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,exists: null == exists ? _self.exists : exists // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
