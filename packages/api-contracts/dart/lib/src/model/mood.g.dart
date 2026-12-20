// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'mood.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MoodMoodEnum _$moodMoodEnum_VERY_HAPPY =
    const MoodMoodEnum._('VERY_HAPPY');
const MoodMoodEnum _$moodMoodEnum_CALM = const MoodMoodEnum._('CALM');
const MoodMoodEnum _$moodMoodEnum_WORRIED = const MoodMoodEnum._('WORRIED');
const MoodMoodEnum _$moodMoodEnum_SAD = const MoodMoodEnum._('SAD');

MoodMoodEnum _$moodMoodEnumValueOf(String name) {
  switch (name) {
    case 'VERY_HAPPY':
      return _$moodMoodEnum_VERY_HAPPY;
    case 'CALM':
      return _$moodMoodEnum_CALM;
    case 'WORRIED':
      return _$moodMoodEnum_WORRIED;
    case 'SAD':
      return _$moodMoodEnum_SAD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MoodMoodEnum> _$moodMoodEnumValues =
    BuiltSet<MoodMoodEnum>(const <MoodMoodEnum>[
  _$moodMoodEnum_VERY_HAPPY,
  _$moodMoodEnum_CALM,
  _$moodMoodEnum_WORRIED,
  _$moodMoodEnum_SAD,
]);

Serializer<MoodMoodEnum> _$moodMoodEnumSerializer = _$MoodMoodEnumSerializer();

class _$MoodMoodEnumSerializer implements PrimitiveSerializer<MoodMoodEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'VERY_HAPPY': 'VERY_HAPPY',
    'CALM': 'CALM',
    'WORRIED': 'WORRIED',
    'SAD': 'SAD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'VERY_HAPPY': 'VERY_HAPPY',
    'CALM': 'CALM',
    'WORRIED': 'WORRIED',
    'SAD': 'SAD',
  };

  @override
  final Iterable<Type> types = const <Type>[MoodMoodEnum];
  @override
  final String wireName = 'MoodMoodEnum';

  @override
  Object serialize(Serializers serializers, MoodMoodEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MoodMoodEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MoodMoodEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Mood extends Mood {
  @override
  final MoodCriteria criteria;
  @override
  final String message;
  @override
  final String month;
  @override
  final MoodMoodEnum mood;
  @override
  final BuiltList<MoodReason> reasons;

  factory _$Mood([void Function(MoodBuilder)? updates]) =>
      (MoodBuilder()..update(updates))._build();

  _$Mood._(
      {required this.criteria,
      required this.message,
      required this.month,
      required this.mood,
      required this.reasons})
      : super._();
  @override
  Mood rebuild(void Function(MoodBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MoodBuilder toBuilder() => MoodBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Mood &&
        criteria == other.criteria &&
        message == other.message &&
        month == other.month &&
        mood == other.mood &&
        reasons == other.reasons;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, criteria.hashCode);
    _$hash = $jc(_$hash, message.hashCode);
    _$hash = $jc(_$hash, month.hashCode);
    _$hash = $jc(_$hash, mood.hashCode);
    _$hash = $jc(_$hash, reasons.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Mood')
          ..add('criteria', criteria)
          ..add('message', message)
          ..add('month', month)
          ..add('mood', mood)
          ..add('reasons', reasons))
        .toString();
  }
}

class MoodBuilder implements Builder<Mood, MoodBuilder> {
  _$Mood? _$v;

  MoodCriteriaBuilder? _criteria;
  MoodCriteriaBuilder get criteria =>
      _$this._criteria ??= MoodCriteriaBuilder();
  set criteria(MoodCriteriaBuilder? criteria) => _$this._criteria = criteria;

  String? _message;
  String? get message => _$this._message;
  set message(String? message) => _$this._message = message;

  String? _month;
  String? get month => _$this._month;
  set month(String? month) => _$this._month = month;

  MoodMoodEnum? _mood;
  MoodMoodEnum? get mood => _$this._mood;
  set mood(MoodMoodEnum? mood) => _$this._mood = mood;

  ListBuilder<MoodReason>? _reasons;
  ListBuilder<MoodReason> get reasons =>
      _$this._reasons ??= ListBuilder<MoodReason>();
  set reasons(ListBuilder<MoodReason>? reasons) => _$this._reasons = reasons;

  MoodBuilder() {
    Mood._defaults(this);
  }

  MoodBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _criteria = $v.criteria.toBuilder();
      _message = $v.message;
      _month = $v.month;
      _mood = $v.mood;
      _reasons = $v.reasons.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Mood other) {
    _$v = other as _$Mood;
  }

  @override
  void update(void Function(MoodBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Mood build() => _build();

  _$Mood _build() {
    _$Mood _$result;
    try {
      _$result = _$v ??
          _$Mood._(
            criteria: criteria.build(),
            message: BuiltValueNullFieldError.checkNotNull(
                message, r'Mood', 'message'),
            month:
                BuiltValueNullFieldError.checkNotNull(month, r'Mood', 'month'),
            mood: BuiltValueNullFieldError.checkNotNull(mood, r'Mood', 'mood'),
            reasons: reasons.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'criteria';
        criteria.build();

        _$failedField = 'reasons';
        reasons.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Mood', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
