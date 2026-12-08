// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'inquiry_dtos.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InquiryRequestDto {
  String get content;
  @JsonKey(includeIfNull: false)
  String? get email;
  @JsonKey(includeIfNull: false)
  List<int>? get imageSessionIds;

  /// Create a copy of InquiryRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InquiryRequestDtoCopyWith<InquiryRequestDto> get copyWith =>
      _$InquiryRequestDtoCopyWithImpl<InquiryRequestDto>(
          this as InquiryRequestDto, _$identity);

  /// Serializes this InquiryRequestDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InquiryRequestDto &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.email, email) || other.email == email) &&
            const DeepCollectionEquality()
                .equals(other.imageSessionIds, imageSessionIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, content, email,
      const DeepCollectionEquality().hash(imageSessionIds));

  @override
  String toString() {
    return 'InquiryRequestDto(content: $content, email: $email, imageSessionIds: $imageSessionIds)';
  }
}

/// @nodoc
abstract mixin class $InquiryRequestDtoCopyWith<$Res> {
  factory $InquiryRequestDtoCopyWith(
          InquiryRequestDto value, $Res Function(InquiryRequestDto) _then) =
      _$InquiryRequestDtoCopyWithImpl;
  @useResult
  $Res call(
      {String content,
      @JsonKey(includeIfNull: false) String? email,
      @JsonKey(includeIfNull: false) List<int>? imageSessionIds});
}

/// @nodoc
class _$InquiryRequestDtoCopyWithImpl<$Res>
    implements $InquiryRequestDtoCopyWith<$Res> {
  _$InquiryRequestDtoCopyWithImpl(this._self, this._then);

  final InquiryRequestDto _self;
  final $Res Function(InquiryRequestDto) _then;

  /// Create a copy of InquiryRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? content = null,
    Object? email = freezed,
    Object? imageSessionIds = freezed,
  }) {
    return _then(_self.copyWith(
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      email: freezed == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      imageSessionIds: freezed == imageSessionIds
          ? _self.imageSessionIds
          : imageSessionIds // ignore: cast_nullable_to_non_nullable
              as List<int>?,
    ));
  }
}

