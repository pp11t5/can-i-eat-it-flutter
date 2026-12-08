// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feedback_form_controller.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$FeedbackFormState {
  FeedbackType get type;
  String get content;
  String get email;
  List<String> get imagePaths;
  bool get isSubmitting;

  /// 제출을 시도했는데 이메일 형식이 틀렸을 때 true. 이메일을 고치면 해제.
  bool get showEmailError;

  /// Create a copy of FeedbackFormState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $FeedbackFormStateCopyWith<FeedbackFormState> get copyWith =>
      _$FeedbackFormStateCopyWithImpl<FeedbackFormState>(
          this as FeedbackFormState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is FeedbackFormState &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.email, email) || other.email == email) &&
            const DeepCollectionEquality()
                .equals(other.imagePaths, imagePaths) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.showEmailError, showEmailError) ||
                other.showEmailError == showEmailError));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      type,
      content,
      email,
      const DeepCollectionEquality().hash(imagePaths),
      isSubmitting,
      showEmailError);

  @override
  String toString() {
    return 'FeedbackFormState(type: $type, content: $content, email: $email, imagePaths: $imagePaths, isSubmitting: $isSubmitting, showEmailError: $showEmailError)';
  }
}

/// @nodoc
abstract mixin class $FeedbackFormStateCopyWith<$Res> {
  factory $FeedbackFormStateCopyWith(
          FeedbackFormState value, $Res Function(FeedbackFormState) _then) =
      _$FeedbackFormStateCopyWithImpl;
  @useResult
  $Res call(
      {FeedbackType type,
      String content,
      String email,
      List<String> imagePaths,
      bool isSubmitting,
      bool showEmailError});
}

/// @nodoc
class _$FeedbackFormStateCopyWithImpl<$Res>
    implements $FeedbackFormStateCopyWith<$Res> {
  _$FeedbackFormStateCopyWithImpl(this._self, this._then);

  final FeedbackFormState _self;
  final $Res Function(FeedbackFormState) _then;

  /// Create a copy of FeedbackFormState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? type = null,
    Object? content = null,
    Object? email = null,
    Object? imagePaths = null,
    Object? isSubmitting = null,
    Object? showEmailError = null,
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
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      imagePaths: null == imagePaths
          ? _self.imagePaths
          : imagePaths // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      showEmailError: null == showEmailError
          ? _self.showEmailError
          : showEmailError // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// Adds pattern-matching-related methods to [FeedbackFormState].
extension FeedbackFormStatePatterns on FeedbackFormState {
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
    TResult Function(_FeedbackFormState value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FeedbackFormState() when $default != null:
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
    TResult Function(_FeedbackFormState value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackFormState():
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
    TResult? Function(_FeedbackFormState value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackFormState() when $default != null:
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
    TResult Function(FeedbackType type, String content, String email,
            List<String> imagePaths, bool isSubmitting, bool showEmailError)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _FeedbackFormState() when $default != null:
        return $default(_that.type, _that.content, _that.email,
            _that.imagePaths, _that.isSubmitting, _that.showEmailError);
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
    TResult Function(FeedbackType type, String content, String email,
            List<String> imagePaths, bool isSubmitting, bool showEmailError)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackFormState():
        return $default(_that.type, _that.content, _that.email,
            _that.imagePaths, _that.isSubmitting, _that.showEmailError);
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
    TResult? Function(FeedbackType type, String content, String email,
            List<String> imagePaths, bool isSubmitting, bool showEmailError)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _FeedbackFormState() when $default != null:
        return $default(_that.type, _that.content, _that.email,
            _that.imagePaths, _that.isSubmitting, _that.showEmailError);
      case _:
        return null;
    }
  }
}

/// @nodoc

class _FeedbackFormState extends FeedbackFormState {
  const _FeedbackFormState(
      {this.type = FeedbackType.feature,
      this.content = '',
      this.email = '',
      final List<String> imagePaths = const <String>[],
      this.isSubmitting = false,
      this.showEmailError = false})
      : _imagePaths = imagePaths,
        super._();

  @override
  @JsonKey()
  final FeedbackType type;
  @override
  @JsonKey()
  final String content;
  @override
  @JsonKey()
  final String email;
  final List<String> _imagePaths;
  @override
  @JsonKey()
  List<String> get imagePaths {
    if (_imagePaths is EqualUnmodifiableListView) return _imagePaths;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_imagePaths);
  }

  @override
  @JsonKey()
  final bool isSubmitting;

  /// 제출을 시도했는데 이메일 형식이 틀렸을 때 true. 이메일을 고치면 해제.
  @override
  @JsonKey()
  final bool showEmailError;

  /// Create a copy of FeedbackFormState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FeedbackFormStateCopyWith<_FeedbackFormState> get copyWith =>
      __$FeedbackFormStateCopyWithImpl<_FeedbackFormState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FeedbackFormState &&
            (identical(other.type, type) || other.type == type) &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.email, email) || other.email == email) &&
            const DeepCollectionEquality()
                .equals(other._imagePaths, _imagePaths) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.showEmailError, showEmailError) ||
                other.showEmailError == showEmailError));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      type,
      content,
      email,
      const DeepCollectionEquality().hash(_imagePaths),
      isSubmitting,
      showEmailError);

  @override
  String toString() {
    return 'FeedbackFormState(type: $type, content: $content, email: $email, imagePaths: $imagePaths, isSubmitting: $isSubmitting, showEmailError: $showEmailError)';
  }
}

/// @nodoc
abstract mixin class _$FeedbackFormStateCopyWith<$Res>
    implements $FeedbackFormStateCopyWith<$Res> {
  factory _$FeedbackFormStateCopyWith(
          _FeedbackFormState value, $Res Function(_FeedbackFormState) _then) =
      __$FeedbackFormStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {FeedbackType type,
      String content,
      String email,
      List<String> imagePaths,
      bool isSubmitting,
      bool showEmailError});
}

/// @nodoc
class __$FeedbackFormStateCopyWithImpl<$Res>
    implements _$FeedbackFormStateCopyWith<$Res> {
  __$FeedbackFormStateCopyWithImpl(this._self, this._then);

  final _FeedbackFormState _self;
  final $Res Function(_FeedbackFormState) _then;

  /// Create a copy of FeedbackFormState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? type = null,
    Object? content = null,
    Object? email = null,
    Object? imagePaths = null,
    Object? isSubmitting = null,
    Object? showEmailError = null,
  }) {
    return _then(_FeedbackFormState(
      type: null == type
          ? _self.type
          : type // ignore: cast_nullable_to_non_nullable
              as FeedbackType,
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      email: null == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String,
      imagePaths: null == imagePaths
          ? _self._imagePaths
          : imagePaths // ignore: cast_nullable_to_non_nullable
              as List<String>,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      showEmailError: null == showEmailError
          ? _self.showEmailError
          : showEmailError // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
