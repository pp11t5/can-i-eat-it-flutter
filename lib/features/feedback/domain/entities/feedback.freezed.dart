// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feedback.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedbackSubmission {
  FeedbackType get type;
  String get content;
  String? get email;
  List<String> get imagePaths;

  /// Create a copy of FeedbackSubmission
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedbackSubmissionCopyWith<FeedbackSubmission> get copyWith =>
      _$FeedbackSubmissionCopyWithImpl<FeedbackSubmission>(
          this as FeedbackSubmission, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedbackSubmission &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.email, email) || other.email == email) &&
            const DeepCollectionEquality()
                .equals(other.imagePaths, imagePaths));
  }

  @override
  int get hashCode => Object.hash(runtimeType, type, content, email,
      const DeepCollectionEquality().hash(imagePaths));

  @override
  String toString() {
    return 'FeedbackSubmission(type: $type, content: $content, email: $email, imagePaths: $imagePaths)';
  }
}

/// @nodoc
abstract mixin class $FeedbackSubmissionCopyWith<$Res> {
  factory $FeedbackSubmissionCopyWith(
          FeedbackSubmission value, $Res Function(FeedbackSubmission) _then) =
      _$FeedbackSubmissionCopyWithImpl;
  @useResult
  $Res call(
      {FeedbackType type,
      String content,
      String? email,
      List<String> imagePaths});
}

/// @nodoc
class _$FeedbackSubmissionCopyWithImpl<$Res>
    implements $FeedbackSubmissionCopyWith<$Res> {
  _$FeedbackSubmissionCopyWithImpl(this._self, this._then);

  final FeedbackSubmission _self;
  final $Res Function(FeedbackSubmission) _then;

  /// Create a copy of FeedbackSubmission
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? content = null,
    Object? email = freezed,
    Object? imagePaths = null,
  }) {
    return _then(_self.copyWith(
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as FeedbackType,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      email: freezed == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePaths: null == imagePaths
          ? _self.imagePaths
          : imagePaths // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

/// Adds pattern-matching-related methods to [FeedbackSubmission].
extension FeedbackSubmissionPatterns on FeedbackSubmission {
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

  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>(
    TResult Function(_FeedbackSubmission value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FeedbackSubmission() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult map<TResult extends Object?>(
    TResult Function(_FeedbackSubmission value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackSubmission():
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>(
    TResult? Function(_FeedbackSubmission value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackSubmission() when $default != null:
        return $default(_that);
      case _:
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

  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>(
    TResult Function(FeedbackType type, String content, String? email,
            List<String> imagePaths)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FeedbackSubmission() when $default != null:
        return $default(
            _that.type, _that.content, _that.email, _that.imagePaths);
      case _:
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

  @optionalTypeArgs
  TResult when<TResult extends Object?>(
    TResult Function(FeedbackType type, String content, String? email,
            List<String> imagePaths)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackSubmission():
        return $default(
            _that.type, _that.content, _that.email, _that.imagePaths);
      case _:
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

  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>(
    TResult? Function(FeedbackType type, String content, String? email,
            List<String> imagePaths)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackSubmission() when $default != null:
        return $default(
            _that.type, _that.content, _that.email, _that.imagePaths);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _FeedbackSubmission implements FeedbackSubmission {
  const _FeedbackSubmission(
      {required this.type,
      required this.content,
      this.email,
      final List<String> imagePaths = const <String>[]})
      : _imagePaths = imagePaths;

  @override
  final FeedbackType type;
  @override
  final String content;
  @override
  final String? email;
  final List<String> _imagePaths;
  @override
  @JsonKey()
  List<String> get imagePaths {
    if (_imagePaths is EqualUnmodifiableListView) return _imagePaths;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_imagePaths);
  }

  /// Create a copy of FeedbackSubmission
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FeedbackSubmissionCopyWith<_FeedbackSubmission> get copyWith =>
      __$FeedbackSubmissionCopyWithImpl<_FeedbackSubmission>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FeedbackSubmission &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.email, email) || other.email == email) &&
            const DeepCollectionEquality()
                .equals(other._imagePaths, _imagePaths));
  }

  @override
  int get hashCode => Object.hash(runtimeType, type, content, email,
      const DeepCollectionEquality().hash(_imagePaths));

  @override
  String toString() {
    return 'FeedbackSubmission(type: $type, content: $content, email: $email, imagePaths: $imagePaths)';
  }
}

/// @nodoc
abstract mixin class _$FeedbackSubmissionCopyWith<$Res>
    implements $FeedbackSubmissionCopyWith<$Res> {
  factory _$FeedbackSubmissionCopyWith(
          _FeedbackSubmission value, $Res Function(_FeedbackSubmission) _then) =
      __$FeedbackSubmissionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {FeedbackType type,
      String content,
      String? email,
      List<String> imagePaths});
}

/// @nodoc
class __$FeedbackSubmissionCopyWithImpl<$Res>
    implements _$FeedbackSubmissionCopyWith<$Res> {
  __$FeedbackSubmissionCopyWithImpl(this._self, this._then);

  final _FeedbackSubmission _self;
  final $Res Function(_FeedbackSubmission) _then;

  /// Create a copy of FeedbackSubmission
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? type = null,
    Object? content = null,
    Object? email = freezed,
    Object? imagePaths = null,
  }) {
    return _then(_FeedbackSubmission(
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as FeedbackType,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      email: freezed == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePaths: null == imagePaths
          ? _self._imagePaths
          : imagePaths // ignore: cast_nullable_to_non_nullable
              as List<String>,
    ));
  }
}

// dart format on