/// Adds pattern-matching-related methods to [InquiryRequestDto].
extension InquiryRequestDtoPatterns on InquiryRequestDto {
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
    TResult Function(_InquiryRequestDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryRequestDto() when $default != null:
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
    TResult Function(_InquiryRequestDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryRequestDto():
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
    TResult? Function(_InquiryRequestDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryRequestDto() when $default != null:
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
    TResult Function(
            String content,
            @JsonKey(includeIfNull: false) String? email,
            @JsonKey(includeIfNull: false) List<int>? imageSessionIds)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryRequestDto() when $default != null:
        return $default(_that.content, _that.email, _that.imageSessionIds);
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
    TResult Function(
            String content,
            @JsonKey(includeIfNull: false) String? email,
            @JsonKey(includeIfNull: false) List<int>? imageSessionIds)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryRequestDto():
        return $default(_that.content, _that.email, _that.imageSessionIds);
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
    TResult? Function(
            String content,
            @JsonKey(includeIfNull: false) String? email,
            @JsonKey(includeIfNull: false) List<int>? imageSessionIds)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryRequestDto() when $default != null:
        return $default(_that.content, _that.email, _that.imageSessionIds);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InquiryRequestDto implements InquiryRequestDto {
  const _InquiryRequestDto(
      {required this.content,
      @JsonKey(includeIfNull: false) this.email,
      @JsonKey(includeIfNull: false) final List<int>? imageSessionIds})
      : _imageSessionIds = imageSessionIds;
  factory _InquiryRequestDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryRequestDtoFromJson(json);

  @override
  final String content;
  @override
  @JsonKey(includeIfNull: false)
  final String? email;
  final List<int>? _imageSessionIds;
  @override
  @JsonKey(includeIfNull: false)
  List<int>? get imageSessionIds {
    final value = _imageSessionIds;
    if (value == null) return null;
    if (_imageSessionIds is EqualUnmodifiableListView) return _imageSessionIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  /// Create a copy of InquiryRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InquiryRequestDtoCopyWith<_InquiryRequestDto> get copyWith =>
      __$InquiryRequestDtoCopyWithImpl<_InquiryRequestDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InquiryRequestDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InquiryRequestDto &&
            (identical(other.content, content) || other.content == content) &&
            (identical(other.email, email) || other.email == email) &&
            const DeepCollectionEquality()
                .equals(other._imageSessionIds, _imageSessionIds));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, content, email,
      const DeepCollectionEquality().hash(_imageSessionIds));

  @override
  String toString() {
    return 'InquiryRequestDto(content: $content, email: $email, imageSessionIds: $imageSessionIds)';
  }
}

/// @nodoc
abstract mixin class _$InquiryRequestDtoCopyWith<$Res>
    implements $InquiryRequestDtoCopyWith<$Res> {
  factory _$InquiryRequestDtoCopyWith(
          _InquiryRequestDto value, $Res Function(_InquiryRequestDto) _then) =
      __$InquiryRequestDtoCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String content,
      @JsonKey(includeIfNull: false) String? email,
      @JsonKey(includeIfNull: false) List<int>? imageSessionIds});
}

/// @nodoc
class __$InquiryRequestDtoCopyWithImpl<$Res>
    implements _$InquiryRequestDtoCopyWith<$Res> {
  __$InquiryRequestDtoCopyWithImpl(this._self, this._then);

  final _InquiryRequestDto _self;
  final $Res Function(_InquiryRequestDto) _then;

  /// Create a copy of InquiryRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? content = null,
    Object? email = freezed,
    Object? imageSessionIds = freezed,
  }) {
    return _then(_InquiryRequestDto(
      content: null == content
          ? _self.content
          : content // ignore: cast_nullable_to_non_nullable
              as String,
      email: freezed == email
          ? _self.email
          : email // ignore: cast_nullable_to_non_nullable
              as String?,
      imageSessionIds: freezed == imageSessionIds
          ? _self._imageSessionIds
          : imageSessionIds // ignore: cast_nullable_to_non_nullable
              as List<int>?,
    ));
  }
}

/// @nodoc
mixin _$InquiryImagePresignRequestDto {
  List<InquiryImageUploadDto> get images;

  /// Create a copy of InquiryImagePresignRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InquiryImagePresignRequestDtoCopyWith<InquiryImagePresignRequestDto>
      get copyWith => _$InquiryImagePresignRequestDtoCopyWithImpl<
              InquiryImagePresignRequestDto>(
          this as InquiryImagePresignRequestDto, _$identity);

  /// Serializes this InquiryImagePresignRequestDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InquiryImagePresignRequestDto &&
            const DeepCollectionEquality().equals(other.images, images));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(images));

  @override
  String toString() {
    return 'InquiryImagePresignRequestDto(images: $images)';
  }
}

/// @nodoc
abstract mixin class $InquiryImagePresignRequestDtoCopyWith<$Res> {
  factory $InquiryImagePresignRequestDtoCopyWith(
          InquiryImagePresignRequestDto value,
          $Res Function(InquiryImagePresignRequestDto) _then) =
      _$InquiryImagePresignRequestDtoCopyWithImpl;
  @useResult
  $Res call({List<InquiryImageUploadDto> images});
}

/// @nodoc
class _$InquiryImagePresignRequestDtoCopyWithImpl<$Res>
    implements $InquiryImagePresignRequestDtoCopyWith<$Res> {
  _$InquiryImagePresignRequestDtoCopyWithImpl(this._self, this._then);

  final InquiryImagePresignRequestDto _self;
  final $Res Function(InquiryImagePresignRequestDto) _then;

  /// Create a copy of InquiryImagePresignRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? images = null,
  }) {
    return _then(_self.copyWith(
      images: null == images
          ? _self.images
          : images // ignore: cast_nullable_to_non_nullable
              as List<InquiryImageUploadDto>,
    ));
  }
}

/// Adds pattern-matching-related methods to [InquiryImagePresignRequestDto].
extension InquiryImagePresignRequestDtoPatterns
    on InquiryImagePresignRequestDto {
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
    TResult Function(_InquiryImagePresignRequestDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignRequestDto() when $default != null:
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
    TResult Function(_InquiryImagePresignRequestDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignRequestDto():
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
    TResult? Function(_InquiryImagePresignRequestDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignRequestDto() when $default != null:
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
    TResult Function(List<InquiryImageUploadDto> images)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignRequestDto() when $default != null:
        return $default(_that.images);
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
    TResult Function(List<InquiryImageUploadDto> images) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignRequestDto():
        return $default(_that.images);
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
    TResult? Function(List<InquiryImageUploadDto> images)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignRequestDto() when $default != null:
        return $default(_that.images);
      case _:
        return null;
    }
  }
}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _InquiryImagePresignRequestDto implements InquiryImagePresignRequestDto {
  const _InquiryImagePresignRequestDto(
      {required final List<InquiryImageUploadDto> images})
      : _images = images;
  factory _InquiryImagePresignRequestDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImagePresignRequestDtoFromJson(json);

  final List<InquiryImageUploadDto> _images;
  @override
  List<InquiryImageUploadDto> get images {
    if (_images is EqualUnmodifiableListView) return _images;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_images);
  }

  /// Create a copy of InquiryImagePresignRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InquiryImagePresignRequestDtoCopyWith<_InquiryImagePresignRequestDto>
      get copyWith => __$InquiryImagePresignRequestDtoCopyWithImpl<
          _InquiryImagePresignRequestDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InquiryImagePresignRequestDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InquiryImagePresignRequestDto &&
            const DeepCollectionEquality().equals(other._images, _images));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_images));

  @override
  String toString() {
    return 'InquiryImagePresignRequestDto(images: $images)';
  }
}

/// @nodoc
abstract mixin class _$InquiryImagePresignRequestDtoCopyWith<$Res>
    implements $InquiryImagePresignRequestDtoCopyWith<$Res> {
  factory _$InquiryImagePresignRequestDtoCopyWith(
          _InquiryImagePresignRequestDto value,
          $Res Function(_InquiryImagePresignRequestDto) _then) =
      __$InquiryImagePresignRequestDtoCopyWithImpl;
  @override
  @useResult
  $Res call({List<InquiryImageUploadDto> images});
}

/// @nodoc
class __$InquiryImagePresignRequestDtoCopyWithImpl<$Res>
    implements _$InquiryImagePresignRequestDtoCopyWith<$Res> {
  __$InquiryImagePresignRequestDtoCopyWithImpl(this._self, this._then);

  final _InquiryImagePresignRequestDto _self;
  final $Res Function(_InquiryImagePresignRequestDto) _then;

  /// Create a copy of InquiryImagePresignRequestDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? images = null,
  }) {
    return _then(_InquiryImagePresignRequestDto(
      images: null == images
          ? _self._images
          : images // ignore: cast_nullable_to_non_nullable
              as List<InquiryImageUploadDto>,
    ));
  }
}

/// @nodoc
mixin _$InquiryImageUploadDto {
  String get fileName;
  String get contentType;
  int get contentLength;

  /// Create a copy of InquiryImageUploadDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InquiryImageUploadDtoCopyWith<InquiryImageUploadDto> get copyWith =>
      _$InquiryImageUploadDtoCopyWithImpl<InquiryImageUploadDto>(
          this as InquiryImageUploadDto, _$identity);

  /// Serializes this InquiryImageUploadDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InquiryImageUploadDto &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.contentType, contentType) ||
                other.contentType == contentType) &&
            (identical(other.contentLength, contentLength) ||
                other.contentLength == contentLength));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, fileName, contentType, contentLength);

  @override
  String toString() {
    return 'InquiryImageUploadDto(fileName: $fileName, contentType: $contentType, contentLength: $contentLength)';
  }
}

/// @nodoc
abstract mixin class $InquiryImageUploadDtoCopyWith<$Res> {
  factory $InquiryImageUploadDtoCopyWith(InquiryImageUploadDto value,
          $Res Function(InquiryImageUploadDto) _then) =
      _$InquiryImageUploadDtoCopyWithImpl;
  @useResult
  $Res call({String fileName, String contentType, int contentLength});
}

/// @nodoc
class _$InquiryImageUploadDtoCopyWithImpl<$Res>
    implements $InquiryImageUploadDtoCopyWith<$Res> {
  _$InquiryImageUploadDtoCopyWithImpl(this._self, this._then);

  final InquiryImageUploadDto _self;
  final $Res Function(InquiryImageUploadDto) _then;

  /// Create a copy of InquiryImageUploadDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? fileName = null,
    Object? contentType = null,
    Object? contentLength = null,
  }) {
    return _then(_self.copyWith(
      fileName: null == fileName
          ? _self.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      contentType: null == contentType
          ? _self.contentType
          : contentType // ignore: cast_nullable_to_non_nullable
              as String,
      contentLength: null == contentLength
          ? _self.contentLength
          : contentLength // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// Adds pattern-matching-related methods to [InquiryImageUploadDto].
extension InquiryImageUploadDtoPatterns on InquiryImageUploadDto {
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
    TResult Function(_InquiryImageUploadDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImageUploadDto() when $default != null:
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
    TResult Function(_InquiryImageUploadDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImageUploadDto():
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
    TResult? Function(_InquiryImageUploadDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImageUploadDto() when $default != null:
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
    TResult Function(String fileName, String contentType, int contentLength)?
        $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImageUploadDto() when $default != null:
        return $default(_that.fileName, _that.contentType, _that.contentLength);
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
    TResult Function(String fileName, String contentType, int contentLength)
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImageUploadDto():
        return $default(_that.fileName, _that.contentType, _that.contentLength);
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
    TResult? Function(String fileName, String contentType, int contentLength)?
        $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImageUploadDto() when $default != null:
        return $default(_that.fileName, _that.contentType, _that.contentLength);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InquiryImageUploadDto implements InquiryImageUploadDto {
  const _InquiryImageUploadDto(
      {required this.fileName,
      required this.contentType,
      required this.contentLength});
  factory _InquiryImageUploadDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImageUploadDtoFromJson(json);

  @override
  final String fileName;
  @override
  final String contentType;
  @override
  final int contentLength;

  /// Create a copy of InquiryImageUploadDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InquiryImageUploadDtoCopyWith<_InquiryImageUploadDto> get copyWith =>
      __$InquiryImageUploadDtoCopyWithImpl<_InquiryImageUploadDto>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InquiryImageUploadDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InquiryImageUploadDto &&
            (identical(other.fileName, fileName) ||
                other.fileName == fileName) &&
            (identical(other.contentType, contentType) ||
                other.contentType == contentType) &&
            (identical(other.contentLength, contentLength) ||
                other.contentLength == contentLength));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, fileName, contentType, contentLength);

  @override
  String toString() {
    return 'InquiryImageUploadDto(fileName: $fileName, contentType: $contentType, contentLength: $contentLength)';
  }
}

/// @nodoc
abstract mixin class _$InquiryImageUploadDtoCopyWith<$Res>
    implements $InquiryImageUploadDtoCopyWith<$Res> {
  factory _$InquiryImageUploadDtoCopyWith(_InquiryImageUploadDto value,
          $Res Function(_InquiryImageUploadDto) _then) =
      __$InquiryImageUploadDtoCopyWithImpl;
  @override
  @useResult
  $Res call({String fileName, String contentType, int contentLength});
}

/// @nodoc
class __$InquiryImageUploadDtoCopyWithImpl<$Res>
    implements _$InquiryImageUploadDtoCopyWith<$Res> {
  __$InquiryImageUploadDtoCopyWithImpl(this._self, this._then);

  final _InquiryImageUploadDto _self;
  final $Res Function(_InquiryImageUploadDto) _then;

  /// Create a copy of InquiryImageUploadDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? fileName = null,
    Object? contentType = null,
    Object? contentLength = null,
  }) {
    return _then(_InquiryImageUploadDto(
      fileName: null == fileName
          ? _self.fileName
          : fileName // ignore: cast_nullable_to_non_nullable
              as String,
      contentType: null == contentType
          ? _self.contentType
          : contentType // ignore: cast_nullable_to_non_nullable
              as String,
      contentLength: null == contentLength
          ? _self.contentLength
          : contentLength // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$InquiryImagePresignResponseDto {
  List<InquiryImagePresignedDto> get uploads;

  /// Create a copy of InquiryImagePresignResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InquiryImagePresignResponseDtoCopyWith<InquiryImagePresignResponseDto>
      get copyWith => _$InquiryImagePresignResponseDtoCopyWithImpl<
              InquiryImagePresignResponseDto>(
          this as InquiryImagePresignResponseDto, _$identity);

  /// Serializes this InquiryImagePresignResponseDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InquiryImagePresignResponseDto &&
            const DeepCollectionEquality().equals(other.uploads, uploads));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(uploads));

  @override
  String toString() {
    return 'InquiryImagePresignResponseDto(uploads: $uploads)';
  }
}

/// @nodoc
abstract mixin class $InquiryImagePresignResponseDtoCopyWith<$Res> {
  factory $InquiryImagePresignResponseDtoCopyWith(
          InquiryImagePresignResponseDto value,
          $Res Function(InquiryImagePresignResponseDto) _then) =
      _$InquiryImagePresignResponseDtoCopyWithImpl;
  @useResult
  $Res call({List<InquiryImagePresignedDto> uploads});
}

/// @nodoc
class _$InquiryImagePresignResponseDtoCopyWithImpl<$Res>
    implements $InquiryImagePresignResponseDtoCopyWith<$Res> {
  _$InquiryImagePresignResponseDtoCopyWithImpl(this._self, this._then);

  final InquiryImagePresignResponseDto _self;
  final $Res Function(InquiryImagePresignResponseDto) _then;

  /// Create a copy of InquiryImagePresignResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? uploads = null,
  }) {
    return _then(_self.copyWith(
      uploads: null == uploads
          ? _self.uploads
          : uploads // ignore: cast_nullable_to_non_nullable
              as List<InquiryImagePresignedDto>,
    ));
  }
}

/// Adds pattern-matching-related methods to [InquiryImagePresignResponseDto].
extension InquiryImagePresignResponseDtoPatterns
    on InquiryImagePresignResponseDto {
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
    TResult Function(_InquiryImagePresignResponseDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignResponseDto() when $default != null:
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
    TResult Function(_InquiryImagePresignResponseDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignResponseDto():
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
    TResult? Function(_InquiryImagePresignResponseDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignResponseDto() when $default != null:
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
    TResult Function(List<InquiryImagePresignedDto> uploads)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignResponseDto() when $default != null:
        return $default(_that.uploads);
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
    TResult Function(List<InquiryImagePresignedDto> uploads) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignResponseDto():
        return $default(_that.uploads);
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
    TResult? Function(List<InquiryImagePresignedDto> uploads)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignResponseDto() when $default != null:
        return $default(_that.uploads);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InquiryImagePresignResponseDto
    implements InquiryImagePresignResponseDto {
  const _InquiryImagePresignResponseDto(
      {required final List<InquiryImagePresignedDto> uploads})
      : _uploads = uploads;
  factory _InquiryImagePresignResponseDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImagePresignResponseDtoFromJson(json);

  final List<InquiryImagePresignedDto> _uploads;
  @override
  List<InquiryImagePresignedDto> get uploads {
    if (_uploads is EqualUnmodifiableListView) return _uploads;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_uploads);
  }

  /// Create a copy of InquiryImagePresignResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InquiryImagePresignResponseDtoCopyWith<_InquiryImagePresignResponseDto>
      get copyWith => __$InquiryImagePresignResponseDtoCopyWithImpl<
          _InquiryImagePresignResponseDto>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InquiryImagePresignResponseDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InquiryImagePresignResponseDto &&
            const DeepCollectionEquality().equals(other._uploads, _uploads));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_uploads));

  @override
  String toString() {
    return 'InquiryImagePresignResponseDto(uploads: $uploads)';
  }
}

/// @nodoc
abstract mixin class _$InquiryImagePresignResponseDtoCopyWith<$Res>
    implements $InquiryImagePresignResponseDtoCopyWith<$Res> {
  factory _$InquiryImagePresignResponseDtoCopyWith(
          _InquiryImagePresignResponseDto value,
          $Res Function(_InquiryImagePresignResponseDto) _then) =
      __$InquiryImagePresignResponseDtoCopyWithImpl;
  @override
  @useResult
  $Res call({List<InquiryImagePresignedDto> uploads});
}

/// @nodoc
class __$InquiryImagePresignResponseDtoCopyWithImpl<$Res>
    implements _$InquiryImagePresignResponseDtoCopyWith<$Res> {
  __$InquiryImagePresignResponseDtoCopyWithImpl(this._self, this._then);

  final _InquiryImagePresignResponseDto _self;
  final $Res Function(_InquiryImagePresignResponseDto) _then;

  /// Create a copy of InquiryImagePresignResponseDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? uploads = null,
  }) {
    return _then(_InquiryImagePresignResponseDto(
      uploads: null == uploads
          ? _self._uploads
          : uploads // ignore: cast_nullable_to_non_nullable
              as List<InquiryImagePresignedDto>,
    ));
  }
}

/// @nodoc
mixin _$InquiryImagePresignedDto {
  int get sessionId;
  String get uploadUrl;

  /// Create a copy of InquiryImagePresignedDto
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InquiryImagePresignedDtoCopyWith<InquiryImagePresignedDto> get copyWith =>
      _$InquiryImagePresignedDtoCopyWithImpl<InquiryImagePresignedDto>(
          this as InquiryImagePresignedDto, _$identity);

  /// Serializes this InquiryImagePresignedDto to a JSON map.
  Map<String, dynamic> toJson();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is InquiryImagePresignedDto &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.uploadUrl, uploadUrl) ||
                other.uploadUrl == uploadUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, sessionId, uploadUrl);

  @override
  String toString() {
    return 'InquiryImagePresignedDto(sessionId: $sessionId, uploadUrl: $uploadUrl)';
  }
}

/// @nodoc
abstract mixin class $InquiryImagePresignedDtoCopyWith<$Res> {
  factory $InquiryImagePresignedDtoCopyWith(InquiryImagePresignedDto value,
          $Res Function(InquiryImagePresignedDto) _then) =
      _$InquiryImagePresignedDtoCopyWithImpl;
  @useResult
  $Res call({int sessionId, String uploadUrl});
}

/// @nodoc
class _$InquiryImagePresignedDtoCopyWithImpl<$Res>
    implements $InquiryImagePresignedDtoCopyWith<$Res> {
  _$InquiryImagePresignedDtoCopyWithImpl(this._self, this._then);

  final InquiryImagePresignedDto _self;
  final $Res Function(InquiryImagePresignedDto) _then;

  /// Create a copy of InquiryImagePresignedDto
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? sessionId = null,
    Object? uploadUrl = null,
  }) {
    return _then(_self.copyWith(
      sessionId: null == sessionId
          ? _self.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as int,
      uploadUrl: null == uploadUrl
          ? _self.uploadUrl
          : uploadUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// Adds pattern-matching-related methods to [InquiryImagePresignedDto].
extension InquiryImagePresignedDtoPatterns on InquiryImagePresignedDto {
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
    TResult Function(_InquiryImagePresignedDto value)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignedDto() when $default != null:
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
    TResult Function(_InquiryImagePresignedDto value) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignedDto():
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
    TResult? Function(_InquiryImagePresignedDto value)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignedDto() when $default != null:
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
    TResult Function(int sessionId, String uploadUrl)? $default, {
    required TResult orElse(),
  }) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignedDto() when $default != null:
        return $default(_that.sessionId, _that.uploadUrl);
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
    TResult Function(int sessionId, String uploadUrl) $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignedDto():
        return $default(_that.sessionId, _that.uploadUrl);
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
    TResult? Function(int sessionId, String uploadUrl)? $default,
  ) {
    final _that = this;
    switch (_that) {
      case _InquiryImagePresignedDto() when $default != null:
        return $default(_that.sessionId, _that.uploadUrl);
      case _:
        return null;
    }
  }
}

/// @nodoc
@JsonSerializable()
class _InquiryImagePresignedDto implements InquiryImagePresignedDto {
  const _InquiryImagePresignedDto(
      {required this.sessionId, required this.uploadUrl});
  factory _InquiryImagePresignedDto.fromJson(Map<String, dynamic> json) =>
      _$InquiryImagePresignedDtoFromJson(json);

  @override
  final int sessionId;
  @override
  final String uploadUrl;

  /// Create a copy of InquiryImagePresignedDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InquiryImagePresignedDtoCopyWith<_InquiryImagePresignedDto> get copyWith =>
      __$InquiryImagePresignedDtoCopyWithImpl<_InquiryImagePresignedDto>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$InquiryImagePresignedDtoToJson(
      this,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InquiryImagePresignedDto &&
            (identical(other.sessionId, sessionId) ||
                other.sessionId == sessionId) &&
            (identical(other.uploadUrl, uploadUrl) ||
                other.uploadUrl == uploadUrl));
  }

  @JsonKey(includeFromJson: false, includeToJson: false)
  @override
  int get hashCode => Object.hash(runtimeType, sessionId, uploadUrl);

  @override
  String toString() {
    return 'InquiryImagePresignedDto(sessionId: $sessionId, uploadUrl: $uploadUrl)';
  }
}

/// @nodoc
abstract mixin class _$InquiryImagePresignedDtoCopyWith<$Res>
    implements $InquiryImagePresignedDtoCopyWith<$Res> {
  factory _$InquiryImagePresignedDtoCopyWith(_InquiryImagePresignedDto value,
          $Res Function(_InquiryImagePresignedDto) _then) =
      __$InquiryImagePresignedDtoCopyWithImpl;
  @override
  @useResult
  $Res call({int sessionId, String uploadUrl});
}

/// @nodoc
class __$InquiryImagePresignedDtoCopyWithImpl<$Res>
    implements _$InquiryImagePresignedDtoCopyWith<$Res> {
  __$InquiryImagePresignedDtoCopyWithImpl(this._self, this._then);

  final _InquiryImagePresignedDto _self;
  final $Res Function(_InquiryImagePresignedDto) _then;

  /// Create a copy of InquiryImagePresignedDto
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? sessionId = null,
    Object? uploadUrl = null,
  }) {
    return _then(_InquiryImagePresignedDto(
      sessionId: null == sessionId
          ? _self.sessionId
          : sessionId // ignore: cast_nullable_to_non_nullable
              as int,
      uploadUrl: null == uploadUrl
          ? _self.uploadUrl
          : uploadUrl // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
